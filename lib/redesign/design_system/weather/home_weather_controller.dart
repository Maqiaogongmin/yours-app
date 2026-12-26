library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/fog_scene.dart';
import 'package:yours/redesign/design_system/weather/leaf_scene.dart';
import 'package:yours/redesign/design_system/weather/mote_scene.dart';
import 'package:yours/redesign/design_system/weather/rain_scene.dart';
import 'package:yours/redesign/design_system/weather/snow_scene.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_painter.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';

part 'ios_weather.dart';

/// App-wide observer used by [MainShell] to pause weather when routes cover Home.
final RouteObserver<ModalRoute<void>> yoursRouteObserver = RouteObserver<ModalRoute<void>>();

typedef WeatherLedgeSource = WeatherLedge? Function();
typedef WeatherOccludersSource = List<RRect> Function();

/// Owns the live/static mood-weather simulation behind [MainShell].
class HomeWeatherController extends ChangeNotifier {
  HomeWeatherController({
    required TickerProvider vsync,
    math.Random Function()? rngFactory,
  }) : _rngFactory = rngFactory ?? math.Random.new {
    _ticker = vsync.createTicker(_onTick);
  }

  final math.Random Function() _rngFactory;
  late final Ticker _ticker;

  final List<WeatherScene> _outgoing = <WeatherScene>[];
  final ValueNotifier<bool> hasWeatherVisual = ValueNotifier<bool>(false);

  WeatherScene? _current;
  WorkoutMood? _mood;
  WeatherLedgeSource? _ledgeSource;
  WeatherOccludersSource? _occludersSource;
  WeatherLedge? _fallbackBarLedge;
  Size _viewportSize = Size.zero;

  bool _homeTabSelected = true;
  bool _appResumed = true;
  bool _covered = false;
  bool _reduceMotion = false;
  YoursGlassTier _tier = YoursGlassTier.full;
  bool _needsStaticPrewarm = false;

  static const Duration _kPacedInterval = Duration(milliseconds: 33);
  static const double _kPacedDt = 0.033;
  Duration? _lastElapsed;
  Timer? _pacedTimer;
  double _liteAccumulator = 0;
  int _liteTickPhase = 0;

  bool get _usePacedTimer => !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;

  WorkoutMood? get mood => _mood;
  WeatherScene? get currentScene => _current;
  List<WeatherScene> get outgoingScenes => _outgoing;
  final _composited = ValueNotifier<WeatherScene?>(null);
  WeatherLedge? _compositedLedge;
  List<RRect> _compositedOccluders = const <RRect>[];
  bool get isRunning => _ticker.isActive || _pacedTimer != null || _composited.value != null;
  bool get isAppResumed => _appResumed;
  bool get enableShadows => _tier != YoursGlassTier.lite;
  bool get isStaticMode => _reduceMotion || _tier == YoursGlassTier.off;

  double get _densityScale => _tier == YoursGlassTier.lite ? 0.5 : 1.0;

  bool get shouldRun =>
      (_current != null || _outgoing.isNotEmpty) &&
      _homeTabSelected &&
      _appResumed &&
      !_covered &&
      !_reduceMotion &&
      _tier != YoursGlassTier.off;

  WeatherLedge? _resolveLedge() => _ledgeSource?.call() ?? _fallbackBarLedge;
  List<RRect> _resolveOccluders() => _occludersSource?.call() ?? const <RRect>[];

  void setViewportSize(Size size) {
    if (size.isEmpty || _viewportSize == size) {
      return;
    }
    final wasEmpty = _viewportSize.isEmpty;
    _viewportSize = size;
    if (wasEmpty && _needsStaticPrewarm && _current != null) {
      _needsStaticPrewarm = false;
      _runOfflinePrewarm(_current!);
      notifyListeners();
    }
  }

