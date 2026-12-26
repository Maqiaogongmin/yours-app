library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/weather/fog_scene.dart';
import 'package:yours/redesign/design_system/weather/mote_scene.dart';
import 'package:yours/redesign/design_system/weather/snow_scene.dart';
import 'package:yours/redesign/design_system/weather/weather_atlas.dart';
import 'package:yours/redesign/design_system/weather/weather_palette.dart';
import 'package:yours/redesign/design_system/weather/weather_scene.dart';

/// Paints the full-height mood sky gradient and active/outgoing [WeatherScene]s.
class WeatherPainter extends CustomPainter {
  WeatherPainter({
    required super.repaint,
    required this.currentScene,
    required this.outgoingScenes,
    required this.palette,
    required this.resources,
    required this.pixelRatio,
    this.enabled = true,
    this.skyOnly = false,
    this.enableShadows = true,
    this.origin = Offset.zero,
  });

  final WeatherScene? Function() currentScene;
  final List<WeatherScene> Function() outgoingScenes;
  final WeatherPalette palette;
  final WeatherRenderResources resources;
  final double pixelRatio;
  final bool enabled;
  final bool skyOnly;
  final bool enableShadows;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    if (!enabled || size.isEmpty) {
      return;
    }
    final outgoing = outgoingScenes();
    final current = currentScene();
    if (outgoing.isEmpty && current == null) {
      resources.dispose();
      return;
    }

    resources.pixelRatio = pixelRatio;
    if (skyOnly) {
      resources.dispose();
    } else {
      final usesFog = current is FogScene || outgoing.any((s) => s is FogScene);
      if (!usesFog) {
        resources.releaseFog();
      }
      final usesAtlas = current is MoteScene ||
          current is SnowScene ||
          outgoing.any((s) => s is MoteScene || s is SnowScene);
      if (usesAtlas) {
        resources.ensureAtlas(palette, pixelRatio);
      } else {
        resources.releaseAtlas();
      }
    }

    final shifted = origin != Offset.zero;
    if (shifted) {
      canvas.save();
      canvas.translate(-origin.dx, -origin.dy);
    }

    for (var i = 0; i < outgoing.length; i++) {
      _paintScene(canvas, size, outgoing[i]);
    }
    if (current != null) {
      _paintScene(canvas, size, current);
    }

    if (shifted) {
      canvas.restore();
    }
  }

  void _paintScene(Canvas canvas, Size size, WeatherScene scene) {
    final a = scene.alpha.clamp(0.0, 1.0);
    if (a <= 0.001) {
      return;
    }
    _paintSky(canvas, size, scene.mood, a);
    if (skyOnly) {
      return;
    }
    scene.paint(
      canvas,
      size,
      palette,
      resources,
      enableShadows: enableShadows,
    );
  }

  void _paintSky(Canvas canvas, Size size, WorkoutMood mood, double alpha) {
    final sky = palette.skyForMood(mood);
    final floor = palette.skyFloorForMood(mood);
    final shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      <Color>[
        sky.withValues(alpha: alpha),
        sky.withValues(alpha: 0.62 * alpha),
        sky.withValues(alpha: floor * alpha),
      ],
      const <double>[0.0, 0.5, 1.0],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(WeatherPainter oldDelegate) {
    return oldDelegate.skyOnly != skyOnly ||
        oldDelegate.palette != palette ||
        oldDelegate.resources != resources ||
        oldDelegate.enabled != enabled ||
        oldDelegate.enableShadows != enableShadows ||
        (oldDelegate.pixelRatio - pixelRatio).abs() > 0.05 ||
        oldDelegate.origin != origin;
  }
}
