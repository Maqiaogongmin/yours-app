import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/exercise_identity.dart';
import 'package:yours/redesign/data/exercise_standardization.dart';
import 'package:yours/redesign/data/local_sync_queue_repository.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/sync_identity.dart';
import 'package:yours/redesign/data/workout_mood.dart';

part 'local_training_repository/training_seed_service.dart';
part 'local_training_repository/training_plan_store.dart';
part 'local_training_repository/workout_record_store.dart';
part 'local_training_repository/workout_session_write_store.dart';
part 'local_training_repository/workout_record_query_store.dart';
part 'local_training_repository/workout_record_edit_store.dart';
part 'local_training_repository/workout_record_helpers.dart';
part 'local_training_repository/training_stats_reader.dart';

class LocalTrainingRepository {
  final LocalTrainingDatabase _initialDatabase;

  LocalTrainingRepository(this._initialDatabase);

  LocalTrainingDatabase get database => locator.isRegistered<LocalTrainingDatabase>()
      ? locator<LocalTrainingDatabase>()
      : _initialDatabase;

  LocalSyncQueueRepository get _syncQueue => LocalSyncQueueRepository(database);

  _LocalTrainingPlanStore get _plans => _LocalTrainingPlanStore(database, _syncQueue);
  _LocalTrainingSeedService get _seed => _LocalTrainingSeedService(database);
  _LocalWorkoutRecordStore get _workouts => _LocalWorkoutRecordStore(database, _syncQueue);
  _LocalTrainingStatsReader get _stats => _LocalTrainingStatsReader(database);

  Stream<List<LocalTrainingPlanModel>> watchPlans({bool? archived}) {
    return _plans.watchPlans(archived: archived);
  }

  Future<List<LocalTrainingPlanModel>> getPlans() async {
    return _plans.getPlans();
  }

  Future<void> ensureSeedData() async {
    await _seed.ensureSeedData();
  }

  Future<int> standardizeExerciseNames() async {
    return _seed.standardizeExerciseNames();
  }

  Future<int> savePlan(LocalTrainingPlanModel plan) async {
    return _plans.savePlan(plan);
  }

  Future<void> deletePlan(int routineId) async {
    await _plans.deletePlan(routineId);
  }

  Future<void> setPlanArchived(int routineId, bool archived) async {
    await _plans.setPlanArchived(routineId, archived);
  }

  Future<Set<int>> toggleCompletedWeek(int routineId, int week) async {
    return _plans.toggleCompletedWeek(routineId, week);
  }

  Future<int> startSession(LocalTrainingPlanModel plan, LocalTrainingDayModel? day) async {
    return _workouts.startSession(plan, day);
  }

  Future<void> finishSession(
    int sessionId, {
    String note = '',
    WorkoutMood? mood,
  }) async {
    await _workouts.finishSession(sessionId, note: note, mood: mood);
  }

  Future<LocalWorkoutSessionResumeModel?> findOpenSessionForDay({
    required int routineId,
    int? dayId,
  }) async {
    return _workouts.findOpenSessionForDay(routineId: routineId, dayId: dayId);
  }

  Future<int> addLog({
    required int sessionId,
    required int routineId,
    int? dayId,
    required String exerciseName,
    int actionIndex = -1,
    required int setIndex,
    required double weight,
    required int reps,
    double? rir,
    required int durationSeconds,
    double? actualWeight,
    int? actualReps,
    int? actualDurationSeconds,
    int? restSeconds,
    bool hasActualValues = false,
    String note = '',
    bool? noteEdited,
    String recordMode = localRecordModeStandard,
  }) async {
    return _workouts.addLog(
      sessionId: sessionId,
      routineId: routineId,
      dayId: dayId,
      exerciseName: exerciseName,
      actionIndex: actionIndex,
      setIndex: setIndex,
      weight: weight,
      reps: reps,
      rir: rir,
      durationSeconds: durationSeconds,
      actualWeight: actualWeight,
      actualReps: actualReps,
      actualDurationSeconds: actualDurationSeconds,
      restSeconds: restSeconds,
      hasActualValues: hasActualValues,
      note: note,
      noteEdited: noteEdited,
      recordMode: recordMode,
    );
  }

  Future<int> replaceSetLog({
    int? existingLogId,
    required int sessionId,
    required int routineId,
    int? dayId,
    required String exerciseName,
    int actionIndex = -1,
    required int setIndex,
    required double weight,
    required int reps,
    double? rir,
    required int durationSeconds,
    double? actualWeight,
    int? actualReps,
    int? actualDurationSeconds,
    int? restSeconds,
    bool hasActualValues = false,
    String note = '',
    bool? noteEdited,
    String recordMode = localRecordModeStandard,
  }) async {
    return _workouts.replaceSetLog(
      existingLogId: existingLogId,
      sessionId: sessionId,
      routineId: routineId,
      dayId: dayId,
      exerciseName: exerciseName,
      actionIndex: actionIndex,
      setIndex: setIndex,
      weight: weight,
      reps: reps,
      rir: rir,
      durationSeconds: durationSeconds,
      actualWeight: actualWeight,
      actualReps: actualReps,
      actualDurationSeconds: actualDurationSeconds,
      restSeconds: restSeconds,
      hasActualValues: hasActualValues,
      note: note,
      noteEdited: noteEdited,
      recordMode: recordMode,
    );
  }

