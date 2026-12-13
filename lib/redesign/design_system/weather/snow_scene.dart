library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

/// Snow weather scene for [WorkoutMood.sore]: drifting flakes, mound accumulation, clumps.
class SnowScene extends WeatherScene {
  SnowScene(
    math.Random rng, {
    super.densityScale = 1.0,
    Size initialSize = const Size(390, 844),
  })  : _targetMain = (80 * densityScale).round().clamp(1, 80),
        _pool = List<WeatherParticle>.generate(104, (_) => WeatherParticle()),
        super(WorkoutMood.sore, rng) {
    _timer = randRange(rng, 2, 4);
    for (var i = 0; i < _targetMain; i++) {
      _spawnFlake(init: true, size: initialSize);
    }
  }

  final int _targetMain;
  final List<WeatherParticle> _pool;
  final Float32List bins = Float32List(kWeatherBinCount);
  final Float32List _rstBuf = Float32List(80 * 4);
  final Float32List _rectBuf = Float32List(80 * 4);
  final Int32List _colorBuf = Int32List(80);
  double _timer = 3;

  List<WeatherParticle> get particles => _pool;

  void _spawnFlake({required bool init, required Size size}) {
    final p = acquireParticle(_pool);
    if (p == null) {
      return;
    }
    final w = size.width > 1 ? size.width : 390.0;
    final h = size.height > 1 ? size.height : 844.0;
    final r = randRange(rng, 1.2, 3.3);
    final bx = randRange(rng, -14, w + 14);
    p
      ..state = kWeatherAir
      ..kind = kWeatherKindMain
      ..age = 0
      ..r = r
      ..vy = 16 + r * 13
      ..baseX = bx
      ..x = bx
      ..y = init ? randRange(rng, -10, h) : randRange(rng, -30, -6)
      ..amp = randRange(rng, 8, 22)
      ..freq = randRange(rng, 0.4, 0.9)
      ..phase = randRange(rng, 0, math.pi * 2)
      ..opacity = randRange(rng, 0.65, 1.0);
  }

  void _spawnClumps(WeatherLedge ledge, int from, int to, int dir) {
    var mass = 0.0;
    for (var i = from; i < to; i++) {
      mass += bins[i] * 0.75;
      bins[i] *= 0.25;
    }
    final span = to - from;
    if (span <= 0) {
      return;
    }
    final n = math.min(12, (mass / 3).round());
    for (var j = 0; j < n; j++) {
      final p = acquireParticle(_pool);
      if (p == null) {
        return;
      }
      final i = from + rng.nextInt(span);
      p
        ..state = kWeatherSlide
        ..kind = kWeatherKindClump
        ..age = 0
        ..x = weatherBinX(ledge, i)
        ..y = ledge.top
        ..r = randRange(rng, 2.2, 4.4)
        ..vx = dir * randRange(rng, 50, 95)
        ..vy = 0
        ..edgeX = dir < 0 ? ledge.left + 4 : ledge.right - 4;
    }
  }

  @override
  void onLedgeChanged(WeatherLedge? nextLedge) {
    bins.fillRange(0, kWeatherBinCount, 0);
  }

  @override
  void shed(WeatherLedge? ledge) {
    if (ledge == null) {
      bins.fillRange(0, kWeatherBinCount, 0);
      return;
    }
    _spawnClumps(ledge, 0, kWeatherBinCount >> 1, -1);
    _spawnClumps(ledge, kWeatherBinCount >> 1, kWeatherBinCount, 1);
    bins.fillRange(0, kWeatherBinCount, 0);
  }

