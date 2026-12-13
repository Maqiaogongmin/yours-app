part of 'local_gym_session_controller.dart';

mixin _LocalGymSessionState {
  LocalTrainingRepository get _repository;
  BackupService get _backupService;
  Stopwatch get _stopwatch;
  Duration get _elapsedOffset;
  set _elapsedOffset(Duration value);
  Timer? get _ticker;
  set _ticker(Timer? value);
  Timer? get _restTicker;
  set _restTicker(Timer? value);
  ValueNotifier<int> get clockTick;
  LocalTrainingPlanModel? get _plan;
  set _plan(LocalTrainingPlanModel? value);
  LocalTrainingDayModel? get _day;
  set _day(LocalTrainingDayModel? value);
  List<LocalTrainingActionModel> get _actions;
  set _actions(List<LocalTrainingActionModel> value);
  List<_CompletedSetSnapshot> get _history;
  Map<String, String> get _setNoteDrafts;
  Map<String, bool> get _setNoteEdited;
  Map<String, LocalWorkoutInputDraft> get _inputDrafts;
  Future<void> get _draftWriteQueue;
  set _draftWriteQueue(Future<void> value);
  int? get _sessionId;
  set _sessionId(int? value);
  DateTime get _actionStartedAt;
  set _actionStartedAt(DateTime value);
  Map<int, DateTime> get _actionStartedAtByIndex;
  int get _exerciseIndex;
  set _exerciseIndex(int value);
  int get _setIndex;
  set _setIndex(int value);
  set _restEndsAt(DateTime? value);
  DateTime? get _restStartedAt;
  set _restStartedAt(DateTime? value);
  int get _restPlannedSeconds;
  set _restPlannedSeconds(int value);
  int? get _restTargetFlat;
  set _restTargetFlat(int? value);
  int? get _restFromLogId;
  set _restFromLogId(int? value);
  int? get _restOriginalSavedSeconds;
  set _restOriginalSavedSeconds(int? value);
  int? get _restNextExerciseIndex;
  set _restNextExerciseIndex(int? value);
  int? get _restNextSetIndex;
  set _restNextSetIndex(int? value);
  List<GymSetRef>? get _flatCache;
  set _flatCache(List<GymSetRef>? value);
  int? get _expectedFlat;
  set _expectedFlat(int? value);
  int get _lastCompletedEventId;
  set _lastCompletedEventId(int value);
  set _lastCompletedFlat(int? value);
  set _lastCompletedAdvanceToFlat(int? value);
  bool get _saving;
  set _saving(bool value);
  bool get _finished;
  set _finished(bool value);
  bool get _active;
  set _active(bool value);

  String get _currentSetKey;
  int get _currentSetSnapshotIndex;
  int get flatIndex;
  LocalTrainingActionModel get currentAction;
  String get currentExercise;
  String get currentSetNote;
  bool get currentSetNoteEdited;
  String get currentSpontaneousNote;
  int get currentTargetSets;
  bool get isCurrentFreeRecord;
  bool get isRestComplete;
  bool get isResting;
  Duration get restElapsed;
  bool get canPreviewNextSet;
  bool get canPreviewPreviousSet;

  void _invalidateFlat();
  int? nextPendingAfter(int from);
  bool jumpToFlat(int i);
  Future<void> flushInputDrafts();
  Future<void> _clearCurrentInputDraft();
  void advanceAfterRest();
  void _moveToNextSet();
  void _startRest(
    int seconds, {
    int? targetFlat,
    int? fromLogId,
    int? savedRestSeconds,
  });
  Future<void> _commitRestIfAny({required bool skipped});
  Future<void> skipRest();
  void _clearRest();
  void _markActionStartedIfNeeded(int actionIndex);
  void _finishWorkoutState();
  void _ensureTicker();
}
