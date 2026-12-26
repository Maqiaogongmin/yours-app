library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';

/// Synchronous `ui.Image` sprite & seamless fog texture cache for weather painting.
class WeatherRenderResources {
  ui.Image? _atlas;
  double _atlasScale = 0;
  Color? _atlasSnow;
  Color? _atlasShadow;

  ui.Image? _fog;
  int _fogWidthBucket = 0;
  double _fogScale = 0;
  Color? _fogColor;
  double _fogLogicalWidth = 0;
  double _pixelRatio = 1.0;

  static const double cellSize = 32.0;
  static const double snowBaseRadius = 4.0;
  static const double moteBaseRadius = 3.0;
  static const double fogLogicalHeight = 230.0;

  double get atlasScale => _atlasScale;
  double get fogLogicalWidth => _fogLogicalWidth;
  double get pixelRatio => _pixelRatio;
  bool get hasAtlas => _atlas != null;
  bool get hasFog => _fog != null;

  set pixelRatio(double value) {
    if (value > 0) {
      _pixelRatio = value;
    }
  }

  Rect snowRect({required bool withShadow}) {
    final cell = withShadow ? 0 : 1;
    return Rect.fromLTWH(cell * cellSize * _atlasScale, 0, cellSize * _atlasScale, cellSize * _atlasScale);
  }

  Rect get moteRect =>
      Rect.fromLTWH(2 * cellSize * _atlasScale, 0, cellSize * _atlasScale, cellSize * _atlasScale);

  ui.Image ensureAtlas(WeatherPalette palette, double pixelRatio) {
    final scale = pixelRatio.clamp(1.0, 4.0);
    if (_atlas != null &&
        (_atlasScale - scale).abs() < 0.05 &&
        _atlasSnow == palette.snow &&
        _atlasShadow == palette.snowShadow) {
      return _atlas!;
    }
    _atlas?.dispose();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    // Cell 0: snowflake with drop shadow
    const half = cellSize * 0.5;
    canvas.drawCircle(
      const Offset(half, half + 0.5),
      snowBaseRadius,
      Paint()
        ..color = palette.snowShadow
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3),
    );
    canvas.drawCircle(
      const Offset(half, half),
      snowBaseRadius,
      Paint()..color = palette.snow,
    );

    // Cell 1: plain snowflake (lite tier)
    canvas.drawCircle(
      const Offset(cellSize + half, half),
      snowBaseRadius,
      Paint()..color = palette.snow,
    );

    // Cell 2: white mote halo + core tinted via BlendMode.modulate
    const moteCenter = Offset(cellSize * 2 + half, half);
    canvas.drawCircle(
      moteCenter,
      moteBaseRadius * 4,
      Paint()..color = const Color(0x29FFFFFF),
    );
    canvas.drawCircle(
      moteCenter,
      moteBaseRadius,
      Paint()..color = const Color(0xE6FFFFFF),
    );

    final picture = recorder.endRecording();
    try {
      final w = (cellSize * 3 * scale).ceil();
      final h = (cellSize * scale).ceil();
      _atlas = picture.toImageSync(w, h);
    } finally {
      picture.dispose();
    }
    _atlasScale = scale;
    _atlasSnow = palette.snow;
    _atlasShadow = palette.snowShadow;
    return _atlas!;
  }

  ui.Image ensureFogTexture(double viewportWidth, WeatherPalette palette, double pixelRatio) {
    final safeWidth = viewportWidth > 1 ? viewportWidth : 390.0;
    final bucket = (safeWidth / 24).round() * 24;
    final scale = pixelRatio.clamp(1.0, 3.5);
    if (_fog != null &&
        _fogWidthBucket == bucket &&
        (_fogScale - scale).abs() < 0.05 &&
        _fogColor == palette.fog) {
      return _fog!;
    }
    _fog?.dispose();
    final w2 = (bucket * 1.6).round().clamp(160, 2400).toDouble();
    const h2 = fogLogicalHeight;
    final rng = math.Random(42);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    for (var i = 0; i < 54; i++) {
      final x = rng.nextDouble() * w2;
      final y = h2 * 0.5 + (rng.nextDouble() - 0.5) * h2 * 0.42;
      final rx = 55.0 + rng.nextDouble() * (150.0 - 55.0);
      final ry = rx * (0.26 + rng.nextDouble() * (0.42 - 0.26));
      final a = 0.08 + rng.nextDouble() * (0.20 - 0.08);

      for (final ox in <double>[-w2, 0.0, w2]) {
        canvas.save();
        canvas.translate(x + ox, y);
        canvas.scale(1.0, ry / rx);
        final paint = Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            rx,
            <Color>[
              palette.fog.withValues(alpha: a),
              palette.fog.withValues(alpha: a * 0.55),
              palette.fog.withValues(alpha: 0.0),
            ],
            const <double>[0.0, 0.55, 1.0],
          );
        canvas.drawCircle(Offset.zero, rx, paint);
        canvas.restore();
      }
    }

    final picture = recorder.endRecording();
    try {
      _fog = picture.toImageSync((w2 * scale).ceil(), (h2 * scale).ceil());
    } finally {
      picture.dispose();
    }
    _fogWidthBucket = bucket;
    _fogScale = scale;
    _fogColor = palette.fog;
    _fogLogicalWidth = w2;
    return _fog!;
  }

  void releaseAtlas() {
    _atlas?.dispose();
    _atlas = null;
    _atlasScale = 0;
  }

  void releaseFog() {
    _fog?.dispose();
    _fog = null;
    _fogWidthBucket = 0;
    _fogScale = 0;
  }

  void dispose() {
    releaseAtlas();
    releaseFog();
  }
}
