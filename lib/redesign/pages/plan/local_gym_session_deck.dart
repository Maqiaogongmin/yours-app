part of 'local_gym_session_controller.dart';

@immutable
class GymSetRef {
  const GymSetRef(this.exerciseIndex, this.setIndex);

  final int exerciseIndex;
  final int setIndex;

  @override
  bool operator ==(Object other) {
    return other is GymSetRef &&
        other.exerciseIndex == exerciseIndex &&
        other.setIndex == setIndex;
  }

  @override
  int get hashCode => Object.hash(exerciseIndex, setIndex);
}

enum GymSetStatus { done, expected, pending }

@immutable
class GymSetCardData {
  const GymSetCardData({
    required this.flatIndex,
    required this.exerciseIndex,
    required this.setIndex,
    required this.targetSets,
    required this.action,
    required this.status,
    required this.isDone,
    required this.isFreeRecord,
    required this.weightText,
    required this.repsText,
    required this.durationText,
    required this.restText,
    required this.noteText,
    required this.noteEdited,
    this.completedRestSeconds,
  });

  final int flatIndex;
  final int exerciseIndex;
  final int setIndex;
  final int targetSets;
  final LocalTrainingActionModel action;
  final GymSetStatus status;
  final bool isDone;
  final bool isFreeRecord;
  final String weightText;
  final String repsText;
  final String durationText;
  final String restText;
  final String noteText;
  final bool noteEdited;
  final int? completedRestSeconds;
}

mixin _LocalGymSessionDeck on ChangeNotifier, _LocalGymSessionState {
  /// Expands all planned sets across all actions in display order.
  List<GymSetRef> get flatSets {
    final cached = _flatCache;
    if (cached != null) {
      return cached;
    }
    final built = <GymSetRef>[
      for (var e = 0; e < _actions.length; e++)
        for (
          var s = 1;
          s <= normalizeTargetSetsForRecordMode(_actions[e].recordMode, _actions[e].targetSets);
          s++
        )
          GymSetRef(e, s),
    ];
    _flatCache = List<GymSetRef>.unmodifiable(built);
    return _flatCache!;
  }

  List<int> get setsPerExercise => [
    for (final action in _actions)
      normalizeTargetSetsForRecordMode(action.recordMode, action.targetSets),
  ];

  @override
  void _invalidateFlat() {
    _flatCache = null;
  }

  @override
  int get flatIndex {
    final sets = flatSets;
    if (sets.isEmpty) {
      return 0;
    }
    final idx = sets.indexWhere(
      (r) => r.exerciseIndex == _exerciseIndex && r.setIndex == _setIndex,
    );
    return idx == -1 ? 0 : idx;
  }

  bool isFlatDone(int i) {
    final sets = flatSets;
    if (i < 0 || i >= sets.length) {
      return false;
    }
    final ref = sets[i];
    return _history.any(
      (h) => h.exerciseIndex == ref.exerciseIndex && h.setIndex == ref.setIndex,
    );
  }

  /// Searches forward from [from] for the next uncompleted set, wrapping around
  /// to earlier skipped sets before returning null when everything is done.
  @override
  int? nextPendingAfter(int from) {
    final n = flatSets.length;
    if (n == 0) {
      return null;
    }
    for (var k = 1; k <= n; k++) {
      final i = (from + k) % n;
      if (!isFlatDone(i)) {
        return i;
      }
    }
    return null;
  }

  int? get expectedFlat {
    if (flatSets.isEmpty) {
      return null;
    }
    if (_restTargetFlat != null && _restTargetFlat! >= 0 && _restTargetFlat! < flatSets.length) {
      return _restTargetFlat;
    }
    final currentExpected = _expectedFlat;
    if (currentExpected != null &&
        currentExpected >= 0 &&
        currentExpected < flatSets.length &&
        !isFlatDone(currentExpected)) {
      return currentExpected;
    }
    return nextPendingAfter(-1);
  }

  GymSetStatus statusOf(int i) {
    if (isFlatDone(i)) {
      return GymSetStatus.done;
    }
    return i == expectedFlat ? GymSetStatus.expected : GymSetStatus.pending;
  }

  /// Moves the active cursor to any set without clearing an active rest timer.
  @override
  bool jumpToFlat(int i) {
    final sets = flatSets;
    if (_actions.isEmpty || i < 0 || i >= sets.length) {
      return false;
    }
    if (i == flatIndex && !_finished) {
      return false;
    }
    final ref = sets[i];
    final exerciseChanged = ref.exerciseIndex != _exerciseIndex;
    _finished = false;
    _exerciseIndex = ref.exerciseIndex;
    _setIndex = ref.setIndex;
    if (exerciseChanged) {
      _markActionStartedIfNeeded(_exerciseIndex);
    }
    notifyListeners();
    return true;
  }

  GymSetCardData cardDataFor(int i) {
    final sets = flatSets;
    final ref = sets[i];
    final action = _actions[ref.exerciseIndex];
    final targetSets = normalizeTargetSetsForRecordMode(action.recordMode, action.targetSets);
    final isFree = action.recordMode == localRecordModeFree;
    final key = '${ref.exerciseIndex}:${ref.setIndex}';
    final draft = _inputDrafts[key];
    _CompletedSetSnapshot? saved;
    for (var idx = _history.length - 1; idx >= 0; idx--) {
      final item = _history[idx];
      if (item.exerciseIndex == ref.exerciseIndex && item.setIndex == ref.setIndex) {
        saved = item;
        break;
      }
    }
    final noteEdited = _setNoteEdited[key] ?? false;
    final noteText = noteEdited ? (_setNoteDrafts[key] ?? '') : action.note;

    String weightText;
    String repsText;
    String durationText;
    String restText;
    if (draft != null) {
      weightText = draft.weightText;
      repsText = draft.repsText;
      durationText = draft.durationText;
      restText = draft.restText;
    } else if (saved != null) {
      weightText = _formatWeightValue(saved.weight);
      repsText = saved.reps?.toString() ?? '';
      durationText = saved.durationSeconds?.toString() ?? '';
      restText = saved.restSeconds?.toString() ?? '';
    } else {
      weightText = _formatWeightValue(action.targetWeight);
      repsText = action.targetReps.toString();
      durationText = action.targetDurationSeconds?.toString() ?? '';
      restText = action.targetRestSeconds?.toString() ?? '';
    }

    return GymSetCardData(
      flatIndex: i,
      exerciseIndex: ref.exerciseIndex,
      setIndex: ref.setIndex,
      targetSets: targetSets,
      action: action,
      status: statusOf(i),
      isDone: saved != null,
      isFreeRecord: isFree,
      weightText: weightText,
      repsText: repsText,
      durationText: durationText,
      restText: restText,
      noteText: noteText,
      noteEdited: noteEdited,
      completedRestSeconds: saved?.restSeconds,
    );
  }

  String _formatWeightValue(double? value) {
    if (value == null) {
      return '';
    }
    return value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1);
  }
}
