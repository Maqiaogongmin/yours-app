library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

/// Warm floating light motes & top-right sun glow for [WorkoutMood.great].
class MoteScene extends WeatherScene {
  MoteScene(
    math.Random rng, {
    super.densityScale = 1.0,
    Size initialSize = const Size(390, 844),
  }) : _targetMain = (26 * densityScale).round().clamp(1, 26),
       _pool = List<WeatherParticle>.generate(32, (_) => WeatherParticle()),
       super(WorkoutMood.great, rng) {
    for (var i = 0; i < _targetMain; i++) {
      _spawnMote(init: true, size: initialSize);
    }
  }

  final int _targetMain;
  final List<WeatherParticle> _pool;
  final Float32List _rstBuf = Float32List(32 * 4);
  final Float32List _rectBuf = Float32List(32 * 4);
  final Int32List _colorBuf = Int32List(32);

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

  void _spawnMote({required bool init, required Size size}) {
    final p = acquireParticle(_pool);
    if (p == null) {
      return;
    }
    final w = size.width > 1 ? size.width : 390.0;
    final h = size.height > 1 ? size.height : 844.0;
    final life = randRange(rng, 6, 12);
    final sink = rng.nextDouble() < 0.4;
    p
      ..state = kWeatherAir
      ..kind = kWeatherKindMain
      ..r = randRange(rng, 0.9, 2.4)
      ..x = randRange(rng, 0, w)
      ..y = randRange(rng, 60, math.max(80, h - 40))
      ..vx = randRange(rng, -8, 8)
      ..vy = sink ? randRange(rng, 10, 20) : randRange(rng, -12, 4)
      ..sink = sink
      ..life = life
      ..age = init ? randRange(rng, 0, life * 0.8) : 0
      ..twinkle = randRange(rng, 1.5, 3.5)
      ..phase = randRange(rng, 0, math.pi * 2);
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
      p.y = ledge.top - p.r - 0.5;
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
        ..vy = -randRange(rng, 10, 22)
        ..sink = false;
    }
  }

  @override
  void stepScene(double dt, WeatherLedge? ledge, Size size) {
    final h = size.height > 1 ? size.height : 844.0;
    final lp = active ? ledge : null;

    var restCount = 0;
    for (var i = 0; i < _pool.length; i++) {
      if (_pool[i].state == kWeatherRest) {
        restCount++;
      }
    }

    final damp = math.pow(0.995, dt * 60).toDouble();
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
        p.y = ledge.top - p.r - 0.5;
        p.restTimer -= dt;
        if (p.restTimer < 0) {
          p
            ..state = kWeatherAir
            ..vy = -randRange(rng, 10, 22)
            ..sink = false;
        }
        continue;
      }

      final py = p.y;
      p.vx += randRange(rng, -18, 18) * dt;
      p.vx *= damp;
      p.x += p.vx * dt;
      p.y += p.vy * dt;

      if (lp != null &&
          lp.hasFlatSpan &&
          p.sink &&
          py < lp.top - p.r - 0.5 &&
          p.y >= lp.top - p.r - 0.5 &&
          p.x > lp.x0 &&
          p.x < lp.x1 &&
          restCount < 5) {
        p
          ..state = kWeatherRest
          ..restX = p.x - lp.left
          ..y = lp.top - p.r - 0.5
          ..restTimer = randRange(rng, 2.5, 5.0);
        restCount++;
        continue;
      }

      if (p.age > p.life || p.y > h + 10 || p.y < 40) {
        p.state = kWeatherIdle;
        continue;
      }
      airborneMain++;
    }

    if (active) {
      for (; airborneMain < _targetMain; airborneMain++) {
        _spawnMote(init: false, size: size);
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
    final pulse = 1.0 + 0.04 * math.sin(age * 0.7);
    final glowCenter = Offset(size.width * 0.84, 70);
    final glowRadius = 320.0 * pulse;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          glowRadius,
          <Color>[
            palette.glow.withValues(alpha: palette.glowAlpha * alpha),
            palette.glow.withValues(alpha: 0.0),
          ],
        ),
    );

    final atlas = resources.ensureAtlas(
      palette,
      resources.atlasScale > 0 ? resources.atlasScale : 1,
    );
    final spriteScale = resources.atlasScale;
    final srcRect = resources.moteRect;
    final halfCell = WeatherRenderResources.cellSize * 0.5 * spriteScale;
    final rgb = palette.mote.toARGB32() & 0x00FFFFFF;

    var count = 0;
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || count >= 32) {
        continue;
      }
      final a = moteOpacity(p);

      final sc = p.r / (WeatherRenderResources.moteBaseRadius * spriteScale);
      final off = count * 4;
      _rstBuf[off] = sc;
      _rstBuf[off + 1] = 0;
      _rstBuf[off + 2] = p.x - sc * halfCell;
      _rstBuf[off + 3] = p.y - sc * halfCell;

      _rectBuf[off] = srcRect.left;
      _rectBuf[off + 1] = srcRect.top;
      _rectBuf[off + 2] = srcRect.right;
      _rectBuf[off + 3] = srcRect.bottom;

      final ia = (alpha * a * 255).round().clamp(0, 255);
      _colorBuf[count] = (ia << 24) | rgb;
      count++;
    }

    if (count > 0) {
      canvas.drawRawAtlas(
        atlas,
        Float32List.sublistView(_rstBuf, 0, count * 4),
        Float32List.sublistView(_rectBuf, 0, count * 4),
        Int32List.sublistView(_colorBuf, 0, count),
        BlendMode.modulate,
        null,
        Paint()..filterQuality = ui.FilterQuality.low,
      );
    }

    final sparklePaint = Paint()
      ..color = palette.mote.withValues(alpha: 0.7 * alpha)
      ..strokeWidth = 1.0;
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state != kWeatherRest) {
        continue;
      }
      final arm = (0.5 + 0.5 * math.sin(p.age * 5)) * p.r * 4;
      canvas.drawLine(Offset(p.x - arm, p.y), Offset(p.x + arm, p.y), sparklePaint);
      canvas.drawLine(Offset(p.x, p.y - arm), Offset(p.x, p.y + arm), sparklePaint);
    }
  }
}

double moteOpacity(WeatherParticle p) {
  final fade = math.min(
    1.0,
    math.min(p.age / 1.2, (p.life - p.age) / 1.2),
  );
  final tw = 0.55 + 0.45 * math.sin(p.age * p.twinkle + p.phase);
  return math.max(0.0, fade) * (p.state == kWeatherRest ? 1.0 : tw);
}