  void setFallbackBarLedge(WeatherLedge? ledge) {
    final changed = _fallbackBarLedge != ledge;
    _fallbackBarLedge = ledge;
    if (changed && _ledgeSource == null && _composited.value != null) {
      refreshStaticLedge();
    }
    if (!isRunning && _current != null && _ledgeSource == null) {
      _syncStaticLedgeSafely();
    }
  }

  void setLedgeSource(WeatherLedgeSource? source) {
    final changed = _ledgeSource != source;
    _ledgeSource = source;
    if (changed && _composited.value != null) {
      refreshStaticLedge();
    }
    if (!isRunning && _current != null) {
      _syncStaticLedgeSafely();
    }
  }

  void _syncStaticLedgeSafely() {
    if (isRunning || _current == null) {
      return;
    }
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && !isRunning && _current != null) {
          _current!.syncStaticLedge(_resolveLedge());
          notifyListeners();
        }
      });
      return;
    }
    _current!.syncStaticLedge(_resolveLedge());
    notifyListeners();
  }

  void setOccludersSource(WeatherOccludersSource? source) {
    final changed = _occludersSource != source;
    _occludersSource = source;
    if (changed && _composited.value != null) {
      refreshStaticLedge();
    }
  }

  void setMood(WorkoutMood? mood) {
    if (_mood == mood) {
      _syncTicker();
      return;
    }
    _mood = mood;
    if (_current != null) {
      final old = _current!;
      old.active = false;
      old.shed(old.lastLedge);
      if (!isStaticMode) {
        _outgoing.add(old);
      }
    }
    if (isStaticMode) {
      _outgoing.clear();
    }

    if (mood == null) {
      _current = null;
      _needsStaticPrewarm = false;
    } else {
      final initialSize = _viewportSize.isEmpty ? const Size(390, 844) : _viewportSize;
      _current = WeatherScene.forMood(
        mood,
        _rngFactory(),
        densityScale: _densityScale,
        initialSize: initialSize,
      );
      if (isStaticMode) {
        if (_viewportSize.isEmpty) {
          _needsStaticPrewarm = true;
          _current!.alpha = 1.0;
        } else {
          _runOfflinePrewarm(_current!);
        }
      }
    }

    _updateHasVisual();
    _syncTicker();
    _notifySafely();
  }

  void _notifySafely() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          notifyListeners();
        }
      });
      return;
    }
    notifyListeners();
  }

  bool _disposed = false;

  void syncEnvironment({
    bool? homeTabSelected,
    bool? appResumed,
    bool? covered,
    bool? reduceMotion,
    YoursGlassTier? tier,
  }) {
    final prevStatic = isStaticMode;
    final prevTier = _tier;

    if (homeTabSelected != null) {
      _homeTabSelected = homeTabSelected;
    }
    if (appResumed != null) {
      _appResumed = appResumed;
    }
    if (covered != null) {
      _covered = covered;
    }
    if (reduceMotion != null) {
      _reduceMotion = reduceMotion;
    }
    if (tier != null) {
      _tier = tier;
    }

    final enteredStatic = !prevStatic && isStaticMode;
    if ((enteredStatic || (prevTier != _tier && _tier == YoursGlassTier.off)) && _current != null) {
      _outgoing.clear();
      if (_viewportSize.isEmpty) {
        _needsStaticPrewarm = true;
        _current!.alpha = 1.0;
      } else if (_current!.age < 4.0) {
        _runOfflinePrewarm(_current!);
      } else {
        _current!.alpha = 1.0;
      }
      _updateHasVisual();
      _notifySafely();
    }
    _syncTicker();
  }

  bool _scrolling = false;

  void _clearComposited() {
    _composited.value = null;
    _compositedLedge = null;
    _compositedOccluders = const <RRect>[];
  }

  void refreshStaticLedge() {
    if (_composited.value != null) {
      final nextLedge = _resolveLedge();
      final nextOccluders = _resolveOccluders();
      if (nextLedge == _compositedLedge &&
          listEquals(nextOccluders, _compositedOccluders)) {
        return;
      }
      _scrolling = true;
      _clearComposited();
      _syncTicker();
      return;
    }
    _scrolling = shouldRun;
    if (isRunning || _current == null) {
      return;
    }
    _current!.syncStaticLedge(_resolveLedge());
    _notifySafely();
  }

  void _runOfflinePrewarm(WeatherScene scene) {
    final size = _viewportSize.isEmpty ? const Size(390, 844) : _viewportSize;
    final ledge = _resolveLedge();
    for (var i = 0; i < 360; i++) {
      scene.step(1 / 30, ledge, size);
    }
    scene.alpha = 1.0;
  }

  void _updateHasVisual() {
    final next = _current != null || _outgoing.isNotEmpty;
    if (hasWeatherVisual.value == next) {
      return;
    }
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          hasWeatherVisual.value = _current != null || _outgoing.isNotEmpty;
        }
      });
      return;
    }
    hasWeatherVisual.value = next;
  }

  void _syncTicker() {
    if (_composited.value != null) {
      if (shouldRun && _current == _composited.value) {
        return;
      }
      _clearComposited();
    }
    if (shouldRun) {
      if (_usePacedTimer) {
        if (_ticker.isActive) {
          _ticker.stop();
          _lastElapsed = null;
        }
        _pacedTimer ??= Timer.periodic(_kPacedInterval, (_) => _advance(_kPacedDt));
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
    if (prev == null) {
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
      _advance(dt);
    } else {
      _advance(math.min(1 / 30, rawDt));
    }
  }

  void _advance(double dt) {
    final size = _viewportSize.isEmpty ? const Size(390, 844) : _viewportSize;
    final ledge = _resolveLedge();

    if (_current != null) {
      _current!.step(dt, ledge, size);
      _current!.alpha = math.min(1.0, _current!.alpha + dt / 0.8);
    }

    for (var i = _outgoing.length - 1; i >= 0; i--) {
      final scene = _outgoing[i];
      scene.step(dt, ledge, size);
      scene.alpha -= dt / 1.2;
      if (scene.alpha <= 0) {
        _outgoing.removeAt(i);
      }
    }

    _updateHasVisual();
    if (_current == null && _outgoing.isEmpty) {
      _syncTicker();
    }
    if (!_scrolling &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        _current != null &&
        _current!.alpha >= 1 &&
        (_current is! FogScene || _current!.age >= FogScene.fadeSeconds) &&
        _outgoing.isEmpty &&
        shouldRun) {
      _ticker.stop();
      _compositedLedge = ledge;
      _compositedOccluders = List<RRect>.unmodifiable(_resolveOccluders());
      _composited.value = _current;
    }
    _scrolling = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _pacedTimer?.cancel();
    _pacedTimer = null;
    _composited.dispose();
    _disposed = true;
    _ticker.dispose();
    hasWeatherVisual.dispose();
    super.dispose();
  }
}

/// Exposes [HomeWeatherController] and the full-screen layer [RenderBox] to descendants.
class HomeWeatherScope extends InheritedWidget {
  const HomeWeatherScope({
    super.key,
    required this.controller,
    required this.layerKey,
    required super.child,
  });

  final HomeWeatherController controller;
  final GlobalKey layerKey;

  RenderBox? get layerBox {
    final ro = layerKey.currentContext?.findRenderObject();
    return ro is RenderBox && ro.attached && ro.hasSize ? ro : null;
  }

  static HomeWeatherScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<HomeWeatherScope>();
  }

  static HomeWeatherScope? read(BuildContext context) {
    return context.getInheritedWidgetOfExactType<HomeWeatherScope>();
  }

  @override
  bool updateShouldNotify(HomeWeatherScope oldWidget) {
    return oldWidget.controller != controller || oldWidget.layerKey != layerKey;
  }
}

