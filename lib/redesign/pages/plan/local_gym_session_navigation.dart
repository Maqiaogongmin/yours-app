part of 'local_gym_session_controller.dart';

mixin _LocalGymSessionNavigation on ChangeNotifier, _LocalGymSessionState {
  Future<void> replaceCurrentAction(LocalTrainingActionModel action) async {
    if (_actions.isEmpty || _finished || action.name.trim().isEmpty) {
      return;
    }
    final actionIndex = _exerciseIndex;
    final replacement = action.copyWith(name: action.name);
    final nextActions = [..._actions]..[actionIndex] = replacement;
    final sessionId = _sessionId;
    if (sessionId != null) {
      await _repository.replaceWorkoutSessionActionState(
        sessionId: sessionId,
        actionIndex: actionIndex,
        actions: nextActions,
      );
    }
    _actions = nextActions;
    _invalidateFlat();
    _setIndex = _setIndex.clamp(1, currentTargetSets);
    _expectedFlat = nextPendingAfter(flatIndex - 1);
    final prefix = '$actionIndex:';
    _inputDrafts.removeWhere((key, _) => key.startsWith(prefix));
    _setNoteDrafts.removeWhere((key, _) => key.startsWith(prefix));
    _setNoteEdited.removeWhere((key, _) => key.startsWith(prefix));
    notifyListeners();
  }

  void adjustRest(int deltaSeconds) {
    if (!isResting || _restStartedAt == null) {
      return;
    }
    final minSeconds = restElapsed.inSeconds + 5;
    final candidate = (_restPlannedSeconds + deltaSeconds).clamp(5, 3600);
    _restPlannedSeconds = math.min(3600, math.max(minSeconds, candidate));
    _restEndsAt = _restStartedAt!.add(Duration(seconds: _restPlannedSeconds));
    notifyListeners();
  }

  @override
  Future<void> skipRest() async {
    if (!isResting) {
      return;
    }
    await _commitRestIfAny(skipped: true);
    notifyListeners();
  }

  @override
  Future<void> _commitRestIfAny({required bool skipped}) async {
    if (!isResting) {
      return;
    }
    final fromLogId = _restFromLogId;
    final originalSaved = _restOriginalSavedSeconds;
    final actualRest = skipped
        ? restElapsed.inSeconds.clamp(0, 3600)
        : _restPlannedSeconds.clamp(0, 3600);
    _clearRest();
    if (fromLogId != null && actualRest != originalSaved) {
      final idx = _history.lastIndexWhere((item) => item.logId == fromLogId);
      if (idx != -1) {
        _history[idx] = _history[idx].copyWithRestSeconds(actualRest);
      }
      await _repository.updateWorkoutLogRestSeconds(
        logId: fromLogId,
        restSeconds: actualRest,
      );
    }
  }

  bool previewNextSet() {
    if (_actions.isEmpty || !canPreviewNextSet) {
      return false;
    }
    return jumpToFlat(flatIndex + 1);
  }

  bool previewPreviousSet() {
    if (_actions.isEmpty || !canPreviewPreviousSet) {
      return false;
    }
    return jumpToFlat(flatIndex - 1);
  }

  Future<CompletedSetUndo?> undoCurrentSet() async {
    if (!_active || _saving) {
      return null;
    }
    final snapshotIndex = _currentSetSnapshotIndex;
    if (snapshotIndex == -1) {
      return null;
    }
    return _undoSnapshotAt(snapshotIndex);
  }

  Future<CompletedSetUndo?> undoLastCompletedSet() async {
    if (!_active || _history.isEmpty || _saving) {
      return null;
    }
    return _undoSnapshotAt(_history.length - 1);
  }

  Future<CompletedSetUndo?> _undoSnapshotAt(int snapshotIndex) async {
    final snapshot = _history[snapshotIndex];
    _saving = true;
    notifyListeners();
    try {
      await _repository.deleteWorkoutLog(snapshot.logId);
      _history.removeAt(snapshotIndex);
      _clearRest();
      _finished = false;
      _exerciseIndex = snapshot.exerciseIndex;
      _setIndex = snapshot.setIndex;
      _expectedFlat = flatIndex;
      _actionStartedAtByIndex[snapshot.exerciseIndex] = DateTime.now();
      _actionStartedAt = _actionStartedAtByIndex[snapshot.exerciseIndex]!;
      if (!_stopwatch.isRunning) {
        _stopwatch.start();
      }
      _ensureTicker();
      return snapshot.toUndo();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> finishSessionLocal({
    String note = '',
    WorkoutMood? mood,
  }) async {
    if (_saving) {
      return;
    }
    final sessionId = _sessionId;
    final finalNote = note.trim();
    _saving = true;
    notifyListeners();
    try {
      if (sessionId != null) {
        await flushInputDrafts();
        await _repository.deleteWorkoutInputDraftsForSession(sessionId);
        await _repository.finishSession(sessionId, note: finalNote, mood: mood);
      }
      _finishWorkoutState();
      _inputDrafts.clear();
      _active = false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<LocalGymFinishResult> createFinishBackup() async {
    LocalGymFinishResult result;
    try {
      final backup = await _backupService.createAutomaticBackupIfNeeded(
        reason: 'training_finish',
        force: true,
      );
      result = LocalGymFinishResult(
        backupCreated: true,
        backupFileName: backup == null ? null : _basename(backup.file.path),
      );
    } on Object catch (error) {
      result = LocalGymFinishResult(backupCreated: false, backupError: error);
    }
    unawaited(_syncFinishChangesToServer());
    return result;
  }

  Future<void> _syncFinishChangesToServer() async {
    try {
      final settings = await _backupService.loadServerBackupSettings();
      if (!settings.isConfigured) {
        return;
      }
      final result = await _backupService.syncNowWithServer();
      final sync = result.sync;
      if (result.state == ServerSmartSyncState.synced &&
          sync != null &&
          sync.appliedEventCount > 0) {
        RedesignDataRefresh.instance.notifyRestored();
      }
    } on Object {
      // 练后自动同步不阻断本地保存；手动同步仍可暴露具体错误。
    }
  }

  Future<LocalGymFinishResult> finishSession({
    String note = '',
    WorkoutMood? mood,
  }) async {
    await finishSessionLocal(note: note, mood: mood);
    return createFinishBackup();
  }

  String _basename(String path) {
    final normalized = path.replaceAll(r'\', '/');
    final index = normalized.lastIndexOf('/');
    return index == -1 ? normalized : normalized.substring(index + 1);
  }

  @override
  void _startRest(
    int seconds, {
    int? targetFlat,
    int? fromLogId,
    int? savedRestSeconds,
  }) {
    _restTicker?.cancel();
    final deck = this as _LocalGymSessionDeck;
    final resolvedTarget = targetFlat ?? deck.nextPendingAfter(flatIndex) ?? flatIndex;
    final sets = deck.flatSets;
    _restStartedAt = DateTime.now();
    _restPlannedSeconds = seconds;
    _restEndsAt = _restStartedAt!.add(Duration(seconds: seconds));
    _restTargetFlat = sets.isEmpty ? null : resolvedTarget.clamp(0, sets.length - 1);
    _restFromLogId = fromLogId;
    _restOriginalSavedSeconds = savedRestSeconds;
    var reachedEnd = false;
    _restTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isResting) {
        _restTicker?.cancel();
        return;
      }
      clockTick.value++;
      if (!reachedEnd && isRestComplete) {
        reachedEnd = true;
        notifyListeners();
      }
      if (restElapsed.inSeconds >= 3600) {
        unawaited(skipRest());
      }
    });
    notifyListeners();
  }

  @override
  void _clearRest() {
    _restTicker?.cancel();
    _restEndsAt = null;
    _restStartedAt = null;
    _restPlannedSeconds = 0;
    _restTargetFlat = null;
    _restFromLogId = null;
    _restOriginalSavedSeconds = null;
  }

  DateTime _actionStartedAtFor(int actionIndex) {
    return _actionStartedAtByIndex[actionIndex] ?? _actionStartedAt;
  }

  @override
  void _markActionStartedIfNeeded(int actionIndex) {
    _actionStartedAtByIndex.putIfAbsent(actionIndex, DateTime.now);
    _actionStartedAt = _actionStartedAtByIndex[actionIndex] ?? DateTime.now();
  }

  @override
  void _finishWorkoutState() {
    _clearRest();
    _ticker?.cancel();
    _ticker = null;
    _finished = true;
    _stopwatch.stop();
    notifyListeners();
  }

  @override
  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (_active && !_finished && !isResting) {
        clockTick.value++;
      }
    });
  }
}
