library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

class FogLayerSpec {
  const FogLayerSpec(this.yFrac, this.velocity, this.alpha, this.scaleY, this.phase);

  final double yFrac;
  final double velocity;
  final double alpha;
  final double scaleY;
  final double phase;
}

const List<FogLayerSpec> fogLayers = <FogLayerSpec>[
  FogLayerSpec(0.17, 6, 0.55, 1.05, 0.0),
  FogLayerSpec(0.43, 11, 0.80, 1.00, 0.37),
  FogLayerSpec(0.70, 17, 1.00, 1.30, 0.71),
];

/// Drifting multi-layer fog & ledge fog cushion for [WorkoutMood.meh].
class FogScene extends WeatherScene {
  static const fadeSeconds = 2.5;
  FogScene(math.Random rng, {super.densityScale = 1.0}) : super(WorkoutMood.meh, rng);

  @override
  void stepScene(double dt, WeatherLedge? ledge, Size size) {}

  @override
  void shed(WeatherLedge? ledge) {}

  @override
  void paint(
    Canvas canvas,
    Size size,
    WeatherPalette palette,
    WeatherRenderResources resources, {
    bool enableShadows = true,
  }) {
    final fogImg = resources.ensureFogTexture(
      size.width,
      palette,
      resources.atlasScale > 0 ? resources.atlasScale : 1,
    );
    final w2 = resources.fogLogicalWidth;
    if (w2 <= 0) {
      return;
    }
    const h2 = WeatherRenderResources.fogLogicalHeight;
    final src = Rect.fromLTWH(0, 0, fogImg.width.toDouble(), fogImg.height.toDouble());
    final fadeIn = math.min(1.0, age / fadeSeconds);
    final layerPaint = Paint()..filterQuality = ui.FilterQuality.low;

    for (final l in fogLayers) {
      final rawOff = age * l.velocity + l.phase * w2;
      final off = ((rawOff % w2) + w2) % w2;
      final hh = h2 * l.scaleY;
      final y = size.height * l.yFrac - hh * 0.5 + 6 * math.sin(age * 0.15 + l.phase * 6);
      final layerAlpha = (alpha * l.alpha * palette.fogAlpha * fadeIn).clamp(0.0, 1.0);
      if (layerAlpha <= 0.001) {
        continue;
      }
      layerPaint.color = Color.fromRGBO(255, 255, 255, layerAlpha);
      canvas.drawImageRect(fogImg, src, Rect.fromLTWH(-off, y, w2, hh), layerPaint);
      canvas.drawImageRect(fogImg, src, Rect.fromLTWH(w2 - off, y, w2, hh), layerPaint);
    }

    final ledge = lastLedge;
    if (ledge != null && ledge.width > 1) {
      final cx = (ledge.left + ledge.right) * 0.5;
      final rx = ledge.width * 0.5;
      const ry = 20.0;
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(ledge.left - 20, ledge.top - 60, ledge.width + 40, 62),
      );
      canvas.translate(cx, ledge.top);
      canvas.scale(1.0, ry / rx);
      final edgeAlpha = palette.fogEdgeAlpha * fadeIn * alpha;
      final gradPaint = Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          rx,
          <Color>[
            palette.fog.withValues(alpha: edgeAlpha),
            palette.fog.withValues(alpha: edgeAlpha * 0.45),
            palette.fog.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.6, 1.0],
        );
      canvas.drawCircle(Offset.zero, rx, gradPaint);
      canvas.restore();
    }
  }
}
