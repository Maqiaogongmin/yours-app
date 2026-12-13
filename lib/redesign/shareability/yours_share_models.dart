import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/workout_mood.dart';

const double kPosterWidth = 340;
const double kPosterHeight = 544;
const double kPosterRadius = 18;
const double kPosterInset = 14;
const double kPosterExportWidth = 1080;
const double kPosterZoomScale = 1.06;

double computePosterBaseScale(Size areaSize) {
  final fitW = (areaSize.width - 50) / kPosterWidth;
  final fitH = (areaSize.height - 24) / kPosterHeight;
  return math.min(1.0, math.min(fitW, fitH)).clamp(0.45, 1.0);
}

enum PosterKind { date, mood, photo }

/// Removable poster elements, ordered identically to the restore tray.
enum PosterElement {
  brand,
  date,
  name,
  volume,
  sets,
  exercises,
  freeRecords,
  duration,
  note,
}

class PosterLayout {
  PosterLayout({
    Set<PosterElement>? hidden,
    this.anchor = const Offset(14, 14),
    this.cardSize = Size.zero,
  })  : hidden = hidden ?? <PosterElement>{},
        revision = ValueNotifier<int>(0);

  static const double minGap = 10;

  final Set<PosterElement> hidden;
  Offset anchor;
  Size cardSize;
  final ValueNotifier<int> revision;

  bool isVisible(PosterElement element) => !hidden.contains(element);

  bool isCardEmpty(YoursWorkoutShareData data) {
    final hasDate = isVisible(PosterElement.date);
    final hasName =
        isVisible(PosterElement.name) && data.displayTitle.isNotEmpty;
    final hasStats = data.statElements.any(isVisible);
    final hasNote =
        isVisible(PosterElement.note) && data.note.trim().isNotEmpty;
    return !hasDate && !hasName && !hasStats && !hasNote;
  }

  void hide(PosterElement element) {
    if (hidden.add(element)) {
      revision.value++;
    }
  }

  void restore(PosterElement element) {
    if (hidden.remove(element)) {
      revision.value++;
    }
  }

  /// Clamps [raw] (`dx` = left, `dy` = bottom inside `kPosterWidth` x `kPosterHeight`).
  static Offset clampAnchor(Offset raw, Size cardSize, {double gap = minGap}) {
    final maxX = math.max(gap, kPosterWidth - cardSize.width - gap);
    final maxBottom = math.max(gap, kPosterHeight - cardSize.height - gap);
    return Offset(
      raw.dx.clamp(gap, maxX),
      raw.dy.clamp(gap, maxBottom),
    );
  }

  Offset resolvedTopLeft(Size cardSize) {
    final clamped = clampAnchor(anchor, cardSize);
    return Offset(clamped.dx, kPosterHeight - clamped.dy - cardSize.height);
  }

  void updateAnchor(Offset next, Size size) {
    cardSize = size;
    anchor = clampAnchor(next, size);
    revision.value++;
  }

  void dispose() {
    revision.dispose();
  }
}

@immutable
class StackSlot {
  const StackSlot({
    required this.dx,
    required this.dy,
    required this.rotDeg,
    required this.opacity,
  });

  final double dx;
  final double dy;
  final double rotDeg;
  final double opacity;

  static const _k = <double>[-2.0, -1.0, 0.0, 1.0, 2.0];
  static const _dx = <double>[-112.0, -56.0, 0.0, 56.0, 112.0];
  static const _dy = <double>[16.0, 12.0, 0.0, 12.0, 16.0];
  static const _rotDeg = <double>[-10.0, -6.0, 0.0, 6.0, 10.0];
  static const _opacity = <double>[0.0, 1.0, 1.0, 1.0, 0.0];

  /// Piecewise linear Travel-Log fan slot for `k = index - pos`.
  static StackSlot at(double k) {
    final clamped = k.clamp(-2.0, 2.0);
    final i = clamped >= 1.0
        ? 3
        : (clamped >= 0.0 ? 2 : (clamped >= -1.0 ? 1 : 0));
    final t = clamped - _k[i];
    double lerp(List<double> v) => v[i] + (v[i + 1] - v[i]) * t;
    return StackSlot(
      dx: lerp(_dx),
      dy: lerp(_dy),
      rotDeg: lerp(_rotDeg),
      opacity: lerp(_opacity),
    );
  }
}

@immutable
class YoursWorkoutShareData {
  const YoursWorkoutShareData({
    required this.workoutName,
    this.workoutSubtitle = '',
    required this.recordLabel,
    required this.date,
    required this.duration,
    required this.exerciseCount,
    required this.setCount,
    this.freeRecordCount = 0,
    required this.totalVolume,
    required this.note,
    this.incomplete = false,
    this.mood,
  });