/// Decorative weather canvas rendered around tab content inside [MainShell].
class HomeWeatherLayer extends StatefulWidget {
  const HomeWeatherLayer({
    super.key,
    required this.controller,
    required this.layerKey,
    required this.enabled,
    this.child,
  });

  final HomeWeatherController controller;
  final GlobalKey layerKey;
  final bool enabled;
  final Widget? child;

  @override
  State<HomeWeatherLayer> createState() => _HomeWeatherLayerState();
}

class _HomeWeatherLayerState extends State<HomeWeatherLayer> {
  final WeatherRenderResources _resources = WeatherRenderResources();
  final ValueNotifier<WeatherScene?> _readyScene = ValueNotifier<WeatherScene?>(null);

  @override
  void initState() {
    super.initState();
    widget.controller._composited.addListener(_handleCompositedChanged);
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(HomeWeatherLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller._composited.removeListener(_handleCompositedChanged);
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller._composited.addListener(_handleCompositedChanged);
      widget.controller.addListener(_handleControllerChanged);
      _handleCompositedChanged();
    }
    if (!widget.enabled && oldWidget.enabled) {
      _resources.dispose();
    }
  }

  void _handleControllerChanged() {
    final c = widget.controller;
    if (!c.isAppResumed || (c.currentScene == null && c.outgoingScenes.isEmpty)) {
      _resources.dispose();
    }
  }

