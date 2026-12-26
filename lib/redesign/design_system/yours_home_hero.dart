library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/home_weather_controller.dart'
    show HomeWeatherController, HomeWeatherScope;
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Parallax backdrop behind `YoursGlassDayCard`: ambient accent glow paired with
/// either the giant date numeral or five drifting [WorkoutMood] assets.
class YoursHomeHeroBackdrop extends StatelessWidget {
  const YoursHomeHeroBackdrop({
    super.key,
    required this.day,
    required this.trained,
    required this.mood,
    required this.scroll,
  });

  final int day;
  final bool trained;
  final WorkoutMood? mood;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final numColor = trained
        ? palette.accent.withValues(alpha: dark ? 0.40 : 0.42)
        : palette.fg.withValues(alpha: dark ? 0.07 : 0.08);
    final width = MediaQuery.sizeOf(context).width;
    final fadeDuration = disableAnimations
        ? const Duration(milliseconds: 200)
        : const Duration(milliseconds: 450);

    final content = RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: width * 0.34 - 230,
            top: 180 - 230,
            width: 460,
            height: 460,
            child: AnimatedOpacity(
              opacity: (trained || mood != null) ? 1.0 : 0.0,
              duration: fadeDuration,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: mood != null ? 0.5 : 1.0),
                duration: fadeDuration,
                builder: (context, strength, _) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          palette.accent.withValues(alpha: 0.26 * strength),
                          palette.accent.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.72],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: 6,
            top: 0,
            child: AnimatedOpacity(
              opacity: mood == null ? 1.0 : 0.0,
              duration: fadeDuration,
              child: _HomeBlurSwitcher(
                keyValue: day,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: numColor),
                  duration: fadeDuration,
                  builder: (context, animatedColor, _) {
                    return Text(
                      '$day',
                      key: const ValueKey('home-hero-numeral'),
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: 'RobotoCondensed',
                        fontSize: 290,
                        height: 1.0,
                        letterSpacing: -17,
                        fontVariations: const [FontVariation('wght', 800)],
                        color: animatedColor ?? numColor,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: _HomeBlurSwitcher(
              keyValue: mood,
              child: mood == null
                  ? const SizedBox.shrink()
                  : YoursMoodField(mood: mood!, scroll: scroll),
            ),
          ),
        ],
      ),
    );

    if (disableAnimations) {
      return ExcludeSemantics(child: IgnorePointer(child: content));
    }
    return ExcludeSemantics(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: scroll,
          builder: (context, child) {
            final dy = scroll.hasClients ? scroll.offset * 0.4 : 0.0;
            return Transform.translate(offset: Offset(0, dy), child: child);
          },
          child: content,
        ),
      ),
    );
  }
}

class _HomeBlurSwitcher extends StatelessWidget {
  const _HomeBlurSwitcher({required this.keyValue, required this.child});

  final Object? keyValue;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final tier = YoursGlassTier.of(context);
    return AnimatedSwitcher(
      duration: disableAnimations
          ? const Duration(milliseconds: 200)
          : const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topLeft,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (disableAnimations || tier != YoursGlassTier.full) {
          return fade;
        }
        return AnimatedBuilder(
          animation: animation,
          builder: (context, inner) {
            final sigma = (1.0 - animation.value) * 10.0;
            // Keep the iOS mood view mounted when the blur ends.
            return ImageFiltered(
              enabled: sigma > 0.15,
              imageFilter: ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: ui.TileMode.clamp,
              ),
              child: inner,
            );
          },
          child: fade,
        );
      },
      child: KeyedSubtree(key: ValueKey<Object?>(keyValue), child: child),
    );
  }
}

class _EmoSpec {
  const _EmoSpec(this.x0, this.y0, this.size, this.ax, this.ay, this.period);

  final double x0;
  final double y0;
  final double size;
  final double ax;
  final double ay;
  final double period;
}

const _kEmoSpecs = <_EmoSpec>[
  _EmoSpec(14, 34, 118, 10, 8, 9),
  _EmoSpec(238, 6, 92, 8, 10, 11),
  _EmoSpec(132, 150, 150, 14, 9, 13),
  _EmoSpec(-16, 174, 100, 9, 10, 10),
  _EmoSpec(258, 162, 112, 10, 8, 12),
];

/// Floating cluster of 5 mood PNGs rendered behind `YoursGlassDayCard`.
class YoursMoodField extends StatefulWidget {
  const YoursMoodField({super.key, required this.mood, this.scroll});

  final WorkoutMood mood;
  final ScrollController? scroll;

  @override
  State<YoursMoodField> createState() => _YoursMoodFieldState();
}

class _YoursMoodFieldState extends State<YoursMoodField> with SingleTickerProviderStateMixin {
  static const Duration _kPacedInterval = Duration(milliseconds: 33);
  static const double _kPacedDt = 0.033;
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Timer? _pacedTimer;
  HomeWeatherController? _boundWeather;
  double _baseTime = 0;
  bool _offscreen = false;