  final String workoutName;
  final String workoutSubtitle;
  final String recordLabel;
  final DateTime date;
  final Duration duration;
  final int exerciseCount;
  final int setCount;
  final int freeRecordCount;
  final num totalVolume;
  final String note;
  final bool incomplete;
  final WorkoutMood? mood;

  List<PosterKind> get posterKinds => <PosterKind>[
        PosterKind.date,
        if (mood != null) PosterKind.mood,
        PosterKind.photo,
      ];

  int get initialFrontIndex => mood != null ? 1 : 0;

  List<PosterElement> get statElements {
    final freeOnly = setCount == 0 && freeRecordCount > 0;
    return <PosterElement>[
      if (!freeOnly) ...<PosterElement>[
        PosterElement.volume,
        PosterElement.sets,
        if (exerciseCount > 0) PosterElement.exercises,
      ],
      if (freeRecordCount > 0) PosterElement.freeRecords,
      PosterElement.duration,
    ];
  }

  String get displayTitle {
    final primary = workoutName.trim();
    return primary.isNotEmpty ? primary : recordLabel.trim();
  }

  factory YoursWorkoutShareData.fromRecord({
    required LocalTrainingDailyRecord record,
    required List<LocalWorkoutSessionEditModel> sessions,
    required String fallbackName,
  }) {
    final exercises = <String>{};
    for (final session in sessions) {
      for (final log in session.logs) {
        if (normalizeLocalRecordMode(log.recordMode) == localRecordModeFree) {
          continue;
        }
        final name = log.exerciseName.trim();
        if (name.isNotEmpty) {
          exercises.add(name);
        }
      }
    }
    final recordName = record.name.trim();
    final labelCandidate = fallbackName.trim().isEmpty ? recordName : fallbackName.trim();
    final sessionNames = _sessionDayNames(sessions);
    final dayName = sessionNames.isNotEmpty
        ? sessionNames.join(' + ')
        : record.dayNames.map((e) => e.trim()).where((e) => e.isNotEmpty).join(' + ');
    final workoutSubtitle = _sessionContextLabel(sessions);
    return YoursWorkoutShareData(
      workoutName: dayName,
      workoutSubtitle: workoutSubtitle,
      recordLabel: labelCandidate.isEmpty ? recordName : labelCandidate,
      date: record.date,
      duration: record.duration,
      exerciseCount: exercises.length,
      setCount: record.setCount,
      freeRecordCount: record.freeRecordCount,
      totalVolume: record.totalVolume,
      note: record.userNote.trim(),
      incomplete: record.incomplete,
      mood: record.mood ?? _firstSessionMood(sessions),
    );
  }
}

WorkoutMood? _firstSessionMood(List<LocalWorkoutSessionEditModel> sessions) {
  for (final session in sessions) {
    if (session.mood != null) {
      return session.mood;
    }
  }
  return null;
}

List<String> _sessionDayNames(List<LocalWorkoutSessionEditModel> sessions) {
  final names = <String>[];
  for (final session in sessions) {
    final dayName = session.dayName.trim();
    if (dayName.isNotEmpty && !names.contains(dayName)) {
      names.add(dayName);
    }
  }
  return names;
}

String _sessionContextLabel(List<LocalWorkoutSessionEditModel> sessions) {
  final positionsByRoutine = <String, List<String>>{};
  final routineOrder = <String>[];
  for (final session in sessions) {
    final routineName = session.routineName.trim();
    final dayLabel = _dayPositionLabel(session);
    if (routineName.isEmpty && dayLabel.isEmpty) {
      continue;
    }
    final routineKey = routineName.isEmpty ? '' : routineName;
    if (!positionsByRoutine.containsKey(routineKey)) {
      positionsByRoutine[routineKey] = <String>[];
      routineOrder.add(routineKey);
    }
    if (dayLabel.isNotEmpty && !positionsByRoutine[routineKey]!.contains(dayLabel)) {
      positionsByRoutine[routineKey]!.add(dayLabel);
    }
  }
  final labels = <String>[];
  for (final routineName in routineOrder) {
    final positions = positionsByRoutine[routineName] ?? const <String>[];
    final positionLabel = positions.join(' + ');
    final label = <String>[
      if (routineName.isNotEmpty) routineName,
      if (positionLabel.isNotEmpty) positionLabel,
    ].join(' · ');
    if (label.isNotEmpty) {
      labels.add(label);
    }
  }
  return labels.join(' + ');
}

String _dayPositionLabel(LocalWorkoutSessionEditModel session) {
  final week = session.dayWeek;
  final day = session.dayIndex;
  if (week == null || day == null) {
    return '';
  }
  return 'W$week D$day';
}
