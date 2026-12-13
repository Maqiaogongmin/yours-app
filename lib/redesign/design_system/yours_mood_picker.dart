library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

const int _kBurstCount = 5;
const Duration _kHoldInterval = Duration(milliseconds: 550);
const int _kMaxParticles = 60;
const double _kRise = 450;
const double _kLaunchSpread = 6;
const double _kClimbSpread = 78;
const Cubic _kThrowCurve = Cubic(0.4, 0.3, 0.5, 1.0);

class _ThrowParticle {
  _ThrowParticle({
    required this.id,
    required this.asset,
    required this.origin,
    required this.x0,
    required this.drift,
    required this.tiltDeg,
    required this.travel,
    required this.scale,
    required this.blurRatio,
    required this.fadeAt,
    required this.durationMs,
    required this.delayMs,
    required this.startMs,
  });

  final int id;
  final String asset;
  final Offset origin;
  final double x0;
  final double drift;
  final double tiltDeg;
  final double travel;
  final double scale;
  final double blurRatio;
  final double fadeAt;
  final double durationMs;
  final double delayMs;
  final int startMs;
}

/// Horizontal row of 5 post-workout mood buttons with "throw it up the screen"
/// emoji burst particles on tap or press-and-hold.
///
/// Tapping the already-selected mood (without holding) clears the selection (`null`).
class YoursMoodPicker extends StatefulWidget {
  const YoursMoodPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final WorkoutMood? value;
  final ValueChanged<WorkoutMood?> onChanged;

  @override
  State<YoursMoodPicker> createState() => _YoursMoodPickerState();
}

