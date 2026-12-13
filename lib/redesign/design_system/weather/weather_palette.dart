library;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';

/// Theme colors for the mood-driven home & poster weather effects.
@immutable
class WeatherPalette extends ThemeExtension<WeatherPalette> {
  const WeatherPalette({
    required this.skyGreat,
    required this.skyGood,
    required this.skyMeh,
    required this.skyTired,
    required this.skySore,
    required this.skyFloorMeh,
    required this.skyFloorSore,
    required this.fog,
    required this.fogAlpha,
    required this.fogEdgeAlpha,
    required this.rain,
    required this.rainAlpha,
    required this.pool,
    required this.dropFill,
    required this.poolHighlight,
    required this.snow,
    required this.snowShadow,
    required this.mote,
    required this.glow,
    required this.glowAlpha,
    required this.leafColors,
  });

  final Color skyGreat;
  final Color skyGood;
  final Color skyMeh;
  final Color skyTired;
  final Color skySore;
  final double skyFloorMeh;
  final double skyFloorSore;
  final Color fog;
  final double fogAlpha;
  final double fogEdgeAlpha;
  final Color rain;
  final double rainAlpha;
  final Color pool;
  final Color dropFill;
  final Color poolHighlight;
  final Color snow;
  final Color snowShadow;
  final Color mote;
  final Color glow;
  final double glowAlpha;
  final List<Color> leafColors;

  Color skyForMood(WorkoutMood mood) {
    return switch (mood) {
      WorkoutMood.great => skyGreat,
      WorkoutMood.good => skyGood,
      WorkoutMood.meh => skyMeh,
      WorkoutMood.tired => skyTired,
      WorkoutMood.sore => skySore,
    };
  }

  double skyFloorForMood(WorkoutMood mood) {
    return switch (mood) {
      WorkoutMood.meh => skyFloorMeh,
      WorkoutMood.sore => skyFloorSore,
      _ => 0.0,
    };
  }

  static const light = WeatherPalette(
    skyGreat: Color.fromARGB(255, 250, 224, 196),
    skyGood: Color.fromARGB(255, 238, 224, 202),
    skyMeh: Color.fromARGB(255, 206, 211, 219),
    skyTired: Color.fromARGB(255, 190, 199, 211),
    skySore: Color.fromARGB(255, 193, 207, 224),
    skyFloorMeh: 0.3,
    skyFloorSore: 0.5,
    fog: Color.fromARGB(255, 132, 142, 156),
    fogAlpha: 0.95,
    fogEdgeAlpha: 0.50,
    rain: Color.fromARGB(255, 78, 92, 116),
    rainAlpha: 0.34,
    pool: Color.fromRGBO(120, 152, 196, 0.30),
    dropFill: Color.fromRGBO(120, 152, 196, 0.75),
    poolHighlight: Color.fromRGBO(255, 255, 255, 0.90),
    snow: Color(0xFFFFFFFF),
    snowShadow: Color.fromRGBO(60, 72, 92, 0.55),
    mote: Color.fromARGB(255, 216, 111, 50),
    glow: Color.fromARGB(255, 216, 111, 50),
    glowAlpha: 0.15,
    leafColors: <Color>[
      Color(0xFFC9783A),
      Color(0xFFB05B2C),
      Color(0xFF7F8E4E),
      Color(0xFFD49A4E),
    ],
  );

  static const dark = WeatherPalette(
    skyGreat: Color.fromARGB(255, 46, 31, 26),
    skyGood: Color.fromARGB(255, 38, 32, 28),
    skyMeh: Color.fromARGB(255, 38, 40, 54),
    skyTired: Color.fromARGB(255, 22, 28, 40),
    skySore: Color.fromARGB(255, 31, 40, 58),
    skyFloorMeh: 0.0,
    skyFloorSore: 0.0,
    fog: Color.fromARGB(255, 196, 202, 226),
    fogAlpha: 0.60,
    fogEdgeAlpha: 0.32,
    rain: Color.fromARGB(255, 200, 214, 235),
    rainAlpha: 0.42,
    pool: Color.fromRGBO(170, 200, 240, 0.34),
    dropFill: Color.fromRGBO(170, 200, 240, 0.75),
    poolHighlight: Color.fromRGBO(255, 255, 255, 0.60),
    snow: Color(0xFFFFFFFF),
    snowShadow: Color.fromRGBO(0, 0, 0, 0.35),
    mote: Color.fromARGB(255, 255, 184, 112),
    glow: Color.fromARGB(255, 232, 121, 58),
    glowAlpha: 0.22,
    leafColors: <Color>[
      Color(0xFFE08A45),
      Color(0xFFC9693A),
      Color(0xFFA3AE6C),
      Color(0xFFE6B35E),
    ],
  );

