library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

enum ScrubberSegmentState { done, expected, resting, pending }

class ScrubberGeometry {
  ScrubberGeometry(
    this.width,
    List<int> setsPerExercise, {
    double padX = 6,
    double gapIn = 2,
    double gapOut = 5,
  }) {
    if (setsPerExercise.isEmpty || width <= padX * 2) {
      return;
    }
    final total = setsPerExercise.fold<int>(0, (a, b) => a + math.max(1, b));
    if (total <= 0) {
      return;
    }
    final inner = math.max(
      1.0,
      width - padX * 2 - gapOut * math.max(0, setsPerExercise.length - 1),
    );
    var x = padX;
    for (final rawSets in setsPerExercise) {
      final sets = math.max(1, rawSets);
      final groupW = inner * sets / total;
      final segW = math.max(2.0, (groupW - gapIn * math.max(0, sets - 1)) / sets);
      for (var j = 0; j < sets; j++) {
        segs.add(Rect.fromLTWH(x, 5, segW, 16));
        centers.add(x + segW / 2);
        x += segW + gapIn;
      }
      x += gapOut - gapIn;
    }
  }

  final double width;
  final List<Rect> segs = [];
  final List<double> centers = [];

  bool get isEmpty => centers.isEmpty;
  double get minX => centers.isEmpty ? 0 : centers.first;
  double get maxX => centers.isEmpty ? 0 : centers.last;

  double clampX(double x) {
    if (centers.isEmpty) {
      return 0;
    }
    return x.clamp(minX, maxX);
  }

  double xFor(double pos) {
    if (centers.isEmpty) {
      return 0;
    }
    if (centers.length == 1) {
      return centers.first;
    }
    final p = pos.clamp(0.0, centers.length - 1.0);
    final i = math.min(centers.length - 2, p.floor());
    return centers[i] + (centers[i + 1] - centers[i]) * (p - i);
  }

  double posFor(double x) {
    if (centers.length <= 1 || x <= centers.first) {
      return 0;
    }
    for (var i = 0; i < centers.length - 1; i++) {
      final c0 = centers[i];
      final c1 = centers[i + 1];
      if (x <= c1) {
        final span = c1 - c0;
        if (span <= 0.0001) {
          return i.toDouble();
        }
        return i + (x - c0) / span;
      }
    }
    return (centers.length - 1).toDouble();
  }
}

/// Liquid Glass segmented scrubber bar: rests as a compact pill with a status
/// dot, and springs immediately into a magnifying lens on press/drag while
/// driving continuous deck position and per-set haptics at 60fps.
class YoursWorkoutScrubber extends StatefulWidget {
  const YoursWorkoutScrubber({
    super.key,
    required this.positionListenable,
    required this.positionValue,
    required this.setsPerExercise,
    required this.exerciseLabels,
    required this.activeExerciseIndex,
    required this.segmentStateAt,
    required this.statusColorAt,
    required this.restProgressFraction,
    this.restTick,
    required this.tooltipTextBuilder,
    required this.semanticLabel,
    required this.semanticValueBuilder,
    required this.onScrubDrag,
    required this.onScrubCommit,
    required this.onStepSemantic,
  });

  final Listenable positionListenable;
  final double Function() positionValue;
  final List<int> setsPerExercise;
  final List<String> exerciseLabels;
  final int activeExerciseIndex;
  final ScrubberSegmentState Function(int flatIndex) segmentStateAt;
  final Color Function(int flatIndex) statusColorAt;
  final double Function() restProgressFraction;
  final Listenable? restTick;
  final String Function(int flatIndex) tooltipTextBuilder;
  final String semanticLabel;
  final String Function(int flatIndex) semanticValueBuilder;
  final ValueChanged<double> onScrubDrag;
  final ValueChanged<int> onScrubCommit;
  final ValueChanged<int> onStepSemantic;

