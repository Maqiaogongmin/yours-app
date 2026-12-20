library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_painter.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';

/// Weather simulation dedicated to one mood share poster card (`340 x 544`).
class PosterWeatherController extends ChangeNotifier {
  PosterWeatherController({
    required TickerProvider vsync,
    required this.mood,
    required DateTime date,
    required this.posterSize,
    required this.ledgeBuilder,
    Listenable? layoutRevision,
  })  : _seed = date.year * 10000 + date.month * 100 + date.day,
        _layoutRevision = layoutRevision {
    _ticker = vsync.createTicker(_onTick);
    _layoutRevision?.addListener(_onLayoutChanged);
  }

  final WorkoutMood mood;
  final int _seed;
  final Size posterSize;
  final WeatherLedge? Function() ledgeBuilder;
  final Listenable? _layoutRevision;

  late final Ticker _ticker;
  WeatherScene? _scene;

  bool _visible = true;
  bool _appResumed = true;
  bool _reduceMotion = false;
  YoursGlassTier _tier = YoursGlassTier.full;
  bool _pausedForExport = false;
  bool _prewarmed = false;

  static const Duration _kPacedInterval = Duration(milliseconds: 33);
  static const double _kPacedDt = 0.033;
  Duration? _lastElapsed;
  Timer? _pacedTimer;
  double _liteAccumulator = 0;
  int _liteTickPhase = 0;

  bool get _usePacedTimer => !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;

  WeatherScene? get scene => _scene;
  bool get isRunning => _ticker.isActive || _pacedTimer != null;
  bool get enableShadows => _tier != YoursGlassTier.lite;

  bool get shouldRun =>
      _prewarmed &&
      _scene != null &&
      _visible &&
      _appResumed &&
      !_pausedForExport &&
      !_reduceMotion &&
      _tier != YoursGlassTier.off;

  void prewarmIfNeeded() {
    if (_prewarmed) {
      return;
    }
    _prewarmed = true;
    final density = _tier == YoursGlassTier.lite ? 0.5 : 1.0;
    final scene = WeatherScene.forMood(
      mood,
      math.Random(_seed),
      densityScale: density,
      initialSize: posterSize,
    );
    scene.alpha = 1.0;
    final ledge = ledgeBuilder();
    for (var i = 0; i < 240; i++) {
      scene.step(1 / 30, ledge, posterSize);
    }
    _scene = scene;
    _syncTicker();
    notifyListeners();
  }

  void syncEnvironment({
    bool? visible,
    bool? appResumed,
    bool? reduceMotion,
    YoursGlassTier? tier,
  }) {
    if (visible != null) {
      _visible = visible;
    }
    if (appResumed != null) {
      _appResumed = appResumed;
    }
    if (reduceMotion != null) {
      _reduceMotion = reduceMotion;
    }
    if (tier != null) {
      _tier = tier;
    }
    _syncTicker();
  }

  void pauseForExport() {
    _pausedForExport = true;
    _syncTicker();
  }

  void resumeAfterExport() {
    _pausedForExport = false;
    _syncTicker();
  }

  void _onLayoutChanged() {
    final s = _scene;
    if (s == null || isRunning) {
      return;
    }
    s.syncStaticLedge(ledgeBuilder());
    notifyListeners();
  }

  void _stepPaced() {
    if (_scene == null) {
      return;
    }
    _scene!.step(_kPacedDt, ledgeBuilder(), posterSize);
    notifyListeners();
  }

  void _syncTicker() {
    if (shouldRun) {
      if (_usePacedTimer) {
        if (_ticker.isActive) {
          _ticker.stop();
          _lastElapsed = null;
        }
        _pacedTimer ??= Timer.periodic(_kPacedInterval, (_) => _stepPaced());
      } else {
        _pacedTimer?.cancel();
        _pacedTimer = null;
        if (!_ticker.isActive) {
          _lastElapsed = null;
          _liteAccumulator = 0;
          _liteTickPhase = 0;
          _ticker.start();
        }
      }
    } else {
      if (_ticker.isActive) {
        _ticker.stop();
        _lastElapsed = null;
      }
      _pacedTimer?.cancel();
      _pacedTimer = null;
    }
  }

  void _onTick(Duration elapsed) {
    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    if (prev == null || _scene == null) {
      return;
    }
    final rawDt = (elapsed - prev).inMicroseconds / 1e6;
    if (rawDt <= 0) {
      return;
    }

    if (_tier == YoursGlassTier.lite) {
      _liteAccumulator += rawDt;
      _liteTickPhase++;
      if (_liteTickPhase.isOdd) {
        return;
      }
      final dt = math.min(1 / 30, _liteAccumulator);
      _liteAccumulator = 0;
      _scene!.step(dt, ledgeBuilder(), posterSize);
    } else {
      _scene!.step(math.min(1 / 30, rawDt), ledgeBuilder(), posterSize);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _pacedTimer?.cancel();
    _pacedTimer = null;
    _layoutRevision?.removeListener(_onLayoutChanged);
    _ticker.dispose();
    super.dispose();
  }
}

/// Poster background painter driven by a [PosterWeatherController].
class PosterWeatherBackdrop extends StatelessWidget {
  const PosterWeatherBackdrop({
    super.key,
    required this.controller,
    required this.resources,
    required this.pixelRatio,
  });

  final PosterWeatherController controller;
  final WeatherRenderResources resources;
  final double pixelRatio;

  @override
  Widget build(BuildContext context) {
    final palette = context.weatherPalette;
    return CustomPaint(
      size: controller.posterSize,
      painter: WeatherPainter(
        repaint: controller,
        currentScene: () => controller.scene,
        outgoingScenes: () => const <WeatherScene>[],
        palette: palette,
        resources: resources,
        pixelRatio: pixelRatio,
        enableShadows: controller.enableShadows,
      ),
    );
  }
}