  @override
  WeatherPalette copyWith({
    Color? skyGreat,
    Color? skyGood,
    Color? skyMeh,
    Color? skyTired,
    Color? skySore,
    double? skyFloorMeh,
    double? skyFloorSore,
    Color? fog,
    double? fogAlpha,
    double? fogEdgeAlpha,
    Color? rain,
    double? rainAlpha,
    Color? pool,
    Color? dropFill,
    Color? poolHighlight,
    Color? snow,
    Color? snowShadow,
    Color? mote,
    Color? glow,
    double? glowAlpha,
    List<Color>? leafColors,
  }) {
    return WeatherPalette(
      skyGreat: skyGreat ?? this.skyGreat,
      skyGood: skyGood ?? this.skyGood,
      skyMeh: skyMeh ?? this.skyMeh,
      skyTired: skyTired ?? this.skyTired,
      skySore: skySore ?? this.skySore,
      skyFloorMeh: skyFloorMeh ?? this.skyFloorMeh,
      skyFloorSore: skyFloorSore ?? this.skyFloorSore,
      fog: fog ?? this.fog,
      fogAlpha: fogAlpha ?? this.fogAlpha,
      fogEdgeAlpha: fogEdgeAlpha ?? this.fogEdgeAlpha,
      rain: rain ?? this.rain,
      rainAlpha: rainAlpha ?? this.rainAlpha,
      pool: pool ?? this.pool,
      dropFill: dropFill ?? this.dropFill,
      poolHighlight: poolHighlight ?? this.poolHighlight,
      snow: snow ?? this.snow,
      snowShadow: snowShadow ?? this.snowShadow,
      mote: mote ?? this.mote,
      glow: glow ?? this.glow,
      glowAlpha: glowAlpha ?? this.glowAlpha,
      leafColors: leafColors ?? this.leafColors,
    );
  }

  @override
  WeatherPalette lerp(ThemeExtension<WeatherPalette>? other, double t) {
    if (other is! WeatherPalette) {
      return this;
    }
    return WeatherPalette(
      skyGreat: Color.lerp(skyGreat, other.skyGreat, t)!,
      skyGood: Color.lerp(skyGood, other.skyGood, t)!,
      skyMeh: Color.lerp(skyMeh, other.skyMeh, t)!,
      skyTired: Color.lerp(skyTired, other.skyTired, t)!,
      skySore: Color.lerp(skySore, other.skySore, t)!,
      skyFloorMeh: skyFloorMeh + (other.skyFloorMeh - skyFloorMeh) * t,
      skyFloorSore: skyFloorSore + (other.skyFloorSore - skyFloorSore) * t,
      fog: Color.lerp(fog, other.fog, t)!,
      fogAlpha: fogAlpha + (other.fogAlpha - fogAlpha) * t,
      fogEdgeAlpha: fogEdgeAlpha + (other.fogEdgeAlpha - fogEdgeAlpha) * t,
      rain: Color.lerp(rain, other.rain, t)!,
      rainAlpha: rainAlpha + (other.rainAlpha - rainAlpha) * t,
      pool: Color.lerp(pool, other.pool, t)!,
      dropFill: Color.lerp(dropFill, other.dropFill, t)!,
      poolHighlight: Color.lerp(poolHighlight, other.poolHighlight, t)!,
      snow: Color.lerp(snow, other.snow, t)!,
      snowShadow: Color.lerp(snowShadow, other.snowShadow, t)!,
      mote: Color.lerp(mote, other.mote, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      glowAlpha: glowAlpha + (other.glowAlpha - glowAlpha) * t,
      leafColors: List<Color>.generate(
        leafColors.length,
        (i) => Color.lerp(
          leafColors[i],
          other.leafColors[i.clamp(0, other.leafColors.length - 1)],
          t,
        )!,
      ),
    );
  }
}

extension WeatherPaletteContext on BuildContext {
  WeatherPalette get weatherPalette =>
      Theme.of(this).extension<WeatherPalette>() ??
      (Theme.of(this).brightness == Brightness.light ? WeatherPalette.light : WeatherPalette.dark);
}
