library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

/// Rain weather scene for [WorkoutMood.tired]: angled streaks, ledge splash & pool, corner drips.
class RainScene extends WeatherScene {
  static const strokeWidth = 1.1;
  static const streakDuration = 0.022;
  static const tierWeights = <double>[0.54, 0.72, 0.91];
  static int bucketFor(double opacity) => opacity < 0.63 ? 0 : (opacity < 0.82 ? 1 : 2);
  static double splashAlpha(double age, WeatherPalette palette) =>
      palette.rainAlpha * 1.4 * (1 - age / 0.35).clamp(0.0, 1.0);
  static double dropScale(int state) => state == kWeatherFall ? 1.5 : 1.15;

  RainScene(
    math.Random rng, {
    super.densityScale = 1.0,
    Size initialSize = const Size(390, 844),
  })  : _targetMain = (80 * densityScale).round().clamp(1, 80),
        _pool = List<WeatherParticle>.generate(132, (_) => WeatherParticle()),
        super(WorkoutMood.tired, rng) {
    _timer = randRange(rng, 2, 4);
    for (var i = 0; i < _targetMain; i++) {
      _spawnDrop(init: true, size: initialSize);
    }
  }

  final int _targetMain;
  final List<WeatherParticle> _pool;
  final Float32List bins = Float32List(kWeatherBinCount);
  final List<Float32List> _lineBuckets = <Float32List>[
    Float32List(80 * 4),
    Float32List(80 * 4),
    Float32List(80 * 4),
  ];

  bool _drain = false;
  double _timer = 3;

  List<WeatherParticle> get particles => _pool;

  void _spawnDrop({required bool init, required Size size}) {
    final p = acquireParticle(_pool);
    if (p == null) {
      return;
    }
    final w = size.width > 1 ? size.width : 390.0;
    final h = size.height > 1 ? size.height : 844.0;
    p
      ..state = kWeatherAir
      ..kind = kWeatherKindMain
      ..age = 0
      ..vy = randRange(rng, 640, 840)
      ..vx = 0
      ..x = randRange(rng, -20, w + 110)
      ..y = init ? randRange(rng, -40, h) : randRange(rng, -80, -20)
      ..len = randRange(rng, 10, 18)
      ..opacity = randRange(rng, 0.45, 1.0);
    p.vx = -p.vy * 0.12;
  }

  void _spawnSplash(double x, double top) {
    final p = acquireParticle(_pool);
    if (p == null) {
      return;
    }
    p
      ..state = kWeatherAir
      ..kind = kWeatherKindSplash
      ..age = 0
      ..x = x
      ..y = top - 1
      ..vx = randRange(rng, -70, 70)
      ..vy = -randRange(rng, 70, 150);
  }

  void _spawnDrip(WeatherLedge ledge, int side) {
    final p = acquireParticle(_pool);
    if (p == null) {
      return;
    }
    p
      ..state = kWeatherSlide
      ..kind = kWeatherKindDrip
      ..age = 0
      ..theta = 0
      ..side = side.toDouble()
      ..x = 0
      ..y = 0
      ..vy = 0
      ..r = randRange(rng, 1.8, 2.6)
      ..cornerX = side < 0 ? ledge.left + ledge.radius : ledge.right - ledge.radius
      ..cornerY = ledge.top + ledge.radius
      ..cornerRadius = ledge.radius;
  }

  @override
  void onLedgeChanged(WeatherLedge? nextLedge) {
    bins.fillRange(0, kWeatherBinCount, 0);
    _drain = false;
  }

  @override
  void shed(WeatherLedge? ledge) {
    if (ledge == null) {
      bins.fillRange(0, kWeatherBinCount, 0);
      return;
    }
    var hasWater = false;
    for (var i = 0; i < kWeatherBinCount; i++) {
      if (bins[i] > 0.3) {
        hasWater = true;
        break;
      }
    }
    if (hasWater) {
      _spawnDrip(ledge, -1);
      _spawnDrip(ledge, 1);
      _spawnDrip(ledge, rng.nextDouble() < 0.5 ? -1 : 1);
    }
    _drain = true;
  }

