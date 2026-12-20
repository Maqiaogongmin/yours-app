library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

part 'yours_glass_tabs_motion.dart';

typedef GlassTabItemBuilder =
    Widget Function(BuildContext context, int index, Color color, bool insideLens);

/// Visual style for [GlassTabs].
@immutable
class GlassTabsStyle {
  const GlassTabsStyle({
    required this.background,
    required this.highlight,
    required this.highlightShadow,
    required this.clearTint,
    required this.selectedColor,
    required this.unselectedColor,
    required this.rimColor,
    required this.edgeColor,
    required this.chromaticLeft,
    required this.chromaticRight,
    this.highlightBorder,
    this.heldScale = 1.16,
    this.movingScale = 1.07,
  });

  factory GlassTabsStyle.bar(YoursPalette palette, YoursGlass glass) {
    final isDark = palette.brightness == Brightness.dark;
    return GlassTabsStyle(
      background: null,
      highlight: palette.accentSoft,
      highlightShadow: const [],
      clearTint: isDark ? const Color(0x12FFFFFF) : const Color(0x33FFFFFF),
      selectedColor: palette.accent,
      unselectedColor: palette.muted,
      rimColor: glass.rim,
      edgeColor: glass.edge,
      chromaticLeft: glass.chromaticLeft,
      chromaticRight: glass.chromaticRight,
    );
  }

  factory GlassTabsStyle.segmented(YoursPalette palette, YoursGlass glass) {
    final isDark = palette.brightness == Brightness.dark;
    return GlassTabsStyle(
      background: palette.fg.withValues(alpha: 0.06),
      highlight: palette.elevated,
      highlightBorder: isDark ? palette.border : null,
      highlightShadow: isDark
          ? const []
          : const [
              BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1)),
              BoxShadow(color: Color(0x0A000000), spreadRadius: 0.5),
            ],
      clearTint: isDark ? const Color(0x0FFFFFFF) : const Color(0x2EFFFFFF),
      selectedColor: palette.fg,
      unselectedColor: palette.muted,
      rimColor: glass.rim,
      edgeColor: glass.edge,
      chromaticLeft: glass.chromaticLeft,
      chromaticRight: glass.chromaticRight,
    );
  }

  final Color? background;
  final Color highlight;
  final Color? highlightBorder;
  final List<BoxShadow> highlightShadow;
  final Color clearTint;
  final Color selectedColor;
  final Color unselectedColor;
  final Color rimColor;
  final Color edgeColor;
  final Color chromaticLeft;
  final Color chromaticRight;
  final double heldScale;
  final double movingScale;
}

/// Interactive pill/bar tab switcher with a spring-driven magnifying glass lens.
class GlassTabs extends StatefulWidget {
  const GlassTabs({
    super.key,
    required this.count,
    required this.selected,
    required this.onChanged,
    required this.itemBuilder,
    required this.semanticLabels,
    this.semanticGroupLabel,
    this.height = 38,
    this.segmentWidth,
    this.padding = 3,
    this.lensShrink = 0,
    this.style,
  });

  final int count;
  final int selected;
  final ValueChanged<int> onChanged;
  final GlassTabItemBuilder itemBuilder;
  final List<String> semanticLabels;
  final String? semanticGroupLabel;
  final double height;
  final double? segmentWidth;
  final double padding;
  final double lensShrink;
  final GlassTabsStyle? style;

  @override
  State<GlassTabs> createState() => _GlassTabsState();
}

class _GlassTabsState extends State<GlassTabs> with SingleTickerProviderStateMixin {
  final _snapshot = useYoursGlassRasterCache ? SnapshotController() : null;
  final FocusNode _focusNode = FocusNode();
  final _LensMotion _motion = _LensMotion();
  late final Ticker _ticker;
  Duration? _lastElapsed;

  double _totalWidth = 0;
  double _lensWidth = 0;
  double _lensHeight = 0;
  List<double> _centers = const [];
  bool _hasLayout = false;

