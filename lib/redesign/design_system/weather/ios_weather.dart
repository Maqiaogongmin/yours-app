part of 'home_weather_controller.dart';

/// Feed the existing simulation to Core Animation in short runs. The display
/// interpolates between physics samples, including during fast rain.
class _WeatherView extends StatefulWidget {
  const _WeatherView({
    super.key,
    required this.scene,
    required this.controller,
    required this.resources,
    required this.palette,
    required this.pixelRatio,
    required this.maskOccluders,
    required this.onReady,
  });

  final WeatherScene scene;
  final HomeWeatherController controller;
  final WeatherRenderResources resources;
  final WeatherPalette palette;
  final double pixelRatio;
  final bool maskOccluders;
  final VoidCallback onReady;

  @override
  State<_WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<_WeatherView> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      UiKitView(viewType: 'yours/weather', onPlatformViewCreated: _start);

  Future<void> _start(int id) async {
    final channel = BasicMessageChannel<Object?>('yours/weather/$id', const StandardMessageCodec());
    final scene = widget.scene;
    final palette = widget.palette;
    final size = widget.controller._viewportSize;
    final resources = widget.resources;
    final config = <String, Object>{
      'mood': scene.mood.key,
      'scale': widget.pixelRatio,
      'glow': palette.glow.withValues(alpha: palette.glowAlpha).toARGB32(),
      'snow': palette.snow.toARGB32(),
      'shadow': palette.snowShadow.toARGB32(),
      'mote': palette.mote.toARGB32(),
      'rain': palette.rain.toARGB32(),
      'rainWidth': RainScene.strokeWidth,
      'pool': palette.pool.toARGB32(),
      'highlight': palette.poolHighlight.toARGB32(),
      'drop': palette.dropFill.toARGB32(),
      'leaves': [for (final color in palette.leafColors) color.toARGB32()],
      'width': size.width,
      'height': size.height,
      'age': scene.age,
    };
    if (scene is FogScene) {
      final fog = resources.ensureFogTexture(size.width, palette, widget.pixelRatio);
      final fogBytes = await fog.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted || fogBytes == null) {
        return;
      }
      config['fog'] = fogBytes.buffer.asUint8List();
      config['fogWidth'] = resources.fogLogicalWidth;
      config['layers'] = [
        for (final l in fogLayers)
          [
            size.height * l.yFrac,
            l.velocity,
            l.alpha * palette.fogAlpha,
            WeatherRenderResources.fogLogicalHeight * l.scaleY,
            l.phase,
          ],
      ];
      config['edge'] = palette.fog.withValues(alpha: palette.fogEdgeAlpha).toARGB32();
    }
    if (!mounted || widget.controller._composited.value != scene) {
      return;
    }
    final particles = switch (scene) {
      MoteScene() => scene.particles,
      LeafScene() => scene.particles,
      RainScene() => scene.particles,
      SnowScene() => scene.particles,
      _ => const <WeatherParticle>[],
    };
    final bins = switch (scene) {
      RainScene() => scene.bins,
      SnowScene() => scene.bins,
      _ => null,
    };
    final ledge = widget.controller._resolveLedge();
    if (ledge != null) {
      config['ledge'] = [ledge.left, ledge.top, ledge.right, ledge.radius];
    }
    if (widget.maskOccluders) {
      final occluders = widget.controller._resolveOccluders();
      if (occluders.isNotEmpty) {
        config['occluders'] = [
          for (final r in occluders) [r.left, r.top, r.width, r.height, r.tlRadiusX],
        ];
      }
    }
    // Retain the painted frame until the native layer has its textures.
    unawaited(channel.send(config));
    if (particles.isEmpty) {
      widget.onReady();
      resources.releaseFog();
      return;
    }
    const frames = 30;
    final active = List<Float32List?>.filled(particles.length, null);
    final pool = bins == null ? null : Float32List((frames + 1) * bins.length);
    void send() {
      if (!mounted || widget.controller._composited.value != scene) {
        _timer?.cancel();
        return;
      }
      final currentLedge = widget.controller._resolveLedge();
      final tracks = <Float32List>[];
      active.fillRange(0, active.length, null);
      for (var frame = 0; frame <= frames; frame++) {
        if (frame > 0) {
          scene.step(1 / frames, currentLedge, size);
        }
        if (bins != null) {
          pool!.setAll(frame * bins.length, bins);
        }
        for (var i = 0; i < particles.length; i++) {
          final p = particles[i];
          if (p.state == kWeatherIdle) {
            active[i] = null;
            continue;
          }
          final streak = scene is RainScene && p.kind == kWeatherKindMain;
          // A reused pool slot starts a new trajectory, never a line
          // between the old particle's death and the next spawn.
          if (active[i] == null || p.age == 0) {
            // Header: first sample, count, kind, radius, tint, length, streak dx.
            // Each sample carries x, y, opacity and two shape parameters.
            final track = Float32List(7 + (streak ? 2 : frames + 1 - frame) * 5);
            track[0] = frame.toDouble();
            track[2] = p.kind.toDouble();
            track[3] = p.r;
            track[4] = p.colorIndex.toDouble();
            track[5] = p.len;
            track[6] = p.vx * RainScene.streakDuration;
            tracks.add(track);
            active[i] = track;
          }
          final t = active[i]!;
          if (streak && t[1] > 0) {
            // Constant velocity. Only the end point changes after spawning.
            t[1]++;
            t[12] = p.x;
            t[13] = p.y;
            continue;
          }
          final j = 7 + t[1].toInt() * 5;
          t[1]++;
          t[j] = p.x;
          t[j + 1] = p.y;
          t[j + 2] = 1;
          if (scene is MoteScene) {
            t[j + 2] = moteOpacity(p);
            t[j + 3] = p.state == kWeatherRest ? (0.5 + 0.5 * math.sin(p.age * 5)) * p.r * 4 : 0;
          } else if (scene is LeafScene) {
            t[j + 3] = p.rot;
            t[j + 4] = math.max(0.16, math.cos(p.flip).abs());
          } else if (scene is SnowScene && p.kind == kWeatherKindMain) {
            t[j + 2] = p.opacity;
          } else if (scene is RainScene) {
            if (p.kind == kWeatherKindMain) {
              t[j + 2] = palette.rainAlpha * RainScene.tierWeights[RainScene.bucketFor(p.opacity)];
            } else if (p.kind == kWeatherKindSplash) {
              t[j + 2] = RainScene.splashAlpha(p.age, palette);
            } else {
              t[j + 4] = RainScene.dropScale(p.state);
            }
          }
        }
      }
      unawaited(channel.send({'tracks': tracks, 'pool': pool, 'frames': frames}));
    }

    send();
    widget.onReady();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => send());
  }
}
