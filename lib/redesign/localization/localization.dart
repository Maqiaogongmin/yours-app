library;

import 'package:flutter/widgets.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/workout_mood.dart';

extension YoursLocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension WorkoutMoodLocalization on WorkoutMood {
  String label(AppLocalizations l10n) {
    return switch (this) {
      WorkoutMood.great => l10n.moodGreat,
      WorkoutMood.good => l10n.moodGood,
      WorkoutMood.meh => l10n.moodMeh,
      WorkoutMood.tired => l10n.moodTired,
      WorkoutMood.sore => l10n.moodSore,
    };
  }
}