  void _onPacedTick() {
    _time.value += _kPacedDt;
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _time.value = _baseTime + elapsed.inMicroseconds / 1e6;
    });
    widget.scroll?.addListener(_syncScrollVisibility);
  }

  @override
  void didUpdateWidget(YoursMoodField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scroll != widget.scroll) {
      oldWidget.scroll?.removeListener(_syncScrollVisibility);
      widget.scroll?.addListener(_syncScrollVisibility);
      _syncScrollVisibility();
    }
    if (oldWidget.mood != widget.mood) {
      _syncTicker();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = widget.scroll;
    _offscreen = s != null && s.hasClients && s.offset > 360;
    _syncTicker();
  }

  void _syncScrollVisibility() {
    final s = widget.scroll;
    final next = s != null && s.hasClients && s.offset > 360;
    if (next != _offscreen) {
      _offscreen = next;
      _syncTicker();
      if (_native && mounted) {
        setState(() {});
      }
    }
  }

  bool get _native =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      !MediaQuery.disableAnimationsOf(context) &&
      YoursGlassTier.of(context) != YoursGlassTier.off;

  void _detachWeather() {
    _boundWeather?.removeListener(_onPacedTick);
    _boundWeather = null;
  }

  void _syncTicker() {
    final alwaysStill =
        MediaQuery.disableAnimationsOf(context) || YoursGlassTier.of(context) == YoursGlassTier.off;
    final paused = alwaysStill || _native || !TickerMode.valuesOf(context).enabled || _offscreen;
    final usePaced = !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;
    if (paused) {
      if (_ticker.isActive) {
        _ticker.stop();
      }
      _pacedTimer?.cancel();
      _pacedTimer = null;
      _detachWeather();
      if (alwaysStill) {
        _baseTime = 0;
        _time.value = 0;
      } else {
        _baseTime = _time.value;
      }
    } else if (usePaced) {
      if (_ticker.isActive) {
        _ticker.stop();
      }
      final weather = HomeWeatherScope.read(context)?.controller;
      if (weather != null && weather.isRunning) {
        _pacedTimer?.cancel();
        _pacedTimer = null;
        if (_boundWeather != weather) {
          _detachWeather();
          _boundWeather = weather;
          weather.addListener(_onPacedTick);
        }
      } else {
        _detachWeather();
        _pacedTimer ??= Timer.periodic(_kPacedInterval, (_) => _onPacedTick());
      }
    } else {
      _detachWeather();
      _pacedTimer?.cancel();
      _pacedTimer = null;
      if (!_ticker.isActive) {
        _ticker.start();
      }
    }
  }

  @override
  void dispose() {
    _detachWeather();
    _pacedTimer?.cancel();
    _pacedTimer = null;
    widget.scroll?.removeListener(_syncScrollVisibility);
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    final sx = MediaQuery.sizeOf(context).width / 390.0;
    if (_native) {
      if (!tickerEnabled || _offscreen) {
        return const SizedBox.shrink();
      }
      return UiKitView(
        key: ValueKey((widget.mood, sx)),
        viewType: 'yours/workout-animation',
        creationParamsCodec: const StandardMessageCodec(),
        creationParams: {
          'asset': widget.mood.asset,
          'sprites': [
            for (var k = 0; k < _kEmoSpecs.length; k++) _motion(_kEmoSpecs[k], k, sx),
          ],
        },
      );
    }
    final image = Image.asset(widget.mood.asset, filterQuality: FilterQuality.medium);
    return ValueListenableBuilder<double>(
      valueListenable: _time,
      builder: (context, t, _) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var k = 0; k < _kEmoSpecs.length; k++) _place(_kEmoSpecs[k], k, t, sx, image),
          ],
        );
      },
    );
  }

  Map<String, Object> _motion(_EmoSpec spec, int k, double sx) {
    // Frequencies 1, 4/5 and 3/5 meet again after five periods.
    const samples = 240;
    final duration = 5 * spec.period;
    final x = Float64List(samples + 1);
    final y = Float64List(samples + 1);
    final angle = Float64List(samples + 1);
    for (var i = 0; i <= samples; i++) {
      final pose = _pose(spec, k, duration * i / samples, sx);
      x[i] = pose.$1;
      y[i] = pose.$2;
      angle[i] = pose.$3;
    }
    return {'size': spec.size, 'period': duration, 'x': x, 'y': y, 'angle': angle};
  }

  (double, double, double) _pose(_EmoSpec spec, int k, double t, double sx) {
    final phase = k * 1.7;
    final w = 2 * math.pi / spec.period;
    final x = spec.x0 * sx + spec.ax * math.sin(t * w + phase);
    final y = spec.y0 + spec.ay * math.cos(0.8 * t * w + phase);
    final angle = (6 * math.pi / 180) * math.sin(0.6 * t * w + phase);
    return (x, y, angle);
  }

  Widget _place(_EmoSpec spec, int k, double t, double sx, Widget image) {
    final (x, y, angle) = _pose(spec, k, t, sx);
    return Positioned(
      left: x,
      top: y,
      width: spec.size,
      height: spec.size,
      child: Transform.rotate(angle: angle, child: image),
    );
  }
}