class _YoursMoodPickerState extends State<YoursMoodPicker>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  final Map<WorkoutMood, GlobalKey> _itemKeys = {
    for (final m in WorkoutMood.values) m: GlobalKey(),
  };
  final List<_ThrowParticle> _particles = <_ThrowParticle>[];
  late final Ticker _ticker;
  OverlayEntry? _overlayEntry;
  Timer? _holdStartTimer;
  Timer? _holdRepeatTimer;
  WorkoutMood? _pressedMood;
  bool _wasSelectedOnDown = false;
  bool _holdTriggered = false;
  int _seed = 0;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _stopHold();
    _removeOverlay();
    _ticker.dispose();
    super.dispose();
  }

  double _rand(double min, double max) => min + _rng.nextDouble() * (max - min);

  void _onTick(Duration elapsed) {
    _elapsed = elapsed;
    final nowMs = elapsed.inMilliseconds;
    _particles.removeWhere((p) => nowMs - p.startMs >= p.delayMs + p.durationMs);
    if (_particles.isEmpty) {
      _ticker.stop();
      _removeOverlay();
      return;
    }
    _overlayEntry?.markNeedsBuild();
  }

  void _ensureOverlayAndTicker() {
    if (!mounted) {
      return;
    }
    if (_overlayEntry == null) {
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay == null) {
        return;
      }
      _overlayEntry = OverlayEntry(builder: _buildParticleOverlay);
      overlay.insert(_overlayEntry!);
    }
    if (!_ticker.isActive) {
      _elapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _particles.clear();
  }

  void _spawnBurst(WorkoutMood mood) {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final box = _itemKeys[mood]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return;
    }
    final origin = box.localToGlobal(box.size.center(Offset.zero));
    final nowMs = _ticker.isActive ? _elapsed.inMilliseconds : 0;

    for (var i = 0; i < _kBurstCount; i++) {
      final lane = _rand(-1, 1);
      final dir = lane < 0 ? -1.0 : 1.0;
      _particles.add(
        _ThrowParticle(
          id: ++_seed,
          asset: mood.asset,
          origin: origin,
          x0: lane * _kLaunchSpread,
          drift: lane * _kClimbSpread,
          tiltDeg: _rand(1, 4) * dir,
          travel: _kRise * _rand(0.86, 1.0),
          scale: _rand(0.78, 1.05),
          blurRatio: _rand(0.18, 0.30),
          fadeAt: _rand(0.55, 0.88),
          durationMs: _rand(1400, 1800),
          delayMs: i * 250.0,
          startMs: nowMs,
        ),
      );
    }
    if (_particles.length > _kMaxParticles) {
      _particles.removeRange(0, _particles.length - _kMaxParticles);
    }
    _ensureOverlayAndTicker();
  }

  void _stopHold() {
    _holdStartTimer?.cancel();
    _holdStartTimer = null;
    _holdRepeatTimer?.cancel();
    _holdRepeatTimer = null;
  }

  void _handlePointerDown(WorkoutMood mood) {
    _stopHold();
    _wasSelectedOnDown = widget.value == mood;
    setState(() => _pressedMood = mood);
    _holdTriggered = false;
    unawaited(HapticFeedback.selectionClick());

    if (!_wasSelectedOnDown) {
      widget.onChanged(mood);
      _spawnBurst(mood);
      _holdRepeatTimer = Timer.periodic(_kHoldInterval, (_) {
        if (!mounted) {
          _stopHold();
          return;
        }
        _holdTriggered = true;
        _spawnBurst(mood);
      });
    } else {
      // Quick tap deselects on pointer up; holding triggers continuous bursts.
      _holdStartTimer = Timer(const Duration(milliseconds: 280), () {
        if (!mounted) {
          return;
        }
        _holdTriggered = true;
        _spawnBurst(mood);
        _holdRepeatTimer = Timer.periodic(_kHoldInterval, (_) {
          if (!mounted) {
            _stopHold();
            return;
          }
          _spawnBurst(mood);
        });
      });
    }
  }

  void _handlePointerUp(WorkoutMood mood, {required bool isCancel}) {
    final held = _holdTriggered;
    final toggleOff = !isCancel && _wasSelectedOnDown && !held;
    _wasSelectedOnDown = false;
    _stopHold();
    if (_pressedMood != null && mounted) {
      setState(() => _pressedMood = null);
    }
    if (toggleOff) {
      widget.onChanged(null);
    }
  }

  Widget _buildParticleOverlay(BuildContext context) {
    const size = 34.0;
    final nowMs = _elapsed.inMilliseconds;
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          for (final p in _particles) _buildSingleParticle(p, nowMs, size),
        ],
      ),
    );
  }

  Widget _buildSingleParticle(_ThrowParticle p, int nowMs, double size) {
    final localMs = nowMs - p.startMs - p.delayMs;
    if (localMs < 0) {
      return const SizedBox.shrink();
    }
    final u = (localMs / p.durationMs).clamp(0.0, 1.0);
    final e = _kThrowCurve.transform(u);

    final dx = p.x0 + p.drift * e;
    final dy = -p.travel * e;

    final scale = _evalScale(e, p.scale);
    final rotDeg = _evalTilt(e, p.tiltDeg);
    final opacity = _evalOpacity(e, p.fadeAt);
    final blurSigma = e <= 0.12
        ? 0.0
        : (((e - 0.12) / 0.88) * p.blurRatio * size).clamp(0.0, 8.0);

    Widget emoji = Image.asset(
      p.asset,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    );
    if (blurSigma > 0.25) {
      emoji = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
          tileMode: ui.TileMode.clamp,
        ),
        child: emoji,
      );
    }

    return Positioned(
      key: ValueKey<int>(p.id),
      left: p.origin.dx - size / 2 + dx,
      top: p.origin.dy - size / 2 + dy,
      width: size,
      height: size,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: rotDeg * math.pi / 180,
          child: Transform.scale(scale: scale, child: emoji),
        ),
      ),
    );
  }

  double _evalScale(double t, double target) {
    if (t < 0.10) {
      final k = Curves.easeOut.transform(t / 0.10);
      return ui.lerpDouble(0.6, target * 1.15, k)!;
    }
    if (t < 0.22) {
      final k = Curves.easeOut.transform((t - 0.10) / 0.12);
      return ui.lerpDouble(target * 1.15, target, k)!;
    }
    final k = Curves.easeOut.transform((t - 0.22) / 0.78);
    return ui.lerpDouble(target, target * 0.75, k)!;
  }

  double _evalTilt(double t, double tilt) {
    if (t < 0.30) {
      final k = Curves.easeInOut.transform(t / 0.30);
      return ui.lerpDouble(0, tilt, k)!;
    }
    if (t < 0.65) {
      final k = Curves.easeInOut.transform((t - 0.30) / 0.35);
      return ui.lerpDouble(tilt, -tilt * 0.65, k)!;
    }
    final k = Curves.easeInOut.transform((t - 0.65) / 0.35);
    return ui.lerpDouble(-tilt * 0.65, tilt * 0.35, k)!;
  }

  double _evalOpacity(double t, double fadeAt) {
    if (t < 0.03) {
      return (t / 0.03).clamp(0.0, 1.0);
    }
    if (t < fadeAt) {
      return 1.0;
    }
    return ((1.0 - t) / math.max(0.01, 1.0 - fadeAt)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          for (final mood in WorkoutMood.values)
            _MoodButton(
              itemKey: _itemKeys[mood]!,
              mood: mood,
              selected: widget.value == mood,
              pressed: _pressedMood == mood,
              dimmed: widget.value != null && widget.value != mood,
              duration: duration,
              palette: palette,
              onDown: () => _handlePointerDown(mood),
              onUp: () => _handlePointerUp(mood, isCancel: false),
              onCancel: () => _handlePointerUp(mood, isCancel: true),
            ),
        ],
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.itemKey,
    required this.mood,
    required this.selected,
    required this.pressed,
    required this.dimmed,
    required this.duration,
    required this.palette,
    required this.onDown,
    required this.onUp,
    required this.onCancel,
  });

  final GlobalKey itemKey;
  final WorkoutMood mood;
  final bool selected;
  final bool pressed;
  final bool dimmed;
  final Duration duration;
  final YoursPalette palette;
  final VoidCallback onDown;
  final VoidCallback onUp;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final targetScale = pressed ? 0.92 : (selected ? 1.15 : 1.0);
    return Semantics(
      button: true,
      selected: selected,
      label: mood.label(context.l10n),
      child: GestureDetector(
        key: ValueKey<String>('mood-picker-${mood.key}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => onDown(),
        onTapUp: (_) => onUp(),
        onTapCancel: onCancel,
        child: AnimatedOpacity(
          duration: duration,
          opacity: dimmed ? 0.48 : 1.0,
          child: AnimatedScale(
            duration: pressed ? const Duration(milliseconds: 90) : duration,
            curve: Curves.easeOutCubic,
            scale: targetScale,
            child: AnimatedContainer(
              key: itemKey,
              duration: duration,
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? palette.panel : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected ? palette.border : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Image.asset(
                mood.asset,
                width: 32,
                height: 32,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
