part of 'local_gym_session_controller.dart';

mixin _LocalGymSessionPersistence on ChangeNotifier, _LocalGymSessionState {
  Future<void> saveSet({
    required double? weight,
    required int? reps,
    required int? restSeconds,
  }) async {
    final sessionId = _sessionId;
    final routineId = _plan?.id;
    if (sessionId == null || routineId == null || _actions.isEmpty || _saving || _finished) {
      return;
    }

    _saving = true;
    notifyListeners();

    final existingSnapshotIndex = _currentSetSnapshotIndex;
    final isUpdate = existingSnapshotIndex != -1;
    final existingLogId = isUpdate ? _history[existingSnapshotIndex].logId : null;
    try {
      final logId = await _repository.replaceSetLog(
        existingLogId: existingLogId,
        sessionId: sessionId,
        routineId: routineId,
        dayId: _day?.id,
        exerciseName: currentExercise,
        actionIndex: _exerciseIndex,
        setIndex: _setIndex,
        weight: weight ?? 0,
        reps: reps ?? 0,
        rir: null,
        durationSeconds: 0,
        actualWeight: weight,
        actualReps: reps,
        actualDurationSeconds: null,
        restSeconds: restSeconds,
        hasActualValues: true,
        note: currentSpontaneousNote,
        noteEdited: currentSetNoteEdited,
        recordMode: localRecordModeStandard,
      );

      _history.removeWhere(
        (s) => s.exerciseIndex == _exerciseIndex && s.setIndex == _setIndex,
      );
      _history.add(
        _CompletedSetSnapshot(
          exerciseIndex: _exerciseIndex,
          setIndex: _setIndex,
          logId: logId,
          weight: weight,
          reps: reps,
          restSeconds: restSeconds,
          recordMode: localRecordModeStandard,
          durationSeconds: null,
        ),
      );
      await _finalizeSavedSet(
        isUpdate: isUpdate,
        logId: logId,
        restSeconds: restSeconds,
      );
    } finally {
      if (_saving) {
        _saving = false;
        notifyListeners();
      }
    }
  }

  Future<void> completeFreeRecord({
    required double? weight,
    required int? durationSeconds,
    required int? restSeconds,
  }) async {
    final sessionId = _sessionId;
    final routineId = _plan?.id;
    if (sessionId == null || routineId == null || _actions.isEmpty || _saving || _finished) {
      return;
    }
    if (!isCurrentFreeRecord) {
      return;
    }

    _saving = true;
    notifyListeners();

    final safeDurationSeconds = durationSeconds?.clamp(0, 24 * 60 * 60);
    final safeRestSeconds = restSeconds?.clamp(0, 3600);

    final existingSnapshotIndex = _currentSetSnapshotIndex;
    final isUpdate = existingSnapshotIndex != -1;
    final existingLogId = isUpdate ? _history[existingSnapshotIndex].logId : null;
    try {
      final logId = await _repository.replaceSetLog(
        existingLogId: existingLogId,
        sessionId: sessionId,
        routineId: routineId,
        dayId: _day?.id,
        exerciseName: currentExercise,
        actionIndex: _exerciseIndex,
        setIndex: _setIndex,
        weight: weight ?? 0,
        reps: 0,
        rir: null,
        durationSeconds: safeDurationSeconds ?? 0,
        actualWeight: weight,
        actualReps: null,
        actualDurationSeconds: safeDurationSeconds,
        restSeconds: safeRestSeconds,
        hasActualValues: true,
        note: currentSpontaneousNote,
        noteEdited: currentSetNoteEdited,
        recordMode: localRecordModeFree,
      );

      _history.removeWhere(
        (s) => s.exerciseIndex == _exerciseIndex && s.setIndex == _setIndex,
      );
      _history.add(
        _CompletedSetSnapshot(
          exerciseIndex: _exerciseIndex,
          setIndex: _setIndex,
          logId: logId,
          weight: weight,
          reps: 0,
          restSeconds: safeRestSeconds,
          recordMode: localRecordModeFree,
          durationSeconds: safeDurationSeconds,
        ),
      );
      await _finalizeSavedSet(
        isUpdate: isUpdate,
        logId: logId,
        restSeconds: safeRestSeconds,
      );
    } finally {
      if (_saving) {
        _saving = false;
        notifyListeners();
      }
    }
  }

  Future<void> _finalizeSavedSet({
    required bool isUpdate,
    required int logId,
    required int? restSeconds,
  }) async {
    await _clearCurrentInputDraft();
    if (isUpdate) {
      _saving = false;
      notifyListeners();
      return;
    }

    final savedFlat = flatIndex;
    await _commitRestIfAny(skipped: false);
    final next = nextPendingAfter(savedFlat);
    if (next == null) {
      _saving = false;
      _finishWorkoutState();
      return;
    }

    _expectedFlat = next;
    _lastCompletedEventId += 1;
    _lastCompletedFlat = savedFlat;
    _lastCompletedAdvanceToFlat = next;

    final sets = (this as _LocalGymSessionDeck).flatSets;
    final nextRef = sets[next];
    final exerciseChanged = nextRef.exerciseIndex != _exerciseIndex;
    _exerciseIndex = nextRef.exerciseIndex;
    _setIndex = nextRef.setIndex;
    if (exerciseChanged) {
      _markActionStartedIfNeeded(_exerciseIndex);
    }

    _saving = false;
    final safeRest = restSeconds?.clamp(0, 3600);
    if (safeRest == null || safeRest == 0) {
      notifyListeners();
    } else {
      _startRest(
        safeRest,
        targetFlat: next,
        fromLogId: logId,
        savedRestSeconds: restSeconds,
      );
    }
  }
}
