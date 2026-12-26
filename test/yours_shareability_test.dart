import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/shareability/yours_share_models.dart';
import 'package:yours/redesign/shareability/yours_share_platform.dart';
import 'package:yours/redesign/shareability/yours_workout_share_poster_page.dart';
import 'package:yours/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('share poster data derives posterKinds, initialFrontIndex, and statElements', () {
    final withMood = _shareData(mood: WorkoutMood.great, freeRecordCount: 2);
    expect(withMood.posterKinds, [PosterKind.date, PosterKind.mood, PosterKind.photo]);
    expect(withMood.initialFrontIndex, 1);
    expect(withMood.statElements, [
      PosterElement.volume,
      PosterElement.sets,
      PosterElement.exercises,
      PosterElement.freeRecords,
      PosterElement.duration,
    ]);

    final freeOnly = YoursWorkoutShareData(
      workoutName: '拉伸放松',
      recordLabel: '训练记录',
      date: DateTime(2026, 6, 17),
      duration: const Duration(minutes: 25),
      exerciseCount: 0,
      setCount: 0,
      freeRecordCount: 3,
      totalVolume: 0,
      note: '',
    );
    expect(freeOnly.posterKinds, [PosterKind.date, PosterKind.photo]);
    expect(freeOnly.initialFrontIndex, 0);
    expect(freeOnly.statElements, [
      PosterElement.freeRecords,
      PosterElement.duration,
    ]);
  });

  test('PosterLayout hide/restore notifies revision and clamps anchor cleanly', () {
    final layout = PosterLayout();
    var ticks = 0;
    layout.revision.addListener(() => ticks++);

    layout.hide(PosterElement.date);
    expect(layout.isVisible(PosterElement.date), isFalse);
    expect(ticks, 1);

    layout.restore(PosterElement.date);
    expect(layout.isVisible(PosterElement.date), isTrue);
    expect(ticks, 2);

    const cardSize = Size(240, 120);
    final clamped = PosterLayout.clampAnchor(const Offset(-20, 900), cardSize);
    expect(clamped.dx, PosterLayout.minGap);
    expect(clamped.dy, kPosterHeight - cardSize.height - PosterLayout.minGap);
    layout.dispose();
  });

  test('StackSlot.at evaluates Travel-Log fan slots, interpolation, and clamping', () {
    final front = StackSlot.at(0);
    expect(front.dx, 0);
    expect(front.dy, 0);
    expect(front.rotDeg, 0);
    expect(front.opacity, 1);

    final right = StackSlot.at(1);
    expect(right.dx, closeTo(56, 0.01));
    expect(right.dy, closeTo(12, 0.01));
    expect(right.rotDeg, closeTo(6, 0.01));
    expect(right.opacity, 1);

    final left = StackSlot.at(-1);
    expect(left.dx, closeTo(-56, 0.01));
    expect(left.dy, closeTo(12, 0.01));
    expect(left.rotDeg, closeTo(-6, 0.01));
    expect(left.opacity, 1);

    final farRight = StackSlot.at(5);
    expect(farRight.dx, closeTo(112, 0.01));
    expect(farRight.opacity, 0);

    final midRight = StackSlot.at(0.5);
    expect(midRight.dx, closeTo(28, 0.01));
    expect(midRight.rotDeg, closeTo(3, 0.01));
  });

  test('workout share data uses clean userNote and counts standard exercises only', () {
    final date = DateTime(2026, 6, 17);
    final data = YoursWorkoutShareData.fromRecord(
      record: LocalTrainingDailyRecord(
        date: date,
        name: '上肢力量训练',
        sessionCount: 2,
        setCount: 3,
        freeRecordCount: 1,
        totalVolume: 8420,
        duration: const Duration(minutes: 48),
        note: '[W1 D1 · 推A]',
        userNote: '今天状态不错',
        mood: WorkoutMood.good,
      ),
      sessions: [
        LocalWorkoutSessionEditModel(
          id: 1,
          startedAt: date,
          endedAt: date.add(const Duration(minutes: 20)),
          dayId: 1,
          dayName: '休息',
          note: '[planMeta]',
          logs: [
            LocalWorkoutLogEditModel(
              id: 1,
              sessionId: 1,
              exerciseName: '卧推',
              setIndex: 1,
              weight: 80,
              reps: 8,
              note: '',
              createdAt: date,
            ),
            LocalWorkoutLogEditModel(
              id: 2,
              sessionId: 1,
              exerciseName: '卧推',
              setIndex: 2,
              weight: 80,
              reps: 8,
              note: '',
              createdAt: date,
            ),
          ],
        ),
        LocalWorkoutSessionEditModel(
          id: 2,
          startedAt: date,
          endedAt: date.add(const Duration(minutes: 48)),
          dayId: 1,
          dayName: '休息',
          note: '',
          logs: [
            LocalWorkoutLogEditModel(
              id: 3,
              sessionId: 2,
              exerciseName: '哑铃划船',
              setIndex: 1,
              weight: 40,
              reps: 10,
              note: '',
              createdAt: date,
            ),
            LocalWorkoutLogEditModel(
              id: 4,
              sessionId: 2,
              exerciseName: '跑步机慢跑',
              recordMode: localRecordModeFree,
              setIndex: 1,
              weight: 0,
              reps: 0,
              note: '',
              createdAt: date,
            ),
          ],
        ),
      ],
      fallbackName: '训练记录',
    );

    expect(data.workoutName, '休息');
    expect(data.recordLabel, '训练记录');
    expect(data.note, '今天状态不错');
    expect(data.mood, WorkoutMood.good);
    expect(data.freeRecordCount, 1);
    expect(data.exerciseCount, 2);
    expect(data.setCount, 3);
    expect(data.totalVolume, 8420);
  });

  test('workout share name aggregates distinct session day snapshots', () {
    final date = DateTime(2026, 6, 29);
    final data = YoursWorkoutShareData.fromRecord(
      record: LocalTrainingDailyRecord(
        date: date,
        name: '训练记录',
        sessionCount: 2,
        setCount: 2,
        totalVolume: 1000,
        duration: const Duration(minutes: 60),
        note: '',
      ),
      sessions: [
        LocalWorkoutSessionEditModel(
          id: 1,
          startedAt: date.add(const Duration(hours: 8)),
          endedAt: date.add(const Duration(hours: 9)),
          routineName: '两个月增肌PPL六练',
          dayName: '推A',
          dayWeek: 8,
          dayIndex: 1,
          note: '',
          logs: const [],
        ),
        LocalWorkoutSessionEditModel(
          id: 2,
          startedAt: date.add(const Duration(hours: 15)),
          endedAt: date.add(const Duration(hours: 16)),
          routineName: '两个月增肌PPL六练',
          dayName: '拉A',
          dayWeek: 8,
          dayIndex: 2,
          note: '',
          logs: const [],
        ),
      ],
      fallbackName: '训练记录',
    );

    expect(data.workoutName, '推A + 拉A');
    expect(data.workoutSubtitle, '两个月增肌PPL六练 · W8 D1 + W8 D2');
  });

  test('workout share name does not fall back to daily record summary text', () {
    final date = DateTime(2026, 6, 16);
    final data = YoursWorkoutShareData.fromRecord(
      record: LocalTrainingDailyRecord(
        date: date,
        name: '未完成训练',
        sessionCount: 1,
        setCount: 1,
        totalVolume: 0,
        duration: const Duration(minutes: 40),
        note: '明天体检 休息\n未完成训练计划',
        incomplete: true,
      ),
      sessions: [
        LocalWorkoutSessionEditModel(
          id: 1,
          startedAt: date,
          endedAt: date.add(const Duration(minutes: 40)),
          note: '明天体检 休息\n未完成训练计划',
          logs: const [],
        ),
      ],
      fallbackName: '训练记录',
    );

    expect(data.workoutName, isEmpty);
    expect(data.workoutName, isNot('未完成训练'));
    expect(data.workoutName, isNot('训练记录'));
  });

  test(
    'workout sessions resolve day name from log day id when session day id is missing',
    () async {
      final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = LocalTrainingRepository(db);
      final now = DateTime(2026, 6, 16, 8);
      final routineId = await db
          .into(db.localRoutines)
          .insert(
            LocalRoutinesCompanion.insert(
              name: '测试计划',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final dayId = await db
          .into(db.localTrainingDays)
          .insert(
            LocalTrainingDaysCompanion.insert(
              routineId: routineId,
              week: 1,
              day: 1,
              name: '胸A',
              updatedAt: now,
            ),
          );
      final sessionId = await db
          .into(db.localWorkoutSessions)
          .insert(
            LocalWorkoutSessionsCompanion.insert(
              routineId: routineId,
              startedAt: now,
              endedAt: Value(now.add(const Duration(minutes: 40))),
              note: const Value('未完成训练计划'),
              updatedAt: now,
            ),
          );
      await db
          .into(db.localWorkoutLogs)
          .insert(
            LocalWorkoutLogsCompanion.insert(
              sessionId: sessionId,
              routineId: routineId,
              dayId: Value(dayId),
              exerciseName: '杠铃卧推',
              setIndex: 1,
              weight: const Value(60),
              reps: const Value(8),
              durationSeconds: const Value(60),
              createdAt: now.add(const Duration(minutes: 1)),
            ),
          );

      final sessions = await repository.getWorkoutSessionsForDate(now);
      final data = YoursWorkoutShareData.fromRecord(
        record: LocalTrainingDailyRecord(
          date: DateTime(2026, 6, 16),
          name: '未完成训练',
          sessionCount: 1,
          setCount: 1,
          totalVolume: 480,
          duration: const Duration(minutes: 40),
          note: '未完成训练计划',
          incomplete: true,
        ),
        sessions: sessions,
        fallbackName: '训练记录',
      );

      expect(sessions.single.dayId, dayId);
      expect(sessions.single.dayName, '胸A');
      expect(data.workoutName, '胸A');
    },
  );

  test('starting a session stores stable routine and day snapshots', () async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = LocalTrainingRepository(db);
    final now = DateTime(2026, 6, 29, 8);
    final routineId = await db
        .into(db.localRoutines)
        .insert(
          LocalRoutinesCompanion.insert(
            syncId: const Value('routine-sync'),
            name: '两个月增肌PPL六练',
            totalWeeks: const Value(8),
            daysPerWeek: const Value(7),
            createdAt: now,
            updatedAt: now,
          ),
        );
    final dayId = await db
        .into(db.localTrainingDays)
        .insert(
          LocalTrainingDaysCompanion.insert(
            syncId: const Value('day-sync'),
            routineId: routineId,
            week: 8,
            day: 1,
            name: '推A',
            updatedAt: now,
          ),
        );

    final sessionId = await repository.startSession(
      LocalTrainingPlanModel(
        id: routineId,
        syncId: 'routine-sync',
        name: '两个月增肌PPL六练',
        totalWeeks: 8,
        daysPerWeek: 7,
      ),
      LocalTrainingDayModel(
        id: dayId,
        syncId: 'day-sync',
        week: 8,
        day: 1,
        name: '推A',
      ),
    );
    final session = await (db.select(
      db.localWorkoutSessions,
    )..where((row) => row.id.equals(sessionId))).getSingle();

    expect(session.routineNameSnapshot, '两个月增肌PPL六练');
    expect(session.routineSyncIdSnapshot, 'routine-sync');
    expect(session.dayNameSnapshot, '推A');
    expect(session.dayWeekSnapshot, 8);
    expect(session.dayIndexSnapshot, 1);
    expect(session.daySyncIdSnapshot, 'day-sync');
  });

  test('workout sessions do not infer stale missing day ids from the routine schedule', () async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = LocalTrainingRepository(db);
    final base = DateTime(2026, 6, 16, 19);
    final routineId = await db
        .into(db.localRoutines)
        .insert(
          LocalRoutinesCompanion.insert(
            name: '两个月增肌PPL六练',
            totalWeeks: const Value(8),
            daysPerWeek: const Value(7),
            createdAt: base,
            updatedAt: base,
          ),
        );

    for (final entry in [
      (week: 6, day: 2, name: '拉A'),
      (week: 6, day: 3, name: '休息'),
      (week: 6, day: 4, name: '腿A'),
    ]) {
      await db
          .into(db.localTrainingDays)
          .insert(
            LocalTrainingDaysCompanion.insert(
              routineId: routineId,
              week: entry.week,
              day: entry.day,
              name: entry.name,
              updatedAt: base,
            ),
          );
    }
    final anchorDay =
        await (db.select(db.localTrainingDays)..where(
              (day) => day.routineId.equals(routineId) & day.week.equals(6) & day.day.equals(4),
            ))
            .getSingle();

    await db.customStatement('PRAGMA foreign_keys = OFF');
    final staleSessionId = await db
        .into(db.localWorkoutSessions)
        .insert(
          LocalWorkoutSessionsCompanion.insert(
            routineId: routineId,
            dayId: const Value(683),
            startedAt: base,
            endedAt: Value(base.add(const Duration(minutes: 40))),
            note: const Value('未完成训练计划'),
            updatedAt: base,
          ),
        );
    await db
        .into(db.localWorkoutLogs)
        .insert(
          LocalWorkoutLogsCompanion.insert(
            sessionId: staleSessionId,
            routineId: routineId,
            dayId: const Value(683),
            exerciseName: '杠铃划船',
            setIndex: 1,
            weight: const Value(60),
            reps: const Value(8),
            durationSeconds: const Value(60),
            createdAt: base.add(const Duration(minutes: 1)),
          ),
        );

    final restSessionId = await db
        .into(db.localWorkoutSessions)
        .insert(
          LocalWorkoutSessionsCompanion.insert(
            routineId: routineId,
            dayId: const Value(684),
            startedAt: base.add(const Duration(days: 1)),
            endedAt: Value(base.add(const Duration(days: 1, minutes: 55))),
            note: const Value('散步喂猫'),
            updatedAt: base,
          ),
        );
    await db
        .into(db.localWorkoutLogs)
        .insert(
          LocalWorkoutLogsCompanion.insert(
            sessionId: restSessionId,
            routineId: routineId,
            dayId: const Value(684),
            exerciseName: '散步',
            setIndex: 1,
            durationSeconds: const Value(3300),
            recordMode: const Value(localRecordModeFree),
            createdAt: base.add(const Duration(days: 1, minutes: 1)),
          ),
        );
    await db.customStatement('PRAGMA foreign_keys = ON');

    final anchorSessionId = await db
        .into(db.localWorkoutSessions)
        .insert(
          LocalWorkoutSessionsCompanion.insert(
            routineId: routineId,
            dayId: Value(anchorDay.id),
            startedAt: base.add(const Duration(days: 2)),
            endedAt: Value(base.add(const Duration(days: 2, minutes: 73))),
            note: const Value('撤销最后一组，返回记录页'),
            updatedAt: base,
          ),
        );
    await db
        .into(db.localWorkoutLogs)
        .insert(
          LocalWorkoutLogsCompanion.insert(
            sessionId: anchorSessionId,
            routineId: routineId,
            dayId: Value(anchorDay.id),
            exerciseName: '深蹲',
            setIndex: 1,
            weight: const Value(100),
            reps: const Value(5),
            durationSeconds: const Value(60),
            createdAt: base.add(const Duration(days: 2, minutes: 1)),
          ),
        );

    final day16 = await repository.getWorkoutSessionsForDate(base);
    final day17 = await repository.getWorkoutSessionsForDate(base.add(const Duration(days: 1)));
    final day18 = await repository.getWorkoutSessionsForDate(base.add(const Duration(days: 2)));

    expect(day16.single.dayName, isEmpty);
    expect(day17.single.dayName, isEmpty);
    expect(day18.single.dayName, '腿A');
  });

  testWidgets('renders 3 posters with mood front when mood exists and 2 without mood', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _pumpSharePosterPage(tester, _shareData(mood: WorkoutMood.great));
    expect(find.byKey(const ValueKey<String>('share-poster-date')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('share-poster-mood')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('share-poster-photo')), findsOneWidget);
    expect(find.text('上肢力量训练'), findsNWidgets(3));
    expect(find.text('8,420'), findsNWidgets(3));
    expect(tester.takeException(), isNull);

    await _pumpSharePosterPage(tester, _shareData(mood: null));
    expect(find.byKey(const ValueKey<String>('share-poster-date')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('share-poster-mood')), findsNothing);
    expect(find.byKey(const ValueKey<String>('share-poster-photo')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping poster element hides it to tray and restores via tray chip per poster', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _pumpSharePosterPage(tester, _shareData(mood: WorkoutMood.good));
    expect(find.byType(ShaderMask), findsNothing);

    // Tap frosted brand icon on front (mood) poster -> moves to tray with text label
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey<String>('share-poster-mood')),
        matching: find.byKey(const ValueKey<String>('share-poster-brand')),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('share-tray-chip-brand')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    // Switch to date poster via keyboard ArrowLeft -> date poster keeps its own brand icon
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('share-tray-chip-brand')), findsNothing);

    // Switch back to mood poster -> tray restores mood poster's hidden state
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('share-tray-chip-brand')), findsOneWidget);

    // Tap tray chip -> restores brand icon onto poster
    await tester.tap(find.byKey(const ValueKey<String>('share-tray-chip-brand')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('share-tray-chip-brand')), findsNothing);
    expect(find.byKey(const ValueKey<String>('share-poster-brand')), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping exposed left and right side posters switches the front poster', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _pumpSharePosterPage(tester, _shareData(mood: WorkoutMood.great));

    final moodCenterY =
        tester.getCenter(find.byKey(const ValueKey<String>('share-poster-mood'))).dy;

    // Initial front is mood (1 of 3); left strip exposes date, right strip exposes photo
    await tester.tapAt(Offset(12, moodCenterY));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('share-poster-date'))).dx,
      closeTo(25, 2),
    );

    // Now mood is exposed on the right -> tap right strip switches back to mood
    await tester.tapAt(Offset(378, moodCenterY));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('share-poster-mood'))).dx,
      closeTo(25, 2),
    );

    // Tap right strip again -> switches to photo
    await tester.tapAt(Offset(378, moodCenterY));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('share-poster-photo'))).dx,
      closeTo(25, 2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging glass card adjusts position cleanly without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _pumpSharePosterPage(tester, _shareData(mood: null));
    final frontVolume = find.descendant(
      of: find.byKey(const ValueKey<String>('share-poster-date')),
      matching: find.text('8,420'),
    );
    final frontTitle = find.descendant(
      of: find.byKey(const ValueKey<String>('share-poster-date')),
      matching: find.text('上肢力量训练'),
    );
    final beforeTop = tester.getTopLeft(frontVolume);
    await tester.timedDrag(
      frontTitle,
      const Offset(0, -80),
      const Duration(milliseconds: 200),
    );
    await tester.pumpAndSettle();
    final afterTop = tester.getTopLeft(frontVolume);
    expect(afterTop.dy, lessThan(beforeTop.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('photo poster disables save until photo chosen and shows green check without SnackBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    var exportCount = 0;
    var saveCount = 0;
    var pickCount = 0;
    final platform = _FakeSharePlatform(
      onPick: () async {
        pickCount++;
        return '/tmp/nonexistent-photo.jpg';
      },
      onSave: (bytes) async {
        expect(bytes, Uint8List.fromList([1, 2, 3]));
        saveCount++;
      },
    );

    await _pumpSharePosterPage(
      tester,
      _shareData(mood: null),
      platform: platform,
      exportPosterBytes: (_, _) async {
        exportCount++;
        return Uint8List.fromList([1, 2, 3]);
      },
    );

    // Move to photo poster (index 1 of [date, photo])
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    // Tapping save when no photo picked is ignored
    await tester.tap(find.byKey(const ValueKey<String>('share-save-button')));
    await tester.pumpAndSettle();
    expect(exportCount, 0);
    expect(saveCount, 0);

    // Tapping empty photo poster background invokes photo picker
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey<String>('share-poster-photo')),
        matching: find.byIcon(Icons.image_outlined),
      ).first,
    );
    await tester.pumpAndSettle();
    expect(pickCount, 1);

    // Save now enabled
    await tester.tap(find.byKey(const ValueKey<String>('share-save-button')));
    for (var i = 0; i < 6 && saveCount == 0; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(exportCount, 1);
    expect(saveCount, 1);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // Advance past 1.8s done timer and verify switching posters does not replay sheen
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    final dateOverlay = tester.widget<YoursWorkoutSheenOverlay>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('share-poster-date')),
        matching: find.byType(YoursWorkoutSheenOverlay),
      ),
    );
    expect(dateOverlay.triggerId, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('save failure shows error SnackBar and recovers idle state', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final platform = _FakeSharePlatform(
      onPick: () async => null,
      onSave: (_) async => throw StateError('disk full'),
    );
    await _pumpSharePosterPage(
      tester,
      _shareData(mood: null),
      platform: platform,
      exportPosterBytes: (_, _) async => Uint8List.fromList([7, 8, 9]),
    );

    await tester.tap(find.byKey(const ValueKey<String>('share-save-button')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('openWorkoutSharePoster pushes SharePosterRoute with fromRect', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = LocalTrainingRepository(db);
    final now = DateTime(2026, 6, 17, 9);
    final routineId = await db.into(db.localRoutines).insert(
          LocalRoutinesCompanion.insert(
            name: 'Push Pull Legs',
            createdAt: now,
            updatedAt: now,
          ),
        );
    final dayId = await db.into(db.localTrainingDays).insert(
          LocalTrainingDaysCompanion.insert(
            routineId: routineId,
            week: 1,
            day: 1,
            name: '胸肩三头',
            updatedAt: now,
          ),
        );
    final sessionId = await db.into(db.localWorkoutSessions).insert(
          LocalWorkoutSessionsCompanion.insert(
            routineId: routineId,
            startedAt: now,
            endedAt: Value(now.add(const Duration(minutes: 45))),
            dayId: Value(dayId),
            mood: const Value('great'),
            note: const Value('[W1 D1]\n训练笔记'),
            updatedAt: now,
          ),
        );
    await db.into(db.localWorkoutLogs).insert(
          LocalWorkoutLogsCompanion.insert(
            sessionId: sessionId,
            routineId: routineId,
            dayId: Value(dayId),
            exerciseName: '杠铃卧推',
            setIndex: 1,
            weight: const Value(60),
            reps: const Value(10),
            createdAt: now.add(const Duration(minutes: 1)),
          ),
        );

    late BuildContext navContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: yoursLightTheme,
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            navContext = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final future = openWorkoutSharePoster(
      context: navContext,
      repository: repository,
      date: now,
      fromRect: const Rect.fromLTWH(20, 120, 350, 180),
    );
    for (var i = 0; i < 20 && find.byType(YoursWorkoutSharePosterPage).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.ancestor(
        of: find.byWidgetPredicate((widget) => widget is Builder && widget == navContext.widget),
        matching: find.byWidgetPredicate((widget) => widget is Opacity && widget.opacity == 0),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(ModalRoute.of(tester.element(find.byType(YoursWorkoutSharePosterPage)))!.opaque, isTrue);
    expect(find.byType(YoursWorkoutSharePosterPage), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('share-poster-mood')), findsOneWidget);
    expect(find.byType(PosterWeatherBackdrop), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == WorkoutMood.great.asset,
      ),
      findsWidgets,
    );

    await tester.tap(find.byKey(const ValueKey<String>('share-close-button')));
    await tester.pump();
    // Near the end of the 360ms reverse transition, the poster stack fades out
    // with the backdrop instead of lingering at opacity 1 over Home.
    await tester.pump(const Duration(milliseconds: 300));
    final stackFade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const ValueKey<String>('share-poster-mood')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(stackFade.opacity.value, lessThan(0.6));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(navContext.mounted, isTrue);
    await future.timeout(const Duration(seconds: 2));
    expect(find.byType(YoursWorkoutSharePosterPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mood poster pauses weather controller when swiped off front', (tester) async {
    final data = _shareData(mood: WorkoutMood.good);
    await tester.pumpWidget(
      MaterialApp(
        theme: yoursLightTheme,
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: YoursWorkoutSharePosterPage(data: data),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final moodBackdrop = tester.widget<PosterWeatherBackdrop>(find.byType(PosterWeatherBackdrop).first);
    final controller = moodBackdrop.controller;
    expect(controller.isRunning, isTrue);

    // Drag left to switch from mood poster (index 1) to photo poster (index 2).
    await tester.drag(find.byKey(const ValueKey<String>('share-poster-mood')), const Offset(-260, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.isRunning, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('buildPosterPhotoProvider uses display/export-sized ResizeImagePolicy.fit', () {
    final provider = buildPosterPhotoProvider(
      '/tmp/YoursPoster/poster-background-sample.jpg',
      devicePixelRatio: 3.0,
    );
    expect(provider, isA<ResizeImage>());
    final resized = provider as ResizeImage;
    expect(resized.policy, ResizeImagePolicy.fit);
    expect(resized.allowUpscaling, isFalse);
    // Must preserve >= 1080x1728 export & 3x zoomed display sharpness (including 4:3 landscape).
    expect(resized.width, greaterThanOrEqualTo(2300));
    expect(resized.height, greaterThanOrEqualTo(2400));
  });

  test('poster temp photo helpers delete only managed poster-background files', () {
    final sandbox = Directory.systemTemp.createTempSync('yours_poster_sweep_test_');
    addTearDown(() {
      if (sandbox.existsSync()) {
        sandbox.deleteSync(recursive: true);
      }
    });

    final posterDir = Directory('${sandbox.path}/YoursPoster')..createSync(recursive: true);
    final orphanA = File('${posterDir.path}/poster-background-a.jpg')..writeAsBytesSync([1, 2]);
    final keepB = File('${posterDir.path}/poster-background-b.jpg')..writeAsBytesSync([3, 4]);
    final unrelated = File('${posterDir.path}/other-note.txt')..writeAsStringSync('keep');
    final outside = File('${sandbox.path}/poster-background-outside.jpg')..writeAsBytesSync([5]);

    expect(isManagedPosterTempPhotoPath(orphanA.path), isTrue);
    expect(isManagedPosterTempPhotoPath(unrelated.path), isFalse);
    expect(isManagedPosterTempPhotoPath(outside.path), isFalse);

    final deletedCount = sweepOrphanedPosterTempPhotos(
      tempDirectory: sandbox,
      keepPath: keepB.path,
    );
    expect(deletedCount, 1);
    expect(orphanA.existsSync(), isFalse);
    expect(keepB.existsSync(), isTrue);
    expect(unrelated.existsSync(), isTrue);
    expect(outside.existsSync(), isTrue);

    deleteManagedPosterTempPhoto(outside.path);
    expect(outside.existsSync(), isTrue);

    deleteManagedPosterTempPhoto(keepB.path);
    expect(keepB.existsSync(), isFalse);
  });

  testWidgets(
    'iOS snapshots static back posters and cleans up temp photo + cache on repick/dispose',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final sandbox = Directory.systemTemp.createTempSync('yours_poster_ios_test_');
      addTearDown(() {
        if (sandbox.existsSync()) {
          sandbox.deleteSync(recursive: true);
        }
      });
      final posterDir = Directory('${sandbox.path}/YoursPoster')..createSync(recursive: true);
      final orphanPhoto = File('${posterDir.path}/poster-background-0.jpg')
        ..writeAsBytesSync([0]);
      final firstPhoto = File('${posterDir.path}/poster-background-1.jpg');
      final secondPhoto = File('${posterDir.path}/poster-background-2.jpg');

      var pickStep = 0;
      final platform = _FakeSharePlatform(
        onPick: () async {
          final target = pickStep++ == 0 ? firstPhoto : secondPhoto;
          target.writeAsBytesSync([0]);
          return target.path;
        },
        onSave: (_) async {},
      );

      await _pumpSharePosterPage(
        tester,
        _shareData(mood: WorkoutMood.great),
        platform: platform,
      );

      // Front is mood; static date & empty-photo back slots use SnapshotWidget on iOS.
      expect(find.byType(SnapshotWidget), findsNWidgets(2));

      // Switch to photo poster and pick first photo.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byKey(const ValueKey<String>('share-poster-photo')),
              matching: find.byIcon(Icons.image_outlined),
            )
            .first,
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
      expect(orphanPhoto.existsSync(), isFalse);
      expect(firstPhoto.existsSync(), isTrue);

      // Repick second photo -> first temp file is deleted immediately.
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
      expect(firstPhoto.existsSync(), isFalse);
      expect(secondPhoto.existsSync(), isTrue);

      // Dispose page -> active temp photo is evicted and deleted.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(secondPhoto.existsSync(), isFalse);
    },
  );
}

class _FakeSharePlatform extends YoursSharePlatform {
  _FakeSharePlatform({required this.onPick, required this.onSave});

  final Future<String?> Function() onPick;
  final Future<void> Function(Uint8List pngBytes) onSave;

  @override
  Future<String?> pickPosterBackground() => onPick();

  @override
  Future<void> savePosterToPhotos(Uint8List pngBytes) => onSave(pngBytes);
}

Future<void> _pumpSharePosterPage(
  WidgetTester tester,
  YoursWorkoutShareData data, {
  YoursSharePlatform? platform,
  Future<Uint8List> Function(GlobalKey posterKey, BuildContext context)? exportPosterBytes,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      key: ObjectKey(data),
      theme: yoursLightTheme,
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
        child: YoursWorkoutSharePosterPage(
          key: ObjectKey(data),
          data: data,
          platform: platform,
          exportPosterBytes: exportPosterBytes,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

YoursWorkoutShareData _shareData({
  WorkoutMood? mood,
  int freeRecordCount = 0,
}) {
  return YoursWorkoutShareData(
    workoutName: '上肢力量训练',
    recordLabel: '训练记录',
    date: DateTime(2026, 6, 17),
    duration: const Duration(minutes: 48),
    exerciseCount: 6,
    setCount: 18,
    freeRecordCount: freeRecordCount,
    totalVolume: 8420,
    note: '今天状态不错，卧推最后两组控制得更稳。',
    mood: mood,
  );
}
