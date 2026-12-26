library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;

import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/fog_scene.dart';
import 'package:yours/redesign/design_system/weather/leaf_scene.dart';
import 'package:yours/redesign/design_system/weather/mote_scene.dart';
import 'package:yours/redesign/design_system/weather/rain_scene.dart';
import 'package:yours/redesign/design_system/weather/snow_scene.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';

const int kWeatherBinCount = 44;

const int kWeatherIdle = 0;
const int kWeatherAir = 1;
const int kWeatherRest = 2;
const int kWeatherSlide = 3;
const int kWeatherFall = 4;

const int kWeatherKindMain = 0;
const int kWeatherKindSplash = 1;
const int kWeatherKindDrip = 2;
const int kWeatherKindClump = 3;

/// Surface segment where weather particles can accumulate or rest.
@immutable
class WeatherLedge {
  const WeatherLedge({
    required this.id,
    required this.left,
    required this.right,
    required this.top,
    required this.radius,
  });

  final String id;
  final double left;
  final double right;
  final double top;
  final double radius;

  double get width => right - left;
  double get x0 => left + radius;
  double get x1 => right - radius;
  bool get hasFlatSpan => x1 > x0 + 1;

  @override
  bool operator ==(Object other) =>
      other is WeatherLedge &&
      other.id == id &&
      other.left == left &&
      other.right == right &&
      other.top == top &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(id, left, right, top, radius);
}

double weatherBinX(WeatherLedge ledge, int i) {
  final span = math.max(1.0, ledge.x1 - ledge.x0);
  return ledge.x0 + (i + 0.5) / kWeatherBinCount * span;
}

int weatherBinOf(WeatherLedge ledge, double x) {
  final span = math.max(1.0, ledge.x1 - ledge.x0);
  final raw = ((x - ledge.x0) / span * kWeatherBinCount).floor();
  return raw.clamp(0, kWeatherBinCount - 1);
}

Path buildWeatherPoolPath(WeatherLedge ledge, Float32List bins, double lift) {
  final path = Path()..moveTo(ledge.x0 - 3, ledge.top + lift);
  for (var i = 0; i < kWeatherBinCount; i++) {
    final x = weatherBinX(ledge, i);
    final y = ledge.top - bins[i];
    if (i == 0) {
      path.lineTo(x, y);
    } else {
      final px = weatherBinX(ledge, i - 1);
      final py = ledge.top - bins[i - 1];
      path.quadraticBezierTo(px, py, (px + x) * 0.5, (py + y) * 0.5);
    }
  }
  path.lineTo(
    weatherBinX(ledge, kWeatherBinCount - 1),
    ledge.top - bins[kWeatherBinCount - 1],
  );
  path.lineTo(ledge.x1 + 3, ledge.top + lift);
  path.close();
  return path;
}

Path buildWeatherSurfacePath(WeatherLedge ledge, Float32List bins) {
  final path = Path();
  final step = (ledge.x1 - ledge.x0) / kWeatherBinCount;
  var i = 0;
  while (i < kWeatherBinCount) {
    if (bins[i] <= 0.05) {
      i++;
      continue;
    }
    final runStart = i;
    while (i < kWeatherBinCount && bins[i] > 0.05) {
      i++;
    }
    final runEnd = i - 1;
    var lastX = ledge.x0 + runStart * step;
    var lastY = ledge.top;
    path.moveTo(lastX, lastY);
    for (var j = runStart; j <= runEnd; j++) {
      final x = weatherBinX(ledge, j);
      final y = ledge.top - bins[j];
      path.quadraticBezierTo(lastX, lastY, (lastX + x) * 0.5, (lastY + y) * 0.5);
      lastX = x;
      lastY = y;
    }
    final endX = ledge.x0 + (runEnd + 1) * step;
    path.quadraticBezierTo(lastX, lastY, endX, ledge.top);
  }
  return path;
}

/// Pre-allocated particle record shared across all weather scenes.
final class WeatherParticle {
  int state = kWeatherIdle;
  int kind = kWeatherKindMain;
  int colorIndex = 0;

  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  double age = 0;
  double r = 0;
  double rot = 0;
  double vr = 0;
  double flip = 0;
  double vflip = 0;
  double life = 0;
  double opacity = 1;
  double len = 0;

  double baseX = 0;
  double amp = 0;
  double freq = 0;
  double phase = 0;
  double twinkle = 0;
  bool sink = false;

  double restX = 0;
  double restTimer = 0;

  double theta = 0;
  double side = 0;
  double cornerX = 0;
  double cornerY = 0;
  double cornerRadius = 0;
  double edgeX = 0;
}

WeatherParticle? acquireParticle(List<WeatherParticle> pool) {
  for (var i = 0; i < pool.length; i++) {
    final p = pool[i];
    if (p.state == kWeatherIdle) {
      return p;
    }
  }
  return null;
}

double randRange(math.Random rng, double min, double max) =>
    min + rng.nextDouble() * (max - min);

/// Base simulation & rendering contract for one mood-driven weather effect.
abstract class WeatherScene {
  WeatherScene(this.mood, this.rng, {this.densityScale = 1.0});

  factory WeatherScene.forMood(
    WorkoutMood mood,
    math.Random rng, {
    double densityScale = 1.0,
    Size initialSize = const Size(390, 844),
  }) {
    return switch (mood) {
      WorkoutMood.tired => RainScene(rng, densityScale: densityScale, initialSize: initialSize),
      WorkoutMood.sore => SnowScene(rng, densityScale: densityScale, initialSize: initialSize),
      WorkoutMood.good => LeafScene(rng, densityScale: densityScale, initialSize: initialSize),
      WorkoutMood.great => MoteScene(rng, densityScale: densityScale, initialSize: initialSize),
      WorkoutMood.meh => FogScene(rng, densityScale: densityScale),
    };
  }

  final WorkoutMood mood;
  final math.Random rng;
  final double densityScale;

  double alpha = 0;
  bool active = true;
  double age = 0;
  WeatherLedge? lastLedge;
  String? lastLedgeId;

  void step(double rawDt, WeatherLedge? ledge, Size size) {
    final dt = rawDt <= 0 ? 0.0 : (rawDt > (1 / 30) ? (1 / 30) : rawDt);
    age += dt;
    final nextId = ledge?.id;
    if (nextId != lastLedgeId) {
      if (lastLedgeId != null) {
        shed(lastLedge);
      }
      lastLedgeId = nextId;
      onLedgeChanged(ledge);
    }
    lastLedge = ledge;
    stepScene(dt, ledge, size);
  }

  void syncStaticLedge(WeatherLedge? ledge) {
    final nextId = ledge?.id;
    if (nextId != lastLedgeId) {
      if (lastLedgeId != null) {
        shed(lastLedge);
      }
      lastLedgeId = nextId;
      onLedgeChanged(ledge);
    }
    lastLedge = ledge;
    if (ledge != null) {
      onStaticLedgeAligned(ledge);
    }
  }

  void onLedgeChanged(WeatherLedge? nextLedge) {}

  void onStaticLedgeAligned(WeatherLedge ledge) {}

  void stepScene(double dt, WeatherLedge? ledge, Size size);

  void shed(WeatherLedge? ledge);

  void paint(
    Canvas canvas,
    Size size,
    WeatherPalette palette,
    WeatherRenderResources resources, {
    bool enableShadows = true,
  });
}