  @override
  State<YoursWorkoutScrubber> createState() => _YoursWorkoutScrubberState();
}

class _YoursWorkoutScrubberState extends State<YoursWorkoutScrubber> with TickerProviderStateMixin {
  final _shadow = useYoursGlassRasterCache ? YoursGlassCache() : null;
  static const _expandSpring = SpringDescription(mass: 1, stiffness: 340, damping: 20);
  static const double _trackHeight = 26;

  late final AnimationController _expandCtrl;
  late final AnimationController _pulseCtrl;
  late final Ticker _dragTicker;
  final ValueNotifier<int> _popTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _dragVisualTick = ValueNotifier<int>(0);

  bool _held = false;
  int? _activePointer;
  double _pointerDownX = 0;
  double _movedDistance = 0;
  double _fingerX = 0;
  double _thumbX = 0;
  double _lastThumbX = 0;
  double _squash = 0;
  Duration? _lastTickElapsed;

  int? _lastNearestWhileIdle;
  int? _lastNearestWhileHeld;
  int? _popIndex;
  Timer? _popTimer;

  double _trackWidth = 0;
  ScrubberGeometry _geometry = ScrubberGeometry(0, const []);

  int get _totalSets => widget.setsPerExercise.fold<int>(0, (a, b) => a + math.max(1, b));

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController.unbounded(vsync: this, value: 0);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _dragTicker = createTicker(_onDragTick);
    widget.positionListenable.addListener(_onPositionChanged);
  }

  @override
  void didUpdateWidget(YoursWorkoutScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.positionListenable != widget.positionListenable) {
      oldWidget.positionListenable.removeListener(_onPositionChanged);
      widget.positionListenable.addListener(_onPositionChanged);
    }
    if (!listEquals(oldWidget.setsPerExercise, widget.setsPerExercise)) {
      _rebuildGeometry(_trackWidth);
    }
  }

  void _syncPulse(bool visible) {
    if (visible && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!visible && _pulseCtrl.isAnimating) {
      _pulseCtrl.reset();
    }
  }

  @override
  void dispose() {
    widget.positionListenable.removeListener(_onPositionChanged);
    _popTimer?.cancel();
    _shadow?.clear();
    _dragTicker.dispose();
    _expandCtrl.dispose();
    _pulseCtrl.dispose();
    _popTick.dispose();
    _dragVisualTick.dispose();
    super.dispose();
  }

  void _rebuildGeometry(double width) {
    _trackWidth = width;
    _geometry = ScrubberGeometry(width, widget.setsPerExercise);
    if (!_held && !_geometry.isEmpty) {
      _thumbX = _geometry.xFor(widget.positionValue());
      _lastThumbX = _thumbX;
    }
  }

  void _onPositionChanged() {
    if (_geometry.isEmpty || _totalSets == 0) {
      return;
    }
    final nearest = widget.positionValue().round().clamp(0, _totalSets - 1);
    if (!_held) {
      _thumbX = _geometry.xFor(widget.positionValue());
      _lastThumbX = _thumbX;
      if (_lastNearestWhileIdle != null && _lastNearestWhileIdle != nearest) {
        _triggerSegmentPop(nearest);
      }
      _lastNearestWhileIdle = nearest;
    }
  }

  void _triggerSegmentPop(int index) {
    _popTimer?.cancel();
    _popIndex = index;
    _popTick.value++;
    _popTimer = Timer(const Duration(milliseconds: 140), () {
      if (mounted) {
        _popIndex = null;
        _popTick.value++;
      }
    });
  }

  void _animateExpand(bool expand) {
    final target = expand ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _expandCtrl.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
      return;
    }
    _expandCtrl.animateWith(
      SpringSimulation(_expandSpring, _expandCtrl.value, target, 0, snapToEnd: true),
    );
  }

  void _onDragTick(Duration elapsed) {
    if (!mounted || _geometry.isEmpty) {
      return;
    }
    final prev = _lastTickElapsed;
    _lastTickElapsed = elapsed;
    final dt = prev == null ? 0.016 : ((elapsed - prev).inMicroseconds / 1e6).clamp(0.001, 0.032);

    if (_held) {
      _thumbX += (_fingerX - _thumbX) * math.min(1.0, dt * 26);
      final pos = _geometry.posFor(_thumbX);
      final nearest = pos.round().clamp(0, math.max<int>(0, _totalSets - 1));
      if (_lastNearestWhileHeld != nearest) {
        _lastNearestWhileHeld = nearest;
        _triggerSegmentPop(nearest);
        unawaited(HapticFeedback.selectionClick());
      }
      widget.onScrubDrag(pos);
    }

    final hc = _expandCtrl.value.clamp(0.0, 1.0);
    final speed = (_thumbX - _lastThumbX).abs() / dt;
    _lastThumbX = _thumbX;
    final targetSquash = _held ? math.min(0.24, speed / 2600) * hc : 0.0;
    _squash += (targetSquash - _squash) * math.min(1.0, dt * 14);
    if (_held || _squash.abs() >= 0.004) {
      _dragVisualTick.value++;
    }

    if (!_held && _squash.abs() < 0.004 && !_expandCtrl.isAnimating) {
      if (_squash != 0) {
        _squash = 0;
        _dragVisualTick.value++;
      }
      _lastTickElapsed = null;
      _dragTicker.stop();
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_geometry.isEmpty || _activePointer != null) {
      return;
    }
    _activePointer = event.pointer;
    final localX = event.localPosition.dx - 8;
    _pointerDownX = localX;
    _movedDistance = 0;
    _fingerX = _geometry.clampX(localX);
    if (_expandCtrl.value <= 0.05) {
      _thumbX = _geometry.xFor(widget.positionValue());
      _lastThumbX = _thumbX;
    }
    _lastNearestWhileHeld = _geometry
        .posFor(_fingerX)
        .round()
        .clamp(0, math.max<int>(0, _totalSets - 1));
    _held = true;
    _animateExpand(true);
    if (!_dragTicker.isActive) {
      _lastTickElapsed = null;
      _dragTicker.start();
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_held || event.pointer != _activePointer || _geometry.isEmpty) {
      return;
    }
    final localX = event.localPosition.dx - 8;
    _movedDistance = math.max(_movedDistance, (localX - _pointerDownX).abs());
    _fingerX = _geometry.clampX(localX);
  }

  void _handlePointerRelease(int pointer) {
    if (!_held || pointer != _activePointer) {
      return;
    }
    _activePointer = null;
    final targetX = _movedDistance < 6 ? _fingerX : _thumbX;
    final commitTarget = _geometry
        .posFor(targetX)
        .round()
        .clamp(0, math.max<int>(0, _totalSets - 1));
    _held = false;
    _lastNearestWhileHeld = null;
    _animateExpand(false);
    widget.onScrubCommit(commitTarget);
  }

  @override
  Widget build(BuildContext context) {
    _shadow?.scale = MediaQuery.devicePixelRatioOf(context);
    final palette = context.yoursPalette;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final total = _totalSets;
    if (total == 0) {
      return const SizedBox.shrink();
    }

    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    int? expected;
    if (!disableAnimations && tickerEnabled) {
      for (var i = 0; i < total; i++) {
        if (widget.segmentStateAt(i) == ScrubberSegmentState.expected) {
          expected = i;
          break;
        }
      }
    }
    final trackPainterRepaint = Listenable.merge([
      if (!disableAnimations) _pulseCtrl,
      widget.restTick,
      _popTick,
    ]);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _expandCtrl,
            builder: (context, child) {
              final hc = _expandCtrl.value.clamp(0.0, 1.0);
              return Opacity(opacity: (1 - hc * 1.15).clamp(0.0, 1.0), child: child);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
              child: SizedBox(
                height: 15,
                child: widget.setsPerExercise.length > 3
                    ? Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.activeExerciseIndex >= 0 &&
                                      widget.activeExerciseIndex < widget.exerciseLabels.length
                                  ? widget.exerciseLabels[widget.activeExerciseIndex]
                                  : '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                                color: palette.fg,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${widget.activeExerciseIndex + 1} / ${widget.setsPerExercise.length}',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                              color: palette.subtle,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          for (var e = 0; e < widget.setsPerExercise.length; e++) ...[
                            if (e > 0) const SizedBox(width: 4),
                            Expanded(
                              flex: math.max(1, widget.setsPerExercise[e]),
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                  color: e == widget.activeExerciseIndex
                                      ? palette.fg
                                      : palette.subtle,
                                ),
                                child: Text(
                                  e < widget.exerciseLabels.length ? widget.exerciseLabels[e] : '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textScaler: TextScaler.noScaling,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              if ((constraints.maxWidth - _trackWidth).abs() > 0.5) {
                _rebuildGeometry(constraints.maxWidth);
              }
              return Semantics(
                slider: true,
                label: widget.semanticLabel,
                value: widget.semanticValueBuilder(
                  widget.positionValue().round().clamp(0, total - 1),
                ),
                increasedValue: widget.positionValue().round() < total - 1
                    ? widget.semanticValueBuilder(
                        (widget.positionValue().round() + 1).clamp(0, total - 1),
                      )
                    : null,
                decreasedValue: widget.positionValue().round() > 0
                    ? widget.semanticValueBuilder(
                        (widget.positionValue().round() - 1).clamp(0, total - 1),
                      )
                    : null,
                onIncrease: widget.positionValue().round() < total - 1
                    ? () => widget.onStepSemantic(1)
                    : null,
                onDecrease: widget.positionValue().round() > 0
                    ? () => widget.onStepSemantic(-1)
                    : null,
                child: SizedBox(
                  height: _trackHeight + 22,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 10,
                        height: _trackHeight,
                        child: RepaintBoundary(
                          child: _TrackBar(
                            geometry: _geometry,
                            segmentStateAt: widget.segmentStateAt,
                            pulseCtrl: _pulseCtrl,
                            disableAnimations: disableAnimations,
                            repaint: trackPainterRepaint,
                            restProgressFraction: widget.restProgressFraction,
                            popIndex: () => _popIndex,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([
                              widget.positionListenable,
                              _expandCtrl,
                              _dragVisualTick,
                              _popTick,
                            ]),
                          builder: (context, _) {
                            final pos = _held ? _geometry.posFor(_thumbX) : widget.positionValue();
                            final nearest = pos.round().clamp(0, total - 1);
                            final x = _held ? _thumbX : _geometry.xFor(pos);
                            final h = math.max(0.0, _expandCtrl.value);
                            final hc = h.clamp(0.0, 1.0);
                            final thumbW = 34 + 44 * h;
                            final thumbH = 22 + 24 * h;
                            final dotColor = widget.statusColorAt(nearest);
                            final opaqueThumb = hc == 0 && _squash == 0 && palette.elevated.a == 1
                                ? RRect.fromRectAndRadius(
                                    Rect.fromCenter(
                                      center: Offset(x, _trackHeight / 2),
                                      width: thumbW,
                                      height: thumbH,
                                    ),
                                    Radius.circular(thumbH / 2),
                                  )
                                : null;
                            // A resting thumb covers the pulse, but wide segments can protrude.
                            final segment = expected == null || _geometry.isEmpty
                                ? null
                                : _geometry.segs[expected];
                            final visible =
                                segment != null &&
                                (opaqueThumb == null ||
                                    _popIndex == expected ||
                                    !opaqueThumb.contains(segment.topLeft) ||
                                    !opaqueThumb.contains(segment.bottomRight));
                            final nativePulse =
                                visible &&
                                !kIsWeb &&
                                defaultTargetPlatform == TargetPlatform.iOS &&
                                !_held &&
                                hc == 0 &&
                                _popIndex == null &&
                                pos == pos.roundToDouble();
                            _syncPulse(visible && !nativePulse);

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Layering the accent over its 45% base gives the
                                // same 45–100% pulse without a Flutter frame loop.
                                if (nativePulse)
                                  Positioned.fromRect(
                                    rect: segment.shift(const Offset(0, 10)),
                                    child: IgnorePointer(
                                      child: ClipRRect(
                                        borderRadius: _segmentRadius(expected!, total),
                                        child: UiKitView(
                                          key: ValueKey(palette.accent),
                                          viewType: 'yours/workout-animation',
                                          creationParamsCodec: const StandardMessageCodec(),
                                          creationParams: {
                                            'color': palette.accent.toARGB32(),
                                            'period': _pulseCtrl.duration!.inMilliseconds / 1000,
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  left: x - thumbW / 2,
                                  top: 10 + _trackHeight / 2 - thumbH / 2,
                                  width: thumbW,
                                  height: thumbH,
                                  child: IgnorePointer(
                                    child: Transform.scale(
                                      scaleX: 1 + _squash,
                                      scaleY: 1 - _squash * 0.55,
                                      child: _ScrubberThumb(
                                        shadow: h == 0 ? _shadow : null,
                                        trackWidth: _trackWidth,
                                        trackHeight: _trackHeight,
                                        thumbX: x,
                                        thumbW: thumbW,
                                        thumbH: thumbH,
                                        hc: hc,
                                        dotColor: dotColor,
                                        geometry: _geometry,
                                        segmentStateAt: widget.segmentStateAt,
                                        pulseCtrl: _pulseCtrl,
                                        disableAnimations: disableAnimations,
                                        repaint: trackPainterRepaint,
                                        restProgressFraction: widget.restProgressFraction,
                                        popIndex: () => _popIndex,
                                      ),
                                    ),
                                  ),
                                ),
                                if (hc > 0.02)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: -18 + (1 - hc) * 6,
                                    child: IgnorePointer(
                                      child: Opacity(
                                        opacity: hc,
                                        child: Align(
                                          alignment: _trackWidth <= 1
                                              ? Alignment.center
                                              : Alignment(
                                                  ((x / _trackWidth) * 2 - 1).clamp(-0.85, 0.85),
                                                  0,
                                                ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.fg,
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.18),
                                                  offset: const Offset(0, 6),
                                                  blurRadius: 14,
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              widget.tooltipTextBuilder(nearest),
                                              textScaler: TextScaler.noScaling,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: palette.bg,
                                                height: 1.15,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                          ),
                        ),
                      ),
                      Positioned.fill(
                        left: -8,
                        right: -8,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onHorizontalDragStart: (_) {},
                          child: Listener(
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: _handlePointerDown,
                            onPointerMove: _handlePointerMove,
                            onPointerUp: (e) => _handlePointerRelease(e.pointer),
                            onPointerCancel: (e) => _handlePointerRelease(e.pointer),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TrackBar extends StatelessWidget {
  const _TrackBar({
    required this.geometry,
    required this.segmentStateAt,
    required this.pulseCtrl,
    required this.disableAnimations,
    required this.repaint,
    required this.restProgressFraction,
    required this.popIndex,
  });

  final ScrubberGeometry geometry;
  final ScrubberSegmentState Function(int flatIndex) segmentStateAt;
  final Animation<double> pulseCtrl;
  final bool disableAnimations;
  final Listenable repaint;
  final double Function() restProgressFraction;
  final int? Function() popIndex;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.yoursSurface(YoursSurfaceRole.controlOverlay),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: palette.border),
            ),
            child: CustomPaint(
              painter: _SegmentsPainter(
                geometry: geometry,
                segmentStateAt: segmentStateAt,
                palette: palette,
                pulseCtrl: pulseCtrl,
                disableAnimations: disableAnimations,
                restProgressFraction: restProgressFraction,
                popIndex: popIndex,
                repaint: repaint,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 5,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BorderRadius _segmentRadius(int index, int count) => BorderRadius.horizontal(
  left: Radius.circular(index == 0 ? 8 : 2),
  right: Radius.circular(index == count - 1 ? 8 : 2),
);

class _SegmentsPainter extends CustomPainter {
  _SegmentsPainter({
    required this.geometry,
    required this.segmentStateAt,
    required this.palette,
    required this.pulseCtrl,
    required this.disableAnimations,
    required this.restProgressFraction,
    required this.popIndex,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ScrubberGeometry geometry;
  final ScrubberSegmentState Function(int flatIndex) segmentStateAt;
  final YoursPalette palette;
  final Animation<double> pulseCtrl;
  final bool disableAnimations;
  final double Function() restProgressFraction;
  final int? Function() popIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final n = geometry.segs.length;
    final pop = popIndex();
    final pulseAlpha = disableAnimations ? 1.0 : (0.45 + 0.55 * pulseCtrl.value);

    for (var i = 0; i < n; i++) {
      var rect = geometry.segs[i];
      if (pop == i) {
        final center = rect.center;
        rect = Rect.fromCenter(
          center: center,
          width: rect.width,
          height: rect.height * 1.45,
        );
      }
      final rrect = _segmentRadius(i, n).toRRect(rect);

      final st = segmentStateAt(i);
      switch (st) {
        case ScrubberSegmentState.done:
          canvas.drawRRect(rrect, Paint()..color = palette.success);
        case ScrubberSegmentState.expected:
          canvas.drawRRect(
            rrect,
            Paint()..color = palette.accent.withValues(alpha: pulseAlpha),
          );
        case ScrubberSegmentState.resting:
          canvas.save();
          canvas.clipRRect(rrect);
          canvas.drawRect(
            rect,
            Paint()..color = palette.accent.withValues(alpha: 0.22),
          );
          final fillW = rect.width * restProgressFraction().clamp(0.0, 1.0);
          if (fillW > 0) {
            canvas.drawRect(
              Rect.fromLTWH(rect.left, rect.top, fillW, rect.height),
              Paint()..color = palette.accent,
            );
          }
          canvas.restore();
        case ScrubberSegmentState.pending:
          canvas.drawRRect(
            rrect,
            Paint()..color = palette.fg.withValues(alpha: 0.13),
          );
      }
    }
  }

  @override
  bool shouldRepaint(_SegmentsPainter oldDelegate) => true;
}

class _ScrubberThumb extends StatelessWidget {
  final YoursGlassCache? shadow;

  const _ScrubberThumb({
    required this.shadow,
    required this.trackWidth,
    required this.trackHeight,
    required this.thumbX,
    required this.thumbW,
    required this.thumbH,
    required this.hc,
    required this.dotColor,
    required this.geometry,
    required this.segmentStateAt,
    required this.pulseCtrl,
    required this.disableAnimations,
    required this.repaint,
    required this.restProgressFraction,
    required this.popIndex,
  });

  final double trackWidth;
  final double trackHeight;
  final double thumbX;
  final double thumbW;
  final double thumbH;
  final double hc;
  final Color dotColor;
  final ScrubberGeometry geometry;
  final ScrubberSegmentState Function(int flatIndex) segmentStateAt;
  final Animation<double> pulseCtrl;
  final bool disableAnimations;
  final Listenable repaint;
  final double Function() restProgressFraction;
  final int? Function() popIndex;

  @override
  Widget build(BuildContext context) {
    final g = context.yoursGlass;
    final tier = YoursGlassTier.of(context);
    final palette = context.yoursPalette;
    final pillRadius = BorderRadius.circular(999);
    final shadowAlpha = ui.lerpDouble(0.25, 0.22, hc)!;
    final shadowDy = ui.lerpDouble(2.0, 12.0, hc)!;
    final shadowBlur = ui.lerpDouble(6.0, 24.0, hc)!;
    final showLens = hc > 0.01;
    Widget? lensContent;
    if (showLens) {
      final overlay = context.yoursSurface(YoursSurfaceRole.controlOverlay);
      lensContent = ColoredBox(
        color: overlay.withValues(alpha: 0.65),
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Transform.translate(
            offset: Offset(-(thumbX - thumbW / 2), -(trackHeight / 2 - thumbH / 2)),
            child: Transform(
              alignment: Alignment.topLeft,
              transform: Matrix4.identity()
                ..translateByDouble(thumbX, trackHeight / 2, 0, 1)
                ..scaleByDouble(1 + 0.55 * hc, 1 + 0.55 * hc, 1, 1)
                ..translateByDouble(-thumbX, -trackHeight / 2, 0, 1),
              child: SizedBox(
                width: trackWidth,
                height: trackHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: overlay.withValues(alpha: overlay.a * hc),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Opacity(
                    opacity: hc,
                    child: CustomPaint(
                      painter: _SegmentsPainter(
                        geometry: geometry,
                        segmentStateAt: segmentStateAt,
                        palette: palette,
                        pulseCtrl: pulseCtrl,
                        disableAnimations: disableAnimations,
                        restProgressFraction: restProgressFraction,
                        popIndex: popIndex,
                        repaint: repaint,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      if (hc > 0.05 && tier != YoursGlassTier.off) {
        final blurSigma = 3.0 * hc;
        lensContent = BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
            tileMode: ui.TileMode.clamp,
          ),
          child: lensContent,
        );
      }
    }

    final restAlpha = (1 - hc).clamp(0.0, 1.0);
    Widget? restPill;
    if (restAlpha > 0.01) {
      restPill = Opacity(
        opacity: restAlpha,
        child: Container(
          decoration: BoxDecoration(
            color: palette.elevated,
            borderRadius: pillRadius,
            border: Border.all(color: palette.border, width: 0.75),
          ),
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return CustomPaint(
      painter: YoursOuterShadowPainter(
        cache: shadow,
        radius: thumbH / 2,
        color: Colors.black.withValues(alpha: shadowAlpha),
        blur: shadowBlur,
        dy: shadowDy,
        spread: 0,
        opacity: 1.0,
      ),
      child: ClipRRect(
        borderRadius: pillRadius,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ?lensContent,
            ?restPill,
            if (showLens)
              Positioned.fill(
                child: Opacity(
                  opacity: hc,
                  child: CustomPaint(
                    painter: _LensGlintPainter(
                      chromaticLeft: g.chromaticLeft,
                      chromaticRight: g.chromaticRight,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LensGlintPainter extends CustomPainter {
  _LensGlintPainter({
    required this.chromaticLeft,
    required this.chromaticRight,
  });

  final Color chromaticLeft;
  final Color chromaticRight;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));

    canvas.save();
    canvas.clipRRect(rrect);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x88FFFFFF),
            Color(0x00FFFFFF),
            Color(0x00FFFFFF),
            Color(0x3DFFFFFF),
          ],
          stops: [0.0, 0.42, 0.72, 1.0],
        ).createShader(rect),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, 8, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [chromaticLeft.withValues(alpha: 0.65), chromaticLeft.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, 8, size.height)),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - 8, 0, 8, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [chromaticRight.withValues(alpha: 0.55), chromaticRight.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(size.width - 8, 0, 8, size.height)),
    );

    canvas.restore();

    canvas.drawRRect(
      rrect.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF5FFFFFF), Color(0x66FFFFFF), Color(0x40000000)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_LensGlintPainter oldDelegate) =>
      oldDelegate.chromaticLeft != chromaticLeft || oldDelegate.chromaticRight != chromaticRight;
}