  int _dragNearestIndex = 0;
  double _dragStartX = 0;
  double _lastDragX = 0;
  bool _moved = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _dragNearestIndex = widget.selected.clamp(0, math.max(0, widget.count - 1));
  }

  @override
  void dispose() {
    _snapshot?.dispose();
    _focusNode.dispose();
    _ticker.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    final dt = prev == null
        ? 0.016
        : ((elapsed - prev).inMicroseconds / 1000000.0).clamp(0.001, 0.032);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final tier = YoursGlassTier.of(context);
    if (disableAnimations) {
      if (_centers.isNotEmpty) {
        _motion.snapTo(_centers[widget.selected.clamp(0, _centers.length - 1)]);
      }
      _stopTicker();
      return;
    }
    final stretchEnabled = tier != YoursGlassTier.off;
    final style = _resolveStyle(context);
    final keepGoing = _motion.step(
      dt,
      heldScale: stretchEnabled ? style.heldScale : 1.0,
      movingScale: stretchEnabled ? style.movingScale : 1.0,
      stretchEnabled: stretchEnabled,
    );
    if (!keepGoing) {
      _stopTicker();
    }
  }

  void _kickTicker() {
    if (!_ticker.isActive) {
      _lastElapsed = null;
      _ticker.start();
    }
  }

  void _stopTicker() {
    _ticker.stop();
    _lastElapsed = null;
  }

  GlassTabsStyle _resolveStyle(BuildContext context) {
    return widget.style ?? GlassTabsStyle.segmented(context.yoursPalette, context.yoursGlass);
  }

  void _updateGeometry(double width) {
    if (width <= 0 || widget.count <= 0) {
      return;
    }
    final p = widget.padding;
    final segW = (width - 2 * p) / widget.count;
    final nextCenters = List<double>.generate(
      widget.count,
      (i) => p + segW * (i + 0.5),
      growable: false,
    );
    final nextLensW = math.max(1.0, segW - widget.lensShrink);
    final nextLensH = math.max(1.0, widget.height - 2 * p);
    final geometryChanged =
        !_hasLayout || (_totalWidth - width).abs() > 0.25 || _centers.length != widget.count;
    _totalWidth = width;
    _lensWidth = nextLensW;
    _lensHeight = nextLensH;
    _centers = nextCenters;
    if (geometryChanged) {
      _hasLayout = true;
      final idx = widget.selected.clamp(0, _centers.length - 1);
      _motion.snapTo(_centers[idx]);
      _stopTicker();
    }
  }

  @override
  void didUpdateWidget(GlassTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected && _centers.isNotEmpty) {
      final idx = widget.selected.clamp(0, _centers.length - 1);
      _dragNearestIndex = idx;
      final disableAnimations = MediaQuery.disableAnimationsOf(context);
      if (disableAnimations) {
        _motion.snapTo(_centers[idx]);
        _stopTicker();
      } else if (!_motion.held) {
        _motion.target = _centers[idx];
        _motion.mode = _LensMode.moving;
        _kickTicker();
      }
    }
  }

  double _rubber(double x) {
    if (_centers.isEmpty) {
      return x;
    }
    final a = _centers.first;
    final b = _centers.last;
    if (x < a) {
      return a - (a - x) * 0.25;
    }
    if (x > b) {
      return b + (x - b) * 0.25;
    }
    return x;
  }

  int _nearestIndex(double x) {
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < _centers.length; i++) {
      final d = (_centers[i] - x).abs();
      if (d < bestDist) {
        best = i;
        bestDist = d;
      }
    }
    return best;
  }

  void _press(double localX) {
    if (_centers.isEmpty) {
      return;
    }
    _dragStartX = localX;
    _lastDragX = localX;
    _moved = false;
    _dragNearestIndex = _nearestIndex(_motion.x);
    if (MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _motion.held = true;
    _motion.mode = _LensMode.held;
    _motion.target = _rubber(localX);
    _kickTicker();
  }

  void _follow(double localX) {
    if (_centers.isEmpty || !_motion.held) {
      return;
    }
    if ((localX - _dragStartX).abs() > 5.0) {
      _moved = true;
    }
    _lastDragX = localX;
    _motion.target = _rubber(localX);
    final nearest = _nearestIndex(_motion.x);
    if (nearest != _dragNearestIndex) {
      _dragNearestIndex = nearest;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _release({required double projectedX}) {
    if (_centers.isEmpty) {
      return;
    }
    final next = _nearestIndex(projectedX);
    _commitIndex(next);
  }

  void _cancel() {
    if (_centers.isEmpty) {
      return;
    }
    final idx = widget.selected.clamp(0, _centers.length - 1);
    _motion.held = false;
    _motion.target = _centers[idx];
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.snapTo(_centers[idx]);
      _stopTicker();
    } else {
      _motion.mode = _LensMode.moving;
      _kickTicker();
    }
  }

  void _commitIndex(int index) {
    final clamped = index.clamp(0, widget.count - 1);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _motion.held = false;
    if (disableAnimations) {
      _motion.snapTo(_centers[clamped]);
      _stopTicker();
    } else {
      _motion.target = _centers[clamped];
      _motion.mode = _LensMode.moving;
      _kickTicker();
    }
    if (clamped != widget.selected) {
      unawaited(HapticFeedback.selectionClick());
      widget.onChanged(clamped);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _commitIndex(widget.selected + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _commitIndex(widget.selected - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildRow(BuildContext context, Color color, {required bool insideLens}) {
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: widget.padding),
        child: Row(
          children: [
            for (var i = 0; i < widget.count; i++)
              Expanded(
                child: SizedBox(
                  height: widget.height,
                  child: widget.itemBuilder(context, i, color, insideLens),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(context);
    final tier = YoursGlassTier.of(context);
    final stretchEnabled = tier != YoursGlassTier.off;
    final fixedWidth = widget.segmentWidth != null
        ? widget.segmentWidth! * widget.count + widget.padding * 2
        : null;

    final tabs = Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticGroupLabel,
        child: SizedBox(
          width: fixedWidth,
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              _updateGeometry(constraints.maxWidth);
              if (!_hasLayout) {
                return const SizedBox.shrink();
              }

              final unselectedRow = RepaintBoundary(
                child: _buildRow(context, style.unselectedColor, insideLens: false),
              );
              final selectedRow = RepaintBoundary(
                child: _buildRow(context, style.selectedColor, insideLens: true),
              );

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragDown: (d) => _press(d.localPosition.dx),
                onHorizontalDragStart: (d) {
                  if (!_motion.held) {
                    _press(d.localPosition.dx);
                  } else {
                    _follow(d.localPosition.dx);
                  }
                },
                onHorizontalDragUpdate: (d) => _follow(d.localPosition.dx),
                onHorizontalDragEnd: (d) {
                  final projected = _moved
                      ? _motion.x + d.velocity.pixelsPerSecond.dx * 0.09
                      : _lastDragX;
                  _release(projectedX: projected);
                },
                onHorizontalDragCancel: _cancel,
                onTapUp: (d) => _release(projectedX: d.localPosition.dx),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (style.background != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: style.background,
                              borderRadius: BorderRadius.circular(widget.height / 2),
                            ),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ClipPath(
                          clipper: _OutsideLensClipper(
                            motion: _motion,
                            lensWidth: _lensWidth,
                            lensHeight: _lensHeight,
                            padding: widget.padding,
                            stretchEnabled: stretchEnabled,
                          ),
                          child: unselectedRow,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: widget.padding,
                      width: _lensWidth,
                      height: _lensHeight,
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _motion,
                          builder: (context, innerChild) {
                            final left = _motion.x - _lensWidth / 2;
                            final sx = _motion.scaleX(enabled: stretchEnabled);
                            final sy = _motion.scaleY(enabled: stretchEnabled);
                            final glassT = _motion.glass;
                            final fill = Color.lerp(style.highlight, style.clearTint, glassT)!;
                            final radius = _lensHeight / 2;

                            final alignedContent = OverflowBox(
                              alignment: Alignment.topLeft,
                              minWidth: _totalWidth,
                              maxWidth: _totalWidth,
                              minHeight: widget.height,
                              maxHeight: widget.height,
                              child: Transform.translate(
                                offset: Offset(-left, -widget.padding),
                                child: innerChild,
                              ),
                            );

                            final restShadows = (glassT < 0.99 && style.highlightShadow.isNotEmpty)
                                ? [
                                    for (final s in style.highlightShadow)
                                      s.copyWith(
                                        color: s.color.withValues(alpha: s.color.a * (1.0 - glassT)),
                                      ),
                                  ]
                                : const <BoxShadow>[];

                            final highlightBorder = style.highlightBorder;
                            final restBorder = (highlightBorder != null && glassT < 0.99)
                                ? Border.all(
                                    color: highlightBorder.withValues(
                                      alpha: highlightBorder.a * (1.0 - glassT),
                                    ),
                                  )
                                : null;

                            Widget pill = ClipRRect(
                              borderRadius: BorderRadius.circular(radius),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: fill,
                                  borderRadius: BorderRadius.circular(radius),
                                  border: restBorder,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    alignedContent,
                                    if (stretchEnabled && glassT > 0.01)
                                      CustomPaint(
                                        painter: _GlassLensRimPainter(
                                          radius: radius,
                                          opacity: glassT,
                                          rimColor: style.rimColor,
                                          edgeColor: style.edgeColor,
                                          chromaticLeft: style.chromaticLeft,
                                          chromaticRight: style.chromaticRight,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );

                            if (style.highlightShadow.isNotEmpty) {
                              pill = DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(radius),
                                  boxShadow: restShadows,
                                ),
                                child: pill,
                              );
                            }

                            return RepaintBoundary(
                              child: Transform.translate(
                                offset: Offset(left, 0),
                                child: Transform.scale(
                                  scaleX: sx,
                                  scaleY: sy,
                                  alignment: Alignment.center,
                                  child: pill,
                                ),
                              ),
                            );
                          },
                          child: selectedRow,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: widget.padding),
                        child: Row(
                          children: [
                            for (var i = 0; i < widget.count; i++)
                              Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: i == widget.selected,
                                  label: widget.semanticLabels[i],
                                  onTap: () => _commitIndex(i),
                                  child: Listener(
                                    behavior: HitTestBehavior.opaque,
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    // Keep the two clipped label rows together while another route covers
    // this one. A moving lens must still paint its spring animation live.
    final snapshot = _snapshot;
    if (snapshot == null) {
      return tabs;
    }
    final transition = ModalRoute.of(context)?.secondaryAnimation;
    if (transition == null) {
      return tabs;
    }
    return AnimatedBuilder(
      animation: transition,
      child: SnapshotWidget(controller: snapshot, child: tabs),
      builder: (context, child) {
        snapshot.allowSnapshotting = !transition.isDismissed && !_ticker.isActive;
        return child!;
      },
    );
  }
}
