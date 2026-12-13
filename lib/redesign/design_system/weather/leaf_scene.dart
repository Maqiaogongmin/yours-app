library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

/// Drifting autumn leaves for [WorkoutMood.good] with periodic gusts.
class LeafScene extends WeatherScene {
  LeafScene(
    math.Random rng, {
    super.densityScale = 1.0,
    Size initialSize = const Size(390, 844),
  })  : _targetAirborne = (9 * densityScale).round().clamp(1, 9),
        _pool = List<WeatherParticle>.generate(16, (_) => WeatherParticle()),
        super(WorkoutMood.good, rng) {
    _gustTimer = randRange(rng, 5, 8);
    for (var i = 0; i < _targetAirborne; i++) {
      _spawnLeaf(init: true, size: initialSize);
    }
  }

  final int _targetAirborne;
  final List<WeatherParticle> _pool;
  double _gustTimer = 6;
  double _gust = 0;

  List<WeatherParticle> get particles => _pool;

  int get restingCount {
    var count = 0;
    for (var i = 0; i < _pool.length; i++) {
      if (_pool[i].state == kWeatherRest) {
        count++;
      }
    }
    return count;
  }

  void _spawnLeaf({required bool init, required Size size}) {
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
      ..r = randRange(rng, 7, 11.5)
      ..x = init ? randRange(rng, -20, w) : randRange(rng, -60, w * 0.55)
      ..y = init ? randRange(rng, -20, h * 0.9) : randRange(rng, -40, -14)
      ..vy = randRange(rng, 34, 58)
      ..vx = randRange(rng, 12, 30)
      ..rot = randRange(rng, 0, math.pi * 2)
      ..vr = randRange(rng, -2.2, 2.2)
      ..flip = randRange(rng, 0, math.pi * 2)
      ..vflip = randRange(rng, 2, 4.2)
      ..colorIndex = rng.nextInt(4);
  }

  @override
  void onStaticLedgeAligned(WeatherLedge ledge) {
    if (!ledge.hasFlatSpan) {
      return;
    }
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state != kWeatherRest) {
        continue;
      }
      p.x = (ledge.left + p.restX).clamp(ledge.x0, ledge.x1);
      p.y = ledge.top - p.r * 0.28;
    }
  }

  @override
  void shed(WeatherLedge? ledge) {
    if (ledge == null) {
      for (var i = 0; i < _pool.length; i++) {
        if (_pool[i].state == kWeatherRest) {
          _pool[i].state = kWeatherIdle;
        }
      }
      return;
    }
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state != kWeatherRest) {
        continue;
      }
      p
        ..state = kWeatherAir
        ..vx = randRange(rng, 140, 220)
        ..vy = -randRange(rng, 40, 90);
    }
  }

  @override
  void stepScene(double dt, WeatherLedge? ledge, Size size) {
    final w = size.width > 1 ? size.width : 390.0;
    final h = size.height > 1 ? size.height : 844.0;
    final lp = active ? ledge : null;

    _gustTimer -= dt;
    if (_gustTimer < 0) {
      _gust = 1.5;
      _gustTimer = randRange(rng, 7, 12);
      for (var i = 0; i < _pool.length; i++) {
        final p = _pool[i];
        if (p.state == kWeatherRest && rng.nextDouble() < 0.85) {
          p
            ..state = kWeatherAir
            ..vx = randRange(rng, 150, 230)
            ..vy = -randRange(rng, 40, 90)
            ..vr = randRange(rng, -5, 5);
        }
      }
    }
    _gust = math.max(0.0, _gust - dt);
    final wind = 26.0 + math.sin(math.min(1.0, _gust / 1.5) * math.pi) * 230.0;

    var restCount = 0;
    for (var i = 0; i < _pool.length; i++) {
      if (_pool[i].state == kWeatherRest) {
        restCount++;
      }
    }

    var airborneMain = 0;
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle) {
        continue;
      }
      p.age += dt;
      if (p.state == kWeatherRest) {
        if (ledge == null || !ledge.hasFlatSpan) {
          p.state = kWeatherIdle;
          continue;
        }
        p.x = (ledge.left + p.restX).clamp(ledge.x0, ledge.x1);
        p.y = ledge.top - p.r * 0.28;
        continue;
      }

      final py = p.y;
      p.vx += (wind + 12 * math.sin(p.age * 1.3 + p.rot) - p.vx) * math.min(1.0, dt * 1.6);
      p.x += p.vx * dt;
      p.y += (p.vy + 14 * math.sin(p.age * 2.1 + p.colorIndex)) * dt;
      p.rot += p.vr * dt;
      p.flip += p.vflip * dt;

      if (lp != null &&
          lp.hasFlatSpan &&
          py < lp.top - p.r * 0.3 &&
          p.y >= lp.top - p.r * 0.3 &&
          p.x > lp.x0 &&
          p.x < lp.x1 &&
          p.vy > 0 &&
          _gust <= 0 &&
          rng.nextDouble() < 0.6 &&
          restCount < 6) {
        p
          ..state = kWeatherRest
          ..restX = p.x - lp.left
          ..y = lp.top - p.r * 0.28
          ..rot = (rng.nextDouble() < 0.5 ? 0.0 : math.pi) + randRange(rng, -0.18, 0.18)
          ..flip = 1.25;
        restCount++;
        continue;
      }

      if (p.y > h + 30 || p.x > w + 40 || p.y < -80) {
        p.state = kWeatherIdle;
        continue;
      }
      airborneMain++;
    }

    if (active) {
      for (; airborneMain < _targetAirborne; airborneMain++) {
        _spawnLeaf(init: false, size: size);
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
    final veinPaint = Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.18 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle) {
        continue;
      }
      final leafColor = palette.leafColors[p.colorIndex % palette.leafColors.length];
      fillPaint.color = leafColor.withValues(alpha: leafColor.a * alpha);
      final r = p.r;

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rot);
      canvas.scale(1.0, math.max(0.16, math.cos(p.flip).abs()));

      final leaf = Path()
        ..moveTo(-r, 0)
        ..quadraticBezierTo(0, -r * 0.64, r, 0)
        ..quadraticBezierTo(0, r * 0.64, -r, 0)
        ..close();
      canvas.drawPath(leaf, fillPaint);
      canvas.drawLine(Offset(-r * 0.92, 0), Offset(r * 0.8, 0), veinPaint);
      canvas.restore();
    }
  }
}