  Future<void> deleteWorkoutLog(int logId) async {
    await _workouts.deleteWorkoutLog(logId);
  }

  Future<void> deleteWorkoutSession(int sessionId) async {
    await _workouts.deleteWorkoutSession(sessionId);
  }

  Future<void> deleteSetLogs({
    required int sessionId,
    required String exerciseName,
    int? actionIndex,
    required int setIndex,
  }) async {
    await _workouts.deleteSetLogs(
      sessionId: sessionId,
      exerciseName: exerciseName,
      actionIndex: actionIndex,
      setIndex: setIndex,
    );
  }

  Future<void> replaceWorkoutSessionActionState({
    required int sessionId,
    required int actionIndex,
    required List<LocalTrainingActionModel> actions,
  }) => _workouts.replaceWorkoutSessionActionState(
    sessionId: sessionId,
    actionIndex: actionIndex,
    actions: actions,
  );

  Future<List<LocalWorkoutLogEditModel>> getLogsForDate(DateTime date) async {
    return _workouts.getLogsForDate(date);
  }

  Future<List<LocalWorkoutSessionEditModel>> getWorkoutSessionsForDate(DateTime date) async {
    return _workouts.getWorkoutSessionsForDate(date);
  }

  Future<void> updateWorkoutLog({
    required int logId,
    required int setIndex,
    required double weight,
    required int reps,
    required String note,
    required int durationSeconds,
    double? actualWeight,
    int? actualReps,
    int? actualDurationSeconds,
    int? restSeconds,
    bool hasActualValues = false,
  }) async {
    await _workouts.updateWorkoutLog(
      logId: logId,
      setIndex: setIndex,
      weight: weight,
      reps: reps,
      note: note,
      durationSeconds: durationSeconds,
      actualWeight: actualWeight,
      actualReps: actualReps,
      actualDurationSeconds: actualDurationSeconds,
      restSeconds: restSeconds,
      hasActualValues: hasActualValues,
    );
  }

  Future<void> updateWorkoutLogNote({
    required int logId,
    required String note,
    bool noteEdited = true,
  }) => _workouts.updateWorkoutLogNote(
    logId: logId,
    note: note,
    noteEdited: noteEdited,
  );

  Future<void> updateWorkoutLogRestSeconds({
    required int logId,
    required int? restSeconds,
  }) => _workouts.updateWorkoutLogRestSeconds(
    logId: logId,
    restSeconds: restSeconds,
  );

  Future<void> saveWorkoutInputDraft({
    required int sessionId,
    required LocalWorkoutInputDraft draft,
  }) => _workouts.saveWorkoutInputDraft(sessionId: sessionId, draft: draft);

  Future<void> deleteWorkoutInputDraft({
    required int sessionId,
    required int actionIndex,
    required int setIndex,
  }) => _workouts.deleteWorkoutInputDraft(
    sessionId: sessionId,
    actionIndex: actionIndex,
    setIndex: setIndex,
  );

  Future<void> deleteWorkoutInputDraftsForSession(int sessionId) =>
      _workouts.deleteWorkoutInputDraftsForSession(sessionId);

  Future<void> updateWorkoutSession({
    required int sessionId,
    required DateTime startedAt,
    required DateTime? endedAt,
    required String note,
    WorkoutMood? mood,
  }) async {
    await _workouts.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: startedAt,
      endedAt: endedAt,
      note: note,
      mood: mood,
    );
  }

  Future<int> completeEmptyWorkoutSession({
    required int sessionId,
    required DateTime startedAt,
    required DateTime endedAt,
    required String sessionNote,
    WorkoutMood? mood,
    required String exerciseName,
    required String recordMode,
    required int setIndex,
    required double weight,
    required int reps,
    required String actionNote,
  }) async {
    return _workouts.completeEmptyWorkoutSession(
      sessionId: sessionId,
      startedAt: startedAt,
      endedAt: endedAt,
      sessionNote: sessionNote,
      mood: mood,
      exerciseName: exerciseName,
      recordMode: recordMode,
      setIndex: setIndex,
      weight: weight,
      reps: reps,
      actionNote: actionNote,
    );
  }

  Future<LocalTrainingStats> getStats({required DateTime from, required DateTime to}) async {
    return _stats.getStats(from: from, to: to);
  }

  Future<Map<DateTime, LocalTrainingDailyRecord>> getDailyRecordsForMonth(DateTime month) async {
    return _stats.getDailyRecords(
      DateTime(month.year, month.month),
      DateTime(month.year, month.month + 1),
    );
  }

  Future<LocalTrainingDailyRecord?> getDailyRecord(DateTime date) async {
    final day = DateTime(date.year, date.month, date.day);
    final next = DateTime(date.year, date.month, date.day + 1);
    return (await _stats.getDailyRecords(day, next))[day];
  }

  Future<ProfileSummary> getProfileSummary(
    DateTime now, {
    required int firstWeekday,
  }) async {
    return _stats.getProfileSummary(now, firstWeekday: firstWeekday);
  }

  Future<WorkoutMood?> latestMood(DateTime now) async {
    return _stats.latestMood(now);
  }
}

bool _isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