  @override
  void stepScene(double dt, WeatherLedge? ledge, Size size) {
    final h = size.height > 1 ? size.height : 844.0;
    final lp = active ? ledge : null;

    if (_drain) {
      final decay = math.pow(0.02, dt).toDouble();
      for (var i = 0; i < kWeatherBinCount; i++) {
        bins[i] *= decay;
      }
    }

    var activeMain = 0;
    for (var idx = 0; idx < _pool.length; idx++) {
      final p = _pool[idx];
      if (p.state == kWeatherIdle) {
        continue;
      }
      p.age += dt;
      if (p.kind == kWeatherKindSplash) {
        p.vy += 900 * dt;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
        if (p.age > 0.35) {
          p.state = kWeatherIdle;
        }
        continue;
      }
      if (p.kind == kWeatherKindDrip) {
        if (p.state == kWeatherSlide) {
          p.theta += dt * 3.4;
          final th = math.min(math.pi / 2, p.theta);
          final orbit = p.cornerRadius + 1.5;
          p.x = p.cornerX + p.side * orbit * math.sin(th);
          p.y = p.cornerY - orbit * math.cos(th);
          if (p.theta >= math.pi / 2) {
            p.state = kWeatherFall;
            p.vy = 40;
          }
        } else {
          p.vy += 1300 * dt;
          p.y += p.vy * dt;
          if (p.y > h + 20) {
            p.state = kWeatherIdle;
          }
        }
        continue;
      }

      // Main rain streak
      final py = p.y;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (lp != null &&
          py < lp.top &&
          p.y >= lp.top &&
          p.x > lp.left + 2 &&
          p.x < lp.right - 2) {
        p.state = kWeatherIdle;
        if (lp.hasFlatSpan && p.x > lp.x0 && p.x < lp.x1) {
          final bin = weatherBinOf(lp, p.x);
          bins[bin] += 0.12;
          if (bin > 0) {
            bins[bin - 1] += 0.05;
          }
          if (bin < kWeatherBinCount - 1) {
            bins[bin + 1] += 0.05;
          }
        }
        if (rng.nextDouble() < 0.55) {
          _spawnSplash(p.x, lp.top);
          _spawnSplash(p.x, lp.top);
        }
        continue;
      }
      if (p.y > h + 20) {
        p.state = kWeatherIdle;
        continue;
      }
      activeMain++;
    }

    if (active) {
      for (; activeMain < _targetMain; activeMain++) {
        _spawnDrop(init: false, size: size);
      }
    }

    if (ledge != null && ledge.hasFlatSpan && !_drain) {
      final c = math.min(0.45, dt * 7);
      for (var it = 0; it < 2; it++) {
        for (var i = 0; i < kWeatherBinCount; i++) {
          final l = bins[i > 0 ? i - 1 : 0];
          final r = bins[i < kWeatherBinCount - 1 ? i + 1 : kWeatherBinCount - 1];
          bins[i] += c * (l + r - 2 * bins[i]) * 0.5;
        }
      }
      var avg = 0.0;
      for (var i = 0; i < kWeatherBinCount; i++) {
        if (bins[i] > 3.4) {
          bins[i] = 3.4;
        }
        avg += bins[i];
      }
      avg /= kWeatherBinCount;
      _timer -= dt;
      if (avg > 0.8 && _timer < 0) {
        final side = rng.nextDouble() < 0.5 ? -1 : 1;
        _spawnDrip(ledge, side);
        for (var j = 0; j < 6; j++) {
          final idx = side < 0 ? j : kWeatherBinCount - 1 - j;
          bins[idx] = math.max(0.0, bins[idx] - 0.45);
        }
        _timer = math.max(0.35, 1.7 - avg * 0.4) * randRange(rng, 0.7, 1.3);
      }
    }
  }

  @override
  void paint(
    Canvas canvas,
    Size size,
    WeatherPalette palette,
    WeatherRenderResources resources, {
    bool enableShadows = true,
  }) {
    final counts = <int>[0, 0, 0];
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || p.kind != kWeatherKindMain) {
        continue;
      }
      final bucket = bucketFor(p.opacity);
      final n = counts[bucket];
      if (n >= 80) {
        continue;
      }
      final buf = _lineBuckets[bucket];
      final off = n * 4;
      buf[off] = p.x;
      buf[off + 1] = p.y;
      buf[off + 2] = p.x - p.vx * streakDuration;
      buf[off + 3] = p.y - p.len;
      counts[bucket] = n + 1;
    }

    final linePaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    for (var b = 0; b < 3; b++) {
      final count = counts[b];
      if (count == 0) {
        continue;
      }
      linePaint.color = palette.rain.withValues(
        alpha: (palette.rainAlpha * tierWeights[b] * alpha).clamp(0.0, 1.0),
      );
      canvas.drawRawPoints(
        ui.PointMode.lines,
        Float32List.sublistView(_lineBuckets[b], 0, count * 4),
        linePaint,
      );
    }

    final splashPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || p.kind != kWeatherKindSplash) {
        continue;
      }
      splashPaint.color = palette.rain.withValues(
        alpha: (splashAlpha(p.age, palette) * alpha).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(p.x, p.y), 1.0, splashPaint);
    }

    final ledge = lastLedge;
    if (ledge != null && ledge.hasFlatSpan) {
      var hasPool = false;
      for (var i = 0; i < kWeatherBinCount; i++) {
        if (bins[i] > 0.05) {
          hasPool = true;
          break;
        }
      }
      if (hasPool) {
        canvas.drawPath(
          buildWeatherPoolPath(ledge, bins, 0.8),
          Paint()..color = palette.pool.withValues(alpha: palette.pool.a * alpha),
        );
        canvas.drawPath(
          buildWeatherSurfacePath(ledge, bins),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = palette.poolHighlight.withValues(alpha: palette.poolHighlight.a * alpha),
        );
      }
    }

    final dropPaint = Paint()
      ..color = palette.dropFill.withValues(alpha: palette.dropFill.a * alpha);
    final dropHighlight = Paint()
      ..color = palette.poolHighlight.withValues(alpha: palette.poolHighlight.a * alpha);
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || p.kind != kWeatherKindDrip) {
        continue;
      }
      final ry = p.r * dropScale(p.state);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(p.x, p.y), width: p.r * 2, height: ry * 2),
        dropPaint,
      );
      canvas.drawCircle(
        Offset(p.x - p.r * 0.35, p.y - p.r * 0.4),
        p.r * 0.32,
        dropHighlight,
      );
    }
  }
}
