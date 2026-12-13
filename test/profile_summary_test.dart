import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/pages/profile/profile_volume_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('volumeRangeStart', () {
    test('handles Monday, Sunday, and Saturday week starts across boundaries', () {
      // 2026-01-01 is Thursday (weekday 4)
      final jan1 = DateTime(2026, 1, 1, 14, 30);
      expect(
        volumeRangeStart(VolumeRange.day, jan1, firstWeekday: DateTime.monday),
        DateTime(2026, 1, 1),
      );
      expect(
        volumeRangeStart(VolumeRange.month, jan1, firstWeekday: DateTime.monday),
        DateTime(2026, 1, 1),
      );
      expect(
        volumeRangeStart(VolumeRange.year, jan1, firstWeekday: DateTime.monday),
        DateTime(2026, 1, 1),
      );
      // Cross-year week starting Monday 2025-12-29
      expect(
        volumeRangeStart(VolumeRange.week, jan1, firstWeekday: DateTime.monday),
        DateTime(2025, 12, 29),
      );
      // Sunday firstWeekday -> week starting Sunday 2025-12-28
      expect(
        volumeRangeStart(VolumeRange.week, jan1, firstWeekday: DateTime.sunday),
        DateTime(2025, 12, 28),
      );
      // Saturday firstWeekday -> week starting Saturday 2025-12-27
      expect(
        volumeRangeStart(VolumeRange.week, jan1, firstWeekday: DateTime.saturday),
        DateTime(2025, 12, 27),
      );

      // Sunday 2026-12-13 (weekday 7)
      final sunday = DateTime(2026, 12, 13, 21, 0);
      expect(
        volumeRangeStart(VolumeRange.week, sunday, firstWeekday: DateTime.monday),
        DateTime(2026, 12, 7),
      );
      expect(
        volumeRangeStart(VolumeRange.week, sunday, firstWeekday: DateTime.sunday),
        DateTime(2026, 12, 13),
      );
      expect(
        volumeRangeStart(VolumeRange.week, sunday, firstWeekday: DateTime.saturday),
        DateTime(2026, 12, 12),
      );

      // Monday 2026-12-14 (weekday 1)
      final monday = DateTime(2026, 12, 14, 8, 0);
      expect(
        volumeRangeStart(VolumeRange.week, monday, firstWeekday: DateTime.monday),
        DateTime(2026, 12, 14),
      );
      expect(
        volumeRangeStart(VolumeRange.week, monday, firstWeekday: DateTime.sunday),
        DateTime(2026, 12, 13),
      );
      expect(
        volumeRangeStart(VolumeRange.week, monday, firstWeekday: DateTime.saturday),
        DateTime(2026, 12, 12),
      );
    });
  });

  group('profile volume range preferences', () {
    test('defaults to week, persists saved enum names, and falls back on unknown', () async {
      final previousPlatform = SharedPreferencesAsyncPlatform.instance;
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      addTearDown(() => SharedPreferencesAsyncPlatform.instance = previousPlatform);

      expect(await loadProfileVolumeRange(), VolumeRange.week);

      await saveProfileVolumeRange(VolumeRange.month);
      expect(await loadProfileVolumeRange(), VolumeRange.month);

      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
        profileVolumeRangePrefKey: 'unexpected_value',
      });
      expect(await loadProfileVolumeRange(), VolumeRange.week);
    });
  });

  group('LocalTrainingRepository.getProfileSummary', () {
    late LocalTrainingDatabase db;
    late LocalTrainingRepository repo;

    setUp(() {
      db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
      repo = LocalTrainingRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    Future<int> insertPlan() async {
      final plan = LocalTrainingPlanModel(name: 'Test Plan', totalWeeks: 1, daysPerWeek: 1);
      plan.days['1-1'] = LocalTrainingDayModel(
        week: 1,
        day: 1,
        name: 'Push A',
        actions: [LocalTrainingActionModel(name: 'Bench Press')],
      );
      return repo.savePlan(plan);
    }

    test('deduplicates same-day sessions, ignores empty sessions, and excludes free mode from volume', () async {
      final routineId = await insertPlan();
      final savedPlan = (await repo.getPlans()).single;
      final day = savedPlan.days.values.single;
      final now = DateTime(2026, 12, 12, 18, 0);

      // Same day two sessions (2026-12-12) -> counts as 1 companion day
      final s1 = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(s1))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 12, 9, 0)),
        ),
      );
      await repo.addLog(
        sessionId: s1,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Bench Press',
        setIndex: 1,
        weight: 60,
        reps: 10,
        durationSeconds: 30,
      );

      final s2 = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(s2))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 12, 17, 0)),
        ),
      );
      // Free mode log -> counts toward companion day, NOT volume
      await repo.addLog(
        sessionId: s2,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Cardio Run',
        setIndex: 1,
        weight: 999,
        reps: 999,
        durationSeconds: 600,
        recordMode: localRecordModeFree,
      );

      // Empty session on an earlier day (0 logs) -> should not count
      final emptySession = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(emptySession))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 1, 10, 0)),
        ),
      );

      // Past free-only session on 2026-12-06 -> companion day counted, volume 0
      final freeOnlySession = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(freeOnlySession))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 6, 11, 0)),
        ),
      );
      await repo.addLog(
        sessionId: freeOnlySession,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Stretching',
        setIndex: 1,
        weight: 0,
        reps: 1,
        durationSeconds: 300,
        recordMode: localRecordModeFree,
      );

      final summary = await repo.getProfileSummary(now, firstWeekday: DateTime.monday);
      expect(summary.companionDays, 2);
      expect(summary.firstDay, DateTime(2026, 12, 6));
      expect(summary.volumeFor(VolumeRange.day), 600);
      expect(summary.volumeFor(VolumeRange.week), 600);
      expect(summary.volumeFor(VolumeRange.month), 600);
      expect(summary.volumeFor(VolumeRange.year), 600);
    });

    test('attributes midnight-crossing and backfilled past-day logs by session.startedAt', () async {
      final routineId = await insertPlan();
      final savedPlan = (await repo.getPlans()).single;
      final day = savedPlan.days.values.single;

      // Cross-midnight workout: session started 2026-12-11 23:40, log createdAt 2026-12-12 00:20
      final crossSession = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(crossSession))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 11, 23, 40)),
        ),
      );
      final crossLogId = await repo.addLog(
        sessionId: crossSession,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Squat',
        setIndex: 1,
        weight: 100,
        reps: 5,
        durationSeconds: 40,
      );
      await (db.update(db.localWorkoutLogs)..where((t) => t.id.equals(crossLogId))).write(
        LocalWorkoutLogsCompanion(createdAt: Value(DateTime(2026, 12, 12, 0, 20))),
      );

      // Backfilled workout on past month 2026-11-15 with log createdAt on 2026-12-12
      final backfillSession = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(backfillSession))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 11, 15, 19, 0)),
        ),
      );
      final backfillLogId = await repo.addLog(
        sessionId: backfillSession,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Deadlift',
        setIndex: 1,
        weight: 120,
        reps: 5,
        durationSeconds: 45,
      );
      await (db.update(db.localWorkoutLogs)..where((t) => t.id.equals(backfillLogId))).write(
        LocalWorkoutLogsCompanion(createdAt: Value(DateTime(2026, 12, 12, 12, 0))),
      );

      final summary = await repo.getProfileSummary(
        DateTime(2026, 12, 12, 15, 0),
        firstWeekday: DateTime.monday,
      );
      expect(summary.companionDays, 2);
      expect(summary.firstDay, DateTime(2026, 11, 15));
      // Neither log should be counted in "today" (2026-12-12)
      expect(summary.volumeFor(VolumeRange.day), 0);
      // Cross-midnight session (2026-12-11) counts in this week & month
      expect(summary.volumeFor(VolumeRange.week), 500);
      expect(summary.volumeFor(VolumeRange.month), 500);
      // Both count in year
      expect(summary.volumeFor(VolumeRange.year), 1100);

      // Explicit Monday-first check on Sunday 2026-12-13 including Monday 2026-12-07
      final monSession = await repo.startSession(savedPlan, day);
      await (db.update(db.localWorkoutSessions)..where((t) => t.id.equals(monSession))).write(
        LocalWorkoutSessionsCompanion(
          startedAt: Value(DateTime(2026, 12, 7, 18, 56)),
        ),
      );
      await repo.addLog(
        sessionId: monSession,
        routineId: routineId,
        dayId: day.id,
        exerciseName: 'Bench Press',
        setIndex: 1,
        weight: 212.4,
        reps: 10,
        durationSeconds: 30,
      );
      final sundaySummary = await repo.getProfileSummary(
        DateTime(2026, 12, 13, 7, 15),
        firstWeekday: DateTime.monday,
      );
      expect(sundaySummary.volumeFor(VolumeRange.week), 2624);
    });
  });
}