  void _handleCompositedChanged() {
    if (_readyScene.value != widget.controller._composited.value) {
      _readyScene.value = null;
    }
  }

  @override
  void dispose() {
    widget.controller._composited.removeListener(_handleCompositedChanged);
    widget.controller.removeListener(_handleControllerChanged);
    _readyScene.dispose();
    _resources.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.weatherPalette;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        widget.controller.setViewportSize(size);
        Widget buildNative(WeatherScene scene, {required bool maskOccluders}) => _WeatherView(
          key: ValueKey((scene, palette, size, dpr, maskOccluders)),
          scene: scene,
          controller: widget.controller,
          resources: _resources,
          palette: palette,
          pixelRatio: dpr,
          maskOccluders: maskOccluders,
          onReady: () {
            if (mounted && widget.controller._composited.value == scene) {
              _readyScene.value = scene;
            }
          },
        );
        return Stack(
          key: widget.layerKey,
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: !widget.enabled
                  ? const SizedBox.shrink()
                  : IgnorePointer(
                      child: ExcludeSemantics(
                        child: RepaintBoundary(
                          child: ListenableBuilder(
                            listenable: Listenable.merge([
                              widget.controller._composited,
                              _readyScene,
                            ]),
                            builder: (context, _) {
                              final scene = widget.controller._composited.value;
                              final ready = scene != null && _readyScene.value == scene;
                              final overlayNative =
                                  widget.child != null && (scene is RainScene || scene is SnowScene);
                              final painted = CustomPaint(
                                size: Size.infinite,
                                painter: WeatherPainter(
                                  skyOnly: ready,
                                  repaint: widget.controller,
                                  currentScene: () => widget.controller.currentScene,
                                  outgoingScenes: () => widget.controller.outgoingScenes,
                                  palette: palette,
                                  resources: _resources,
                                  pixelRatio: dpr,
                                  enabled: widget.enabled,
                                  enableShadows: widget.controller.enableShadows,
                                ),
                              );
                              if (scene == null || overlayNative) {
                                return painted;
                              }
                              return Stack(
                                fit: StackFit.expand,
                                children: [painted, buildNative(scene, maskOccluders: false)],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
            ),
            if (widget.child != null) widget.child!,
            if (widget.child != null && widget.enabled)
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: ValueListenableBuilder<WeatherScene?>(
                      valueListenable: widget.controller._composited,
                      builder: (context, scene, _) {
                        if (scene is! RainScene && scene is! SnowScene) {
                          return const SizedBox.shrink();
                        }
                        return buildNative(scene!, maskOccluders: true);
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