  @override
  void stepScene(double dt, WeatherLedge? ledge, Size size) {
    final h = size.height > 1 ? size.height : 844.0;
    final lp = active ? ledge : null;

    var activeMain = 0;
    for (var idx = 0; idx < _pool.length; idx++) {
      final p = _pool[idx];
      if (p.state == kWeatherIdle) {
        continue;
      }
      p.age += dt;
      if (p.kind == kWeatherKindClump) {
        if (p.state == kWeatherSlide) {
          p.x += p.vx * dt;
          p.y = (ledge != null ? ledge.top : p.y) - p.r * 0.6;
          if (ledge == null || (p.vx < 0 ? p.x < p.edgeX : p.x > p.edgeX)) {
            p.state = kWeatherFall;
            p.vy = -20;
          }
        } else {
          p.vy += 620 * dt;
          p.x += p.vx * 0.6 * dt;
          p.y += p.vy * dt;
          if (p.y > h + 20) {
            p.state = kWeatherIdle;
          }
        }
        continue;
      }

      // Main snowflake
      final py = p.y;
      p.y += p.vy * dt;
      p.baseX += -6 * dt;
      p.x = p.baseX + p.amp * math.sin(p.freq * age + p.phase);

      if (lp != null && lp.hasFlatSpan && p.x > lp.x0 - 4 && p.x < lp.x1 + 4) {
        final bin = weatherBinOf(lp, p.x);
        final surfaceY = lp.top - bins[bin];
        if (py < surfaceY && p.y >= surfaceY) {
          p.state = kWeatherIdle;
          final amount = p.r * 0.8;
          bins[bin] += amount;
          if (bin > 0) {
            bins[bin - 1] += amount * 0.5;
          }
          if (bin < kWeatherBinCount - 1) {
            bins[bin + 1] += amount * 0.5;
          }
          continue;
        }
      }
      if (p.y > h + 10) {
        p.state = kWeatherIdle;
        continue;
      }
      activeMain++;
    }

    if (active) {
      for (; activeMain < _targetMain; activeMain++) {
        _spawnFlake(init: false, size: size);
      }
    }

    if (ledge != null && ledge.hasFlatSpan && active) {
      final c = math.min(0.3, dt * 2.4);
      for (var i = 0; i < kWeatherBinCount; i++) {
        final l = bins[i > 0 ? i - 1 : 0];
        final r = bins[i < kWeatherBinCount - 1 ? i + 1 : kWeatherBinCount - 1];
        bins[i] += c * (l + r - 2 * bins[i]) * 0.5;
      }
      var maxBin = 0.0;
      for (var i = 0; i < kWeatherBinCount; i++) {
        final edgeTaper = math.min(
          1.0,
          (math.min(i, kWeatherBinCount - 1 - i) + 1) / 5.0,
        );
        final cap = 9.0 * edgeTaper;
        if (bins[i] > cap) {
          bins[i] = cap;
        }
        if (bins[i] > maxBin) {
          maxBin = bins[i];
        }
      }
      _timer -= dt;
      if ((maxBin > 6.5 || _timer < 0) && maxBin > 2.5) {
        final leftSide = rng.nextDouble() < 0.5;
        final from = leftSide ? 0 : (kWeatherBinCount * 0.68).round();
        final to = leftSide ? (kWeatherBinCount * 0.32).round() : kWeatherBinCount;
        _spawnClumps(ledge, from, to, leftSide ? -1 : 1);
        _timer = randRange(rng, 9, 15);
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
    final atlas = resources.ensureAtlas(palette, resources.atlasScale > 0 ? resources.atlasScale : 1);
    final spriteScale = resources.atlasScale;
    final srcRect = resources.snowRect(withShadow: enableShadows);
    final halfCell = WeatherRenderResources.cellSize * 0.5 * spriteScale;

    var count = 0;
    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || p.kind != kWeatherKindMain || count >= 80) {
        continue;
      }
      final sc = p.r / (WeatherRenderResources.snowBaseRadius * spriteScale);
      final off = count * 4;
      _rstBuf[off] = sc;
      _rstBuf[off + 1] = 0;
      _rstBuf[off + 2] = p.x - sc * halfCell;
      _rstBuf[off + 3] = p.y - sc * halfCell;

      _rectBuf[off] = srcRect.left;
      _rectBuf[off + 1] = srcRect.top;
      _rectBuf[off + 2] = srcRect.right;
      _rectBuf[off + 3] = srcRect.bottom;

      final a = (alpha * p.opacity * 255).round().clamp(0, 255);
      _colorBuf[count] = (a << 24) | 0x00FFFFFF;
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

    final ledge = lastLedge;
    final snowColor = palette.snow.withValues(alpha: palette.snow.a * alpha);
    final shadowPaint = enableShadows
        ? (Paint()
          ..color = palette.snowShadow.withValues(alpha: palette.snowShadow.a * alpha)
          ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3))
        : null;
    final snowPaint = Paint()..color = snowColor;

    if (ledge != null && ledge.hasFlatSpan) {
      var hasMound = false;
      for (var i = 0; i < kWeatherBinCount; i++) {
        if (bins[i] > 0.05) {
          hasMound = true;
          break;
        }
      }
      if (hasMound) {
        final mound = buildWeatherPoolPath(ledge, bins, 0.6);
        if (shadowPaint != null) {
          canvas.save();
          canvas.translate(0, 1);
          canvas.drawPath(mound, shadowPaint);
          canvas.restore();
        }
        canvas.drawPath(mound, snowPaint);
      }
    }

    for (var i = 0; i < _pool.length; i++) {
      final p = _pool[i];
      if (p.state == kWeatherIdle || p.kind != kWeatherKindClump) {
        continue;
      }
      final mainPos = Offset(p.x, p.y);
      final subPos = Offset(p.x + p.r * 0.7, p.y + p.r * 0.2);
      if (shadowPaint != null) {
        canvas.drawCircle(mainPos, p.r, shadowPaint);
        canvas.drawCircle(subPos, p.r * 0.7, shadowPaint);
      }
      canvas.drawCircle(mainPos, p.r, snowPaint);
      canvas.drawCircle(subPos, p.r * 0.7, snowPaint);
    }
  }
}
