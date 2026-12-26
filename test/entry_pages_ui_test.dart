import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/main.dart'
    show
        configureYoursImageCache,
        evictYoursImageCache,
        kYoursImageCacheMaxBytes,
        kYoursImageCacheMaxEntries;
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/app_update_service.dart';
import 'package:yours/redesign/data/backup_service.dart';
import 'package:yours/redesign/data/custom_exercise_database.dart';
import 'package:yours/redesign/data/custom_exercise_models.dart';
import 'package:yours/redesign/data/custom_exercise_repository.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/pages/exercises/exercise_library_page.dart';
import 'package:yours/redesign/pages/home/home_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_mode_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_session_controller.dart';
import 'package:yours/redesign/pages/plan/plan_page.dart';
import 'package:yours/redesign/pages/profile/profile_page.dart';
import 'package:yours/redesign/pages/profile/settings_page.dart';
import 'package:yours/redesign/shareability/yours_workout_share_poster_page.dart';
import 'package:yours/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await locator.reset();
  });

  testWidgets('home renders empty and long-note workout records', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repository = _NoSeedTrainingRepository(db);
    final now = DateTime.now();
    final targetMonth = now.day >= 3 ? DateTime(now.year, now.month) : DateTime(now.year, now.month - 1);
    final recordDate = DateTime(targetMonth.year, targetMonth.month, 1, 8);
    final emptyDate = DateTime(targetMonth.year, targetMonth.month, 2);
    final plan = LocalTrainingPlanModel(name: '页面验收计划', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '推日 A',
      actions: [LocalTrainingActionModel(name: '深蹲')],
    );
    await repository.savePlan(plan);
    final savedPlan = (await repository.getPlans()).single;
    final day = savedPlan.days.values.single;
    final sessionId = await repository.startSession(savedPlan, day);
    await repository.addLog(
      sessionId: sessionId,
      routineId: savedPlan.id!,
      dayId: day.id,
      exerciseName: '深蹲',
      setIndex: 1,
      weight: 80,
      reps: 8,
      durationSeconds: 0,
    );
    const longNote = '这是一段很长的训练备注，用于验证首页训练记录卡在字体放大和窄屏下仍然能够正常换行显示。';
    await repository.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: recordDate,
      endedAt: recordDate.add(const Duration(minutes: 45)),
      note: longNote,
    );

    await tester.pumpWidget(_testApp(HomePage(repository: repository)));
    await tester.pumpAndSettle();

    if (targetMonth.month != now.month || targetMonth.year != now.year) {
      await tester.drag(find.byType(PageView), const Offset(320, 0));
      await tester.pumpAndSettle();
    }

    await tester.tap(
      find.byKey(ValueKey('home-day-${recordDate.year}-${recordDate.month}-${recordDate.day}')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-record-card')), findsOneWidget);
    expect(find.text('推日 A'), findsOneWidget);
    expect(find.text(longNote), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_outlined), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    expect(find.byType(YoursMoodField), findsNothing);
    expect(find.byKey(const ValueKey('home-hero-numeral')), findsOneWidget);
    expect(find.text('kg'), findsOneWidget);
    expect(find.text('组'), findsOneWidget);
    expect(find.text('分钟'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(ValueKey('home-day-${emptyDate.year}-${emptyDate.month}-${emptyDate.day}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('休息'), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_outlined), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('home labels free-only workout records as free items', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repository = _NoSeedTrainingRepository(db);
    final now = DateTime.now();
    final recordDate = DateTime(now.year, now.month, 1, 8);
    final plan = LocalTrainingPlanModel(name: '自由记录计划', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '有氧',
      actions: [LocalTrainingActionModel(name: '快走', recordMode: localRecordModeFree)],
    );
    await repository.savePlan(plan);
    final savedPlan = (await repository.getPlans()).single;
    final day = savedPlan.days.values.single;
    final sessionId = await repository.startSession(savedPlan, day);
    await repository.addLog(
      sessionId: sessionId,
      routineId: savedPlan.id!,
      dayId: day.id,
      exerciseName: '快走',
      setIndex: 1,
      weight: 0,
      reps: 0,
      durationSeconds: 1200,
      recordMode: localRecordModeFree,
    );
    await repository.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: recordDate,
      endedAt: recordDate.add(const Duration(minutes: 20)),
      note: '',
    );

    await tester.pumpWidget(_testApp(HomePage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('home-day-${recordDate.year}-${recordDate.month}-${recordDate.day}')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-record-card')), findsOneWidget);
    expect(find.text('有氧'), findsOneWidget);
    expect(find.text('项'), findsOneWidget);
    expect(find.text('分钟'), findsOneWidget);
    expect(find.text('组'), findsNothing);
    expect(find.text('kg'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('home hides historical automatic incomplete marker', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repository = _NoSeedTrainingRepository(db);
    final now = DateTime.now();
    final recordDate = DateTime(now.year, now.month, 1, 8);
    final plan = LocalTrainingPlanModel(name: '历史未完成标记', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: 'D1',
      actions: [LocalTrainingActionModel(name: '深蹲')],
    );
    await repository.savePlan(plan);
    final savedPlan = (await repository.getPlans()).single;
    final day = savedPlan.days.values.single;
    final sessionId = await repository.startSession(savedPlan, day);
    await repository.addLog(
      sessionId: sessionId,
      routineId: savedPlan.id!,
      dayId: day.id,
      exerciseName: '深蹲',
      setIndex: 1,
      weight: 80,
      reps: 8,
      durationSeconds: 0,
    );
    await repository.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: recordDate,
      endedAt: recordDate.add(const Duration(minutes: 45)),
      note: '状态不佳，收工。\n未完成训练计划',
    );

    await tester.pumpWidget(_testApp(HomePage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('home-day-${recordDate.year}-${recordDate.month}-${recordDate.day}')),
    );
    await tester.pumpAndSettle();

    expect(find.text('状态不佳，收工。'), findsOneWidget);
    expect(find.text('未完成训练计划'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('home renders mood field, hides empty note, and jumps back to today', (
    tester,
  ) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repository = _NoSeedTrainingRepository(db);
    final now = DateTime.now();
    final targetMonth = now.day >= 2 ? DateTime(now.year, now.month) : DateTime(now.year, now.month - 1);
    final moodDate = DateTime(targetMonth.year, targetMonth.month, 1, 8);
    final plan = LocalTrainingPlanModel(name: '感受卡片测试计划', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '拉日 A',
      actions: [LocalTrainingActionModel(name: '深蹲')],
    );
    await repository.savePlan(plan);
    final savedPlan = (await repository.getPlans()).single;
    final day = savedPlan.days.values.single;
    final sessionId = await repository.startSession(savedPlan, day);
    await repository.addLog(
      sessionId: sessionId,
      routineId: savedPlan.id!,
      dayId: day.id,
      exerciseName: '深蹲',
      setIndex: 1,
      weight: 90,
      reps: 5,
      durationSeconds: 0,
    );
    await repository.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: moodDate,
      endedAt: moodDate.add(const Duration(minutes: 30)),
      note: '',
      mood: WorkoutMood.great,
    );

    await tester.pumpWidget(_testApp(HomePage(repository: repository)));
    await tester.pumpAndSettle();

    AnimatedOpacity todayChipOpacity() => tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byKey(const ValueKey('home-jump-today')),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(todayChipOpacity().opacity, 0.0);

    if (targetMonth.month != now.month || targetMonth.year != now.year) {
      await tester.drag(find.byType(PageView), const Offset(320, 0));
      await tester.pumpAndSettle();
    }

    await tester.tap(
      find.byKey(ValueKey('home-day-${moodDate.year}-${moodDate.month}-${moodDate.day}')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(YoursMoodField), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_outlined), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    expect(find.textContaining('${moodDate.month}月${moodDate.day}日'), findsOneWidget);
    expect(find.text('拉日 A'), findsOneWidget);
    expect(todayChipOpacity().opacity, 1.0);

    await tester.tap(find.byKey(const ValueKey('home-jump-today')));
    await tester.pumpAndSettle();
    expect(todayChipOpacity().opacity, 0.0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('workout record detail page saves selected mood', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repository = _NoSeedTrainingRepository(db);
    final date = DateTime(2026, 6, 5, 9);
    final plan = LocalTrainingPlanModel(name: '详情感受测试', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '推日',
      actions: [LocalTrainingActionModel(name: '卧推')],
    );
    await repository.savePlan(plan);
    final savedPlan = (await repository.getPlans()).single;
    final day = savedPlan.days.values.single;
    final sessionId = await repository.startSession(savedPlan, day);
    await repository.addLog(
      sessionId: sessionId,
      routineId: savedPlan.id!,
      dayId: day.id,
      exerciseName: '卧推',
      setIndex: 1,
      weight: 60,
      reps: 8,
      durationSeconds: 0,
    );
    await repository.updateWorkoutSession(
      sessionId: sessionId,
      startedAt: date,
      endedAt: date.add(const Duration(minutes: 40)),
      note: '详情测试',
    );

    await tester.pumpWidget(
      _testApp(WorkoutRecordDetailPage(date: date, repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('mood-picker-tired')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final saved = (await repository.getWorkoutSessionsForDate(date)).single;
    expect(saved.mood, WorkoutMood.tired);

    await tester.tap(find.byIcon(Icons.ios_share_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final poster = tester.widget<YoursWorkoutSharePosterPage>(
      find.byType(YoursWorkoutSharePosterPage),
    );
    expect(poster.data.mood, WorkoutMood.tired);
    expect(poster.data.totalVolume, 480);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'HomeWeatherController survives pause/resume transitions at full tier',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await tester.pumpWidget(
        _testApp(
          Builder(
            builder: (context) => const SizedBox(width: 390, height: 844),
          ),
        ),
      );
      final controller = HomeWeatherController(vsync: const TestVSync());
      controller.setViewportSize(const Size(390, 844));
      controller.setMood(WorkoutMood.great);
      expect(controller.isRunning, isTrue);

      controller.syncEnvironment(homeTabSelected: false);
      expect(controller.isRunning, isFalse);

      controller.syncEnvironment(homeTabSelected: true);
      expect(controller.isRunning, isTrue);
      controller.dispose();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('plan page preserves filters, cards, menus, and swipe actions', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedTrainingRepository(db);
    final activeId = await repository.savePlan(
      LocalTrainingPlanModel(
        name: '这是一个用于验证长标题不会溢出的训练计划 Long Training Plan',
        totalWeeks: 12,
        daysPerWeek: 7,
      ),
    );
    final archivedId = await repository.savePlan(
      LocalTrainingPlanModel(name: '已归档计划', archived: true),
    );

    await tester.pumpWidget(_testApp(PlanPage(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey('plan-card-$activeId')), findsOneWidget);
    expect(find.text('待同步'), findsNothing);
    expect(find.text('编排未完成'), findsNothing);
    expect(find.text('编排完成'), findsNothing);
    expect(find.byKey(const ValueKey('plan-create')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byKey(ValueKey('plan-card-$activeId')), const Offset(-220, 0));
    await tester.pump();
    expect(find.text('编辑'), findsWidgets);
    expect(find.text('删除'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('已归档'));
    await tester.pumpAndSettle();
    expect(find.text('已归档计划'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('plan-menu-$archivedId')));
    await tester.pumpAndSettle();
    expect(find.text('恢复使用'), findsOneWidget);
    Navigator.of(tester.element(find.text('恢复使用'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('使用中'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('plan-menu-$activeId')));
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsWidgets);
    expect(find.text('归档'), findsOneWidget);
    expect(find.text('删除'), findsWidgets);
    Navigator.of(tester.element(find.text('归档'))).pop();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('local gym mode starts and renders active workout inputs', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    try {
      final repository = _NoSeedTrainingRepository(db);
      final plan = LocalTrainingPlanModel(name: '训练中页面验收计划', totalWeeks: 1, daysPerWeek: 1);
      plan.days['1-1'] = LocalTrainingDayModel(
        week: 1,
        day: 1,
        name: 'D1',
        actions: [
          LocalTrainingActionModel(
            name: '深蹲',
            targetSets: 3,
            targetReps: 8,
            targetWeight: 80,
            targetRestSeconds: 90,
            note: '计划动作备注',
          ),
        ],
      );
      await repository.savePlan(plan);
      final savedPlan = (await repository.getPlans()).single;
      final day = savedPlan.days.values.single;
      await LocalGymSessionController.instance.startOrResume(savedPlan, day);

      await tester.pumpWidget(_testApp(LocalGymModePage(plan: savedPlan, day: day)));
      await tester.pump();
      await tester.pump();

      expect(find.text('D1'), findsOneWidget);
      expect(find.text('杠铃深蹲'), findsWidgets);
      expect(find.byKey(const ValueKey('gym-primary-button')), findsOneWidget);

      TextField fieldByKey(String key) => tester.widget<TextField>(find.byKey(ValueKey(key)));
      expect(fieldByKey('gym-weight-input').controller?.text, '80');
      expect(fieldByKey('gym-reps-input').controller?.text, '8');
      expect(find.text('计划动作备注'), findsWidgets);

      await tester.enterText(find.byKey(const ValueKey('gym-weight-input')), '82.5');
      await tester.enterText(find.byKey(const ValueKey('gym-reps-input')), '7');

      await tester.tap(find.byKey(const ValueKey('gym-card-menu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('调整组间休息'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final restInputFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.decoration?.labelText == '休息时间 s',
      );
      expect(tester.widget<TextField>(restInputFinder).controller?.text, '90');
      await tester.enterText(restInputFinder, '0');
      await tester.tap(find.text('完成'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.byKey(const ValueKey('gym-primary-button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();

      final callbackError = tester.takeException();
      final savedLogs = await db.select(db.localWorkoutLogs).get();
      final drafts = await db.select(db.localWorkoutSetDrafts).get();
      expect(callbackError, isNull, reason: '保存按钮回调抛出了异常。');
      expect(
        savedLogs,
        hasLength(1),
        reason:
            '保存按钮没有写入训练记录；isActive=${LocalGymSessionController.instance.isActive}, '
            'isSaving=${LocalGymSessionController.instance.isSaving}, '
            'isFinished=${LocalGymSessionController.instance.isFinished}, drafts=${drafts.length}',
      );
      final savedLog = savedLogs.single;
      expect(savedLog.actualWeight, 82.5);
      expect(savedLog.actualReps, 7);
      expect(savedLog.restSeconds, 0);
      expect(savedLog.note, isEmpty);
      expect(savedLog.noteEdited, isFalse);
      expect(savedLog.hasActualValues, isTrue);

      await tester.pump(const Duration(milliseconds: 820));
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }

      await tester.tap(find.byKey(const ValueKey('gym-note-trigger')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final noteInputFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.decoration?.labelText == '备注',
      );
      expect(tester.widget<TextField>(noteInputFinder).controller?.text, '计划动作备注');
      await tester.enterText(noteInputFinder, '计划动作备注；第二组呼吸调整后舒服多了');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.tap(find.text('完成'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final editedDraft = (await db.select(db.localWorkoutSetDrafts).get()).single;
      expect(editedDraft.setIndex, 2);
      expect(editedDraft.noteText, '计划动作备注；第二组呼吸调整后舒服多了');
      expect(editedDraft.noteEdited, isTrue);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      if (LocalGymSessionController.instance.isActive) {
        await LocalGymSessionController.instance.finishSessionLocal(
          note: 'widget smoke cleanup',
        );
      }
      await locator.reset();
      await db.close();
    }
  });

  testWidgets('local gym free record duration defaults to zero when no explicit duration', (
    tester,
  ) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    try {
      final repository = _NoSeedTrainingRepository(db);
      final plan = LocalTrainingPlanModel(name: '平板支撑输入框测试', totalWeeks: 1, daysPerWeek: 1);
      plan.days['1-1'] = LocalTrainingDayModel(
        week: 1,
        day: 1,
        name: '腿A',
        actions: [
          LocalTrainingActionModel(
            name: 'built_in:plank',
            targetSets: 3,
            targetReps: 45,
            recordMode: localRecordModeFree,
            note: '平板支撑｜45-60 秒',
          ),
          LocalTrainingActionModel(name: '深蹲', targetSets: 1, targetReps: 8),
        ],
      );
      await repository.savePlan(plan);
      final savedPlan = (await repository.getPlans()).single;
      final day = savedPlan.days.values.single;
      await LocalGymSessionController.instance.startOrResume(savedPlan, day);

      await tester.pumpWidget(_testApp(LocalGymModePage(plan: savedPlan, day: day)));
      await tester.pump();
      await tester.pump();

      TextField durationField() =>
          tester.widget<TextField>(find.byKey(const ValueKey('gym-duration-input')));

      expect(durationField().controller?.text, '');
      LocalGymSessionController.instance.previewNextSet();
      await tester.pump();
      LocalGymSessionController.instance.previewPreviousSet();
      await tester.pump();
      expect(durationField().controller?.text, '');
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      if (LocalGymSessionController.instance.isActive) {
        await LocalGymSessionController.instance.finishSessionLocal(note: 'free duration cleanup');
      }
      await locator.reset();
      await db.close();
    }
  });

  testWidgets('local gym free record inputs default to explicit plan targets', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    try {
      final repository = _NoSeedTrainingRepository(db);
      final plan = LocalTrainingPlanModel(name: '自由记录默认值测试', totalWeeks: 1, daysPerWeek: 1);
      plan.days['1-1'] = LocalTrainingDayModel(
        week: 1,
        day: 1,
        name: 'D1',
        actions: [
          LocalTrainingActionModel(
            name: '跑步',
            targetSets: 1,
            targetWeight: 5,
            targetRestSeconds: 60,
            targetDurationSeconds: 900,
            recordMode: localRecordModeFree,
            note: '计划备注',
          ),
        ],
      );
      await repository.savePlan(plan);
      final savedPlan = (await repository.getPlans()).single;
      final day = savedPlan.days.values.single;
      await LocalGymSessionController.instance.startOrResume(savedPlan, day);

      await tester.pumpWidget(_testApp(LocalGymModePage(plan: savedPlan, day: day)));
      await tester.pump();
      await tester.pump();

      TextField fieldByKey(String key) => tester.widget<TextField>(find.byKey(ValueKey(key)));
      expect(fieldByKey('gym-weight-input').controller?.text, '5');
      expect(fieldByKey('gym-duration-input').controller?.text, '900');
      expect(find.text('计划备注'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      if (LocalGymSessionController.instance.isActive) {
        await LocalGymSessionController.instance.finishSessionLocal(note: 'free targets cleanup');
      }
      await locator.reset();
      await db.close();
    }
  });

  testWidgets('exercise library preserves accordion parts, search quick-create, and sheets', (
    tester,
  ) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        chineseName: '超长名称杠铃深蹲 Long Barbell Squat Exercise',
        bodyPart: '脚・下半身トレーニング',
        equipment: '杠铃',
        primaryMuscles: '股四头肌',
        description: '很长的动作说明，用于验证动作卡在窄屏和字体放大时不会发生文字溢出。',
      ),
    );
    await repository.saveExercise(
      CustomExerciseModel(
        chineseName: '俯卧撑',
        bodyPart: '胸部',
        equipment: '徒手',
        primaryMuscles: '胸大肌',
        description: '基础推类动作',
      ),
    );

    await tester.pumpWidget(_testApp(ExerciseLibraryPage(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exercise-add')), findsOneWidget);
    expect(find.byKey(const ValueKey('exercise-part-脚・下半身トレーニング')), findsOneWidget);
    expect(find.byKey(const ValueKey('exercise-part-胸部')), findsOneWidget);
    expect(find.text('超长名称杠铃深蹲 Long Barbell Squat Exercise'), findsNothing);
    expect(tester.takeException(), isNull);

    final searchField = find.descendant(
      of: find.byKey(const ValueKey('exercise-search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(searchField, '不存在的动作');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-quick-create')), findsOneWidget);
    expect(find.text('新建「不存在的动作」'), findsOneWidget);

    await tester.enterText(searchField, '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-part-脚・下半身トレーニング')));
    await tester.pumpAndSettle();
    expect(find.text('超长名称杠铃深蹲 Long Barbell Squat Exercise'), findsOneWidget);
    expect(find.text('俯卧撑'), findsNothing);

    await tester.tap(find.text('超长名称杠铃深蹲 Long Barbell Squat Exercise'));
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-editor-save')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const ValueKey('exercise-editor-save')))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('exercise-add')));
    await tester.pumpAndSettle();
    expect(find.text('保存'), findsOneWidget);
  });

  testWidgets('settings entries keep inline appearance and language navigation', (tester) async {
    await tester.pumpWidget(
      _testApp(const SettingsPage()),
    );

    expect(find.byKey(const ValueKey('settings-appearance')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-language')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-about')), findsNothing);
    expect(find.text('浅色'), findsOneWidget);
    expect(find.text('深色'), findsOneWidget);
    expect(find.text('系统'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    expect(find.text('跟随系统'), findsOneWidget);
  });

  testWidgets('profile entry cards render and settings navigation remains available', (
    tester,
  ) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    addTearDown(() async {
      await locator.reset();
      await db.close();
    });

    await tester.pumpWidget(_testApp(const ProfilePage()));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-account-card')), findsNothing);
    expect(find.byKey(const ValueKey('profile-companion-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-volume-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-data-entry')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-skills-entry')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-about-entry')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-settings-entry')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-settings-entry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-appearance')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile data management and about entry states remain reachable', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    addTearDown(() async {
      await locator.reset();
      await db.close();
    });

    await tester.pumpWidget(_testApp(const ProfilePage()));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile-data-entry')));
    await tester.pumpAndSettle();
    expect(find.text('数据管理'), findsWidgets);
    expect(find.text('服务器同步'), findsOneWidget);
    expect(find.text('未设置'), findsOneWidget);
    expect(find.text('立即同步'), findsNothing);
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(find.text('数据管理').last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-about-entry')));
    await tester.pumpAndSettle();
    expect(find.text('有思 Yours'), findsOneWidget);
    expect(find.text('官网'), findsOneWidget);
    expect(find.text('yours-app.uk'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
  });

  testWidgets('server settings sheet closes after editing fields without framework errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    addTearDown(() async {
      await locator.reset();
      await db.close();
    });

    await tester.pumpWidget(_testApp(const ProfilePage()));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile-data-entry')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('data-server-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-server-entry')));
    await tester.pump(const Duration(milliseconds: 300));

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'not-a-url');
    await tester.enterText(fields.at(1), 'test-token');
    await tester.pump();

    expect(tester.takeException(), isNull);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('server-url-field')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('data management page renders server states and busy actions', (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = ValueNotifier<YoursDataManagementSnapshot>(
      YoursDataManagementSnapshot(
        latestBackupUpdatedAt: DateTime(2026, 6, 19, 21, 37),
        latestVaultExportedAt: DateTime(2026, 6, 19, 21, 36),
        serverConfigured: true,
        iCloudStatus: const ICloudDriveStatus(
          available: true,
          state: 'available',
          message: 'ok',
        ),
        serverSyncStatus: ServerSyncStatus(
          available: true,
          serverVersion: '1.0.0',
          protocolVersion: 1,
          identityMode: 'localId',
          eventCount: 12,
          latestCursor: 9,
          latestBackupBytes: 2048,
          latestBackupAt: DateTime(2026, 6, 19, 21, 38),
          message: 'ok',
        ),
        pendingSyncCount: 3,
      ),
    );
    addTearDown(snapshot.dispose);
    var syncCalls = 0;
    final vaultCompleter = Completer<void>();
    final exportCompleter = Completer<void>();

    await tester.pumpWidget(
      _testApp(
        YoursDataManagementPage(
          snapshotListenable: snapshot,
          onCreateBackup: () => exportCompleter.future,
          onExportBackupToICloud: () async {},
          onPickBackupFile: () async => null,
          onPickICloudBackup: () async => null,
          onRestoreBackupFile: (file, {bool fromICloud = false}) async =>
              throw UnimplementedError(),
          onExportVault: () => vaultCompleter.future,
          onImportVaultInbox: () async {},
          onTestServerConnection: (draft) async => throw UnimplementedError(),
          onCopyServerDiagnostics: (draft) async {},
          onSaveServerSettings: (result) async {},
          onSyncServer: () async => syncCalls++,
        ),
        textScale: 1.4,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('数据管理'), findsOneWidget);
    expect(find.text('06-19 21:37'), findsOneWidget);
    expect(find.text('06-19 21:36 导出'), findsOneWidget);
    expect(find.text('备份文件没有加密，别公开分享。'), findsOneWidget);
    expect(find.text('最近快照 06-19 21:38'), findsOneWidget);
    expect(find.text('本地数据安全'), findsNothing);
    expect(find.text('条待同步'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('data-vault-export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-vault-export')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    vaultCompleter.complete();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('data-server-sync')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-server-sync')));
    await tester.pump();
    expect(syncCalls, 1);

    await tester.ensureVisible(find.byKey(const ValueKey('data-backup-create')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-backup-create')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    exportCompleter.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('data management page collapses server card when unconfigured', (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = ValueNotifier<YoursDataManagementSnapshot>(
      const YoursDataManagementSnapshot(
        serverConfigured: false,
        pendingSyncCount: 0,
      ),
    );
    addTearDown(snapshot.dispose);
    var syncCalls = 0;

    await tester.pumpWidget(
      _testApp(
        YoursDataManagementPage(
          snapshotListenable: snapshot,
          onCreateBackup: () async {},
          onExportBackupToICloud: () async {},
          onPickBackupFile: () async => null,
          onPickICloudBackup: () async => null,
          onRestoreBackupFile: (file, {bool fromICloud = false}) async =>
              throw UnimplementedError(),
          onExportVault: () async {},
          onImportVaultInbox: () async {},
          onTestServerConnection: (draft) async => throw UnimplementedError(),
          onCopyServerDiagnostics: (draft) async {},
          onSaveServerSettings: (result) async {},
          onSyncServer: () async => syncCalls++,
        ),
        textScale: 1.4,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('data-server-entry')), findsOneWidget);
    expect(find.text('未设置'), findsOneWidget);
    expect(find.text('立即同步'), findsNothing);
    expect(syncCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day edit keeps free duration after switching from standard reps', (tester) async {
    LocalTrainingDayModel? saved;
    final day = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '腿B',
      actions: [
        LocalTrainingActionModel(
          name: '螃蟹走',
          targetSets: 2,
          targetReps: 12,
          targetWeight: 12,
        ),
      ],
    );

    await tester.pumpWidget(
      _testApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await Navigator.of(context).push<LocalTrainingDayModel>(
                MaterialPageRoute(
                  builder: (_) => DayEditPage(editDay: day, week: 1, day: 1),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('自由记录'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('plan-day-1-1-action-0-free-weight')),
      '',
    );
    await tester.enterText(
      find.byKey(const ValueKey('plan-day-1-1-action-0-free-duration')),
      '60',
    );
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final action = saved!.actions.single;
    expect(action.recordMode, localRecordModeFree);
    expect(action.targetSets, 1);
    expect(action.targetWeight, isNull);
    expect(action.targetDurationSeconds, 60);
    expect(tester.takeException(), isNull);
  });

  testWidgets('about yours sheet renders update state matrix', (tester) async {
    final updateService = AppUpdateService(isAndroid: () => true);
    final upToDate = updateService.evaluateAndroidUpdate(
      currentVersion: '1.0.0',
      currentBuild: 10,
      manifest: const AndroidUpdateManifest(
        latestVersion: '1.0.0',
        latestBuild: 10,
        downloadUrl: 'https://example.com/app.apk',
        releaseNotes: ['ok'],
      ),
    );
    final hasUpdate = updateService.evaluateAndroidUpdate(
      currentVersion: '1.0.0',
      currentBuild: 10,
      manifest: const AndroidUpdateManifest(
        latestVersion: '1.1.0',
        latestBuild: 11,
        downloadUrl: 'https://example.com/app.apk',
        releaseNotes: ['new'],
      ),
    );
    var checkCalls = 0;

    for (final state in <AppUpdateState>[
      const AppUpdateState.idle(),
      const AppUpdateState.checking(),
      upToDate,
      hasUpdate,
      const AppUpdateState.failed('network'),
    ]) {
      await tester.pumpWidget(
        _testApp(
          YoursAboutSheet(
            officialWebsiteUrl: 'https://yours-app.uk',
            githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
            showUpdateCheck: true,
            updateState: state,
            onCheckUpdate: () async => checkCalls++,
          ),
        ),
      );
      if (state.isChecking) {
        await tester.pump();
      } else {
        await tester.pumpAndSettle();
      }
      expect(find.text('有思 Yours'), findsOneWidget);
      expect(find.text('官网'), findsOneWidget);
      expect(find.text('yours-app.uk'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('github.com'), findsOneWidget);
      final links = find.byIcon(Icons.open_in_new_rounded);
      expect(links, findsNWidgets(state.hasUpdate ? 4 : 3));
      expect(tester.getCenter(links.at(0)).dx, tester.getCenter(links.at(1)).dx);
      expect(tester.getCenter(links.at(2)).dx, tester.getCenter(links.at(1)).dx);
      expect(find.text('检查更新'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      _testApp(
        YoursAboutSheet(
          officialWebsiteUrl: 'https://yours-app.uk',
          githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
          showUpdateCheck: true,
          updateState: const AppUpdateState.idle(),
          onCheckUpdate: () async => checkCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Android'), findsOneWidget);
    await tester.ensureVisible(find.text('检查更新'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('检查更新'));
    await tester.pump();
    expect(checkCalls, 1);

    await tester.pumpWidget(
      _testApp(
        YoursAboutSheet(
          officialWebsiteUrl: 'https://yours-app.uk',
          githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
          showUpdateCheck: true,
          updateState: const AppUpdateState.checking(),
          onCheckUpdate: () async => checkCalls++,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('检查中'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        YoursAboutSheet(
          officialWebsiteUrl: 'https://yours-app.uk',
          githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
          showUpdateCheck: true,
          updateState: upToDate,
          onCheckUpdate: () async => checkCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('已是最新'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        YoursAboutSheet(
          officialWebsiteUrl: 'https://yours-app.uk',
          githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
          showUpdateCheck: true,
          updateState: hasUpdate,
          onCheckUpdate: () async => checkCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('有新版本 1.1.0'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        YoursAboutSheet(
          officialWebsiteUrl: 'https://yours-app.uk',
          githubRepositoryUrl: 'https://github.com/Maqiaogongmin/yours-app',
          showUpdateCheck: true,
          updateState: const AppUpdateState.failed('network'),
          onCheckUpdate: () async => checkCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('检查失败'), findsOneWidget);
  });

  testWidgets('entry pages fit 280 width at 1.4 text scale', (tester) async {
    tester.view.physicalSize = const Size(280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final trainingDb = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    final exerciseDb = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(trainingDb.close);
    addTearDown(exerciseDb.close);
    final planRepository = _NoSeedTrainingRepository(trainingDb);
    final exerciseRepository = _NoSeedExerciseRepository(exerciseDb);
    await planRepository.savePlan(
      LocalTrainingPlanModel(name: '非常长的训练计划标题 Long training plan title'),
    );
    await exerciseRepository.saveExercise(
      CustomExerciseModel(
        chineseName: '非常长的动作名称 Long exercise title',
        bodyPart: '脚・下半身トレーニング',
        equipment: '自重训练',
        primaryMuscles: '全身',
        description: '用于检查响应式布局的长说明文字',
      ),
    );

    for (final page in <Widget>[
      PlanPage(repository: planRepository),
      ExerciseLibraryPage(repository: exerciseRepository),
      const SettingsPage(),
    ]) {
      await tester.pumpWidget(_testApp(page, textScale: 1.4));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('plan edit and day edit flow fit dark 280 width at 1.4 text scale', (tester) async {
    tester.view.physicalSize = const Size(280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final plan = LocalTrainingPlanModel(
      name: '非常长的计划编辑标题 Long plan edit title',
      totalWeeks: 2,
      daysPerWeek: 3,
    );
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '非常长的训练日名称 Long day name',
      actions: [
        LocalTrainingActionModel(
          name: '深蹲',
          targetSets: 5,
          targetReps: 12,
          targetWeight: 120,
          targetRestSeconds: 90,
          note: '这是一段很长的动作备注，用于验证动作参数和备注在深色窄屏下不会溢出。',
        ),
      ],
    );

    await tester.pumpWidget(
      _testApp(PlanEditPage(plan: plan), theme: yoursDarkTheme, textScale: 1.4),
    );
    await tester.pumpAndSettle();
    expect(find.text('非常长的计划编辑标题 Long plan edit title'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('非常长的训练日名称 Long day name'));
    await tester.pumpAndSettle();
    expect(find.textContaining('深蹲'), findsWidgets);
    expect(find.textContaining('动作备注'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plan edit returns saved changes and cancel keeps null result', (tester) async {
    final plan = LocalTrainingPlanModel(name: '原计划', totalWeeks: 2, daysPerWeek: 2);
    LocalTrainingPlanModel? saved;

    await tester.pumpWidget(
      _testApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await Navigator.of(context).push<LocalTrainingPlanModel>(
                MaterialPageRoute(builder: (_) => PlanEditPage(plan: plan.deepCopy())),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '新计划名称');
    await tester.enterText(find.byType(TextField).at(1), '3');
    await tester.enterText(find.byType(TextField).at(2), '4');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(saved?.name, '新计划名称');
    expect(saved?.totalWeeks, 3);
    expect(saved?.daysPerWeek, 4);

    saved = null;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day edit returns updated action target parameters', (tester) async {
    final day = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: 'D1',
      actions: [
        LocalTrainingActionModel(
          name: '深蹲',
          targetSets: 3,
          targetReps: 8,
          targetWeight: 80,
          targetRestSeconds: 60,
          note: '旧备注',
        ),
      ],
    );
    LocalTrainingDayModel? saved;

    await tester.pumpWidget(
      _testApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await Navigator.of(context).push<LocalTrainingDayModel>(
                MaterialPageRoute(
                  builder: (_) => DayEditPage(editDay: day.copyWith(), week: 1, day: 1),
                ),
              );
            },
            child: const Text('open-day'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open-day'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '5');
    await tester.enterText(fields.at(1), '12');
    await tester.enterText(fields.at(2), '100.5');
    await tester.enterText(fields.at(3), '90');
    await tester.enterText(fields.at(4), '新动作备注');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final action = saved!.actions.single;
    expect(action.targetSets, 5);
    expect(action.targetReps, 12);
    expect(action.targetWeight, 100.5);
    expect(action.targetRestSeconds, 90);
    expect(action.note, '新动作备注');
    expect(tester.takeException(), isNull);
  });

  testWidgets('exercise editor sheet supports long fields in dark small layout', (tester) async {
    tester.view.physicalSize = const Size(280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);

    await tester.pumpWidget(
      _testApp(ExerciseLibraryPage(repository: repository), theme: yoursDarkTheme, textScale: 1.4),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-add')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('exercise-editor-name')),
      '非常长的自定义动作名称 Long custom exercise name',
    );
    await tester.enterText(
      find.byKey(const ValueKey('exercise-editor-description')),
      '长说明文本用于验证窄屏下深色底部面板布局正常',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-editor-save')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exercise editor requires name and returns edited values', (tester) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);

    await tester.pumpWidget(_testApp(ExerciseLibraryPage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-add')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-editor-save')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('exercise-editor-name')), '自定义划船');
    await tester.pump();
    await tester.ensureVisible(find.text('背'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('背'));
    await tester.pump();
    await tester.ensureVisible(find.text('哑铃'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('哑铃'));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('exercise-editor-description')), '动作说明');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));

    final saved = await repository.listExercises();
    expect(saved.single.chineseName, '自定义划船');
    expect(saved.single.bodyPart, '背');
    expect(saved.single.equipment, '哑铃');
    expect(saved.single.description, '动作说明');
    expect(tester.takeException(), isNull);
  });

  testWidgets('exercise editor updates existing exercise values', (tester) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        chineseName: '旧动作',
        bodyPart: '旧分类',
        equipment: '旧器械',
        primaryMuscles: '背部',
        description: '旧说明',
      ),
    );

    await tester.pumpWidget(_testApp(ExerciseLibraryPage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-part-旧分类')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('旧动作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('exercise-editor-name')), '新动作');
    final partChips = find.byKey(const ValueKey('exercise-editor-part-chips'));
    await tester.ensureVisible(partChips);
    await tester.tap(find.descendant(of: partChips, matching: find.text('＋')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: partChips, matching: find.byType(TextField)), '新分类');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final eqChips = find.byKey(const ValueKey('exercise-editor-equipment-chips'));
    await tester.ensureVisible(eqChips);
    await tester.tap(find.descendant(of: eqChips, matching: find.text('＋')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: eqChips, matching: find.byType(TextField)), '新器械');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('exercise-editor-description')), '新说明');
    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));

    final saved = await repository.listExercises();
    expect(saved.single.chineseName, '新动作');
    expect(saved.single.bodyPart, '新分类');
    expect(saved.single.equipment, '新器械');
    expect(saved.single.description, '新说明');
    expect(tester.takeException(), isNull);
  });

  testWidgets('built-in exercise edits in place without creating a custom copy', (tester) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        remoteId: 458,
        chineseName: '平板支撑',
        englishName: 'Plank',
        bodyPart: '核心',
        equipment: '自重',
        primaryMuscles: '核心',
        description: '中文说明',
        isCustom: false,
      ),
    );

    await tester.pumpWidget(_testApp(ExerciseLibraryPage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-part-核心')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('平板支撑').first);
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('复制为自定义动作'), findsNothing);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('exercise-editor-name'))).controller?.text,
      '平板支撑',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));

    var saved = await repository.listExercises();
    expect(saved, hasLength(1));
    expect(saved.single.remoteId, 458);
    expect(saved.single.chineseName, '平板支撑');
    expect(saved.single.isCustom, isTrue);

    await tester.tap(find.text('平板支撑').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('exercise-editor-name')), '核心支撑');
    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));

    saved = await repository.listExercises();
    expect(saved, hasLength(1));
    expect(saved.single.remoteId, 458);
    expect(saved.single.chineseName, '核心支撑');
    expect(saved.single.exerciseReference, '核心支撑');
    expect(tester.takeException(), isNull);
  });

  testWidgets('built-in exercise editor starts with localized values', (tester) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        remoteId: 458,
        chineseName: '平板支撑',
        englishName: 'Plank',
        bodyPart: '核心',
        equipment: '自重',
        primaryMuscles: '核心',
        description: '中文说明',
        isCustom: false,
      ),
    );

    await tester.pumpWidget(
      _testApp(ExerciseLibraryPage(repository: repository), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-part-核心')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plank').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('exercise-editor-name'))).controller?.text,
      'Plank',
    );
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('exercise-editor-description'))).controller?.text,
      'Support yourself on your forearms, keep your body in a straight line, '
      'and brace your core without letting your hips sag.',
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('exercise-editor-part-chips')),
        matching: find.text('Core'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('exercise-editor-equipment-chips')),
        matching: find.text('Bodyweight'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));

    final saved = await repository.listExercises();
    expect(saved, hasLength(1));
    expect(saved.single.remoteId, 458);
    expect(saved.single.chineseName, 'Plank');
    expect(saved.single.bodyPart, '核心');
    expect(saved.single.equipment, '自重');
    expect(saved.single.isCustom, isTrue);
    expect(tester.takeException(), isNull);
  });

  test('standard catalog seeding preserves user-managed built-in exercises', () async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = CustomExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        remoteId: 458,
        chineseName: '核心支撑',
        englishName: 'Core Hold',
        bodyPart: '核心',
        equipment: '自重',
        primaryMuscles: '核心',
        description: '用户改过的说明',
        isCustom: true,
      ),
    );

    await repository.ensureSeedData();

    var saved = await repository.listExercises();
    final editedBuiltIns = saved.where((exercise) => exercise.remoteId == 458).toList();
    expect(editedBuiltIns, hasLength(1));
    expect(editedBuiltIns.single.chineseName, '核心支撑');
    expect(editedBuiltIns.single.isCustom, isTrue);

    await repository.deleteExercise(editedBuiltIns.single);
    await repository.ensureSeedData();

    saved = await repository.listExercises();
    expect(saved.where((exercise) => exercise.remoteId == 458), isEmpty);
  });

  testWidgets('plan editor localizes built-in action references', (tester) async {
    final plan = LocalTrainingPlanModel(name: 'Localized plan', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: 'Core',
      actions: [LocalTrainingActionModel(name: 'built_in:plank')],
    );

    await tester.pumpWidget(
      _testApp(PlanEditPage(plan: plan), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plank'), findsOneWidget);
    expect(find.textContaining('built_in:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plan edit renders 2-column day grid on phone width', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final plan = LocalTrainingPlanModel(name: '2列测试', totalWeeks: 1, daysPerWeek: 4);
    await tester.pumpWidget(_testApp(PlanEditPage(plan: plan)));
    await tester.pumpAndSettle();

    final d1Rect = tester.getRect(find.text('D1').last);
    final d2Rect = tester.getRect(find.text('D2').last);
    expect((d1Rect.top - d2Rect.top).abs(), lessThan(8));
    expect(d2Rect.left, greaterThan(d1Rect.right));
    expect(tester.takeException(), isNull);
  });

  test('configureYoursImageCache bounds ImageCache and evictYoursImageCache clears entries', () {
    final cache = PaintingBinding.instance.imageCache;
    final prevEntries = cache.maximumSize;
    final prevBytes = cache.maximumSizeBytes;
    addTearDown(() {
      cache.maximumSize = prevEntries;
      cache.maximumSizeBytes = prevBytes;
    });

    configureYoursImageCache();
    expect(cache.maximumSize, kYoursImageCacheMaxEntries);
    expect(cache.maximumSizeBytes, kYoursImageCacheMaxBytes);

    final onePxPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/iZk9HQAAAABJRU5ErkJggg==',
    );
    final provider = MemoryImage(onePxPng);
    final stream = provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((_, _) {});
    stream.addListener(listener);
    expect(cache.liveImageCount, greaterThanOrEqualTo(1));

    evictYoursImageCache();
    expect(cache.currentSize, 0);
    expect(cache.currentSizeBytes, 0);
    expect(cache.liveImageCount, 0);
    stream.removeListener(listener);
  });

  testWidgets(
    'iOS YoursMoodField unmounts UiKitView when TickerMode is disabled or scrolled offscreen',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final tickerEnabled = ValueNotifier<bool>(true);
      addTearDown(tickerEnabled.dispose);

      await tester.pumpWidget(
        _testApp(
          ValueListenableBuilder<bool>(
            valueListenable: tickerEnabled,
            builder: (context, enabled, _) {
              return TickerMode(
                enabled: enabled,
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 360,
                        child: YoursMoodField(
                          mood: WorkoutMood.great,
                          scroll: scrollController,
                        ),
                      ),
                      const SizedBox(height: 1000),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(UiKitView), findsOneWidget);

      // Covering Home with an opaque route or switching tabs disables TickerMode.
      tickerEnabled.value = false;
      await tester.pump();
      expect(find.byType(UiKitView), findsNothing);

      // Returning to Home restores UiKitView.
      tickerEnabled.value = true;
      await tester.pump();
      expect(find.byType(UiKitView), findsOneWidget);

      // Scrolling past hero (>360) also tears down offscreen UiKitView.
      scrollController.jumpTo(420);
      await tester.pump();
      expect(find.byType(UiKitView), findsNothing);

      scrollController.jumpTo(0);
      await tester.pump();
      expect(find.byType(UiKitView), findsOneWidget);
    },
  );

  testWidgets('exercise detail thumbnail decodes via display-bounded ResizeImage', (tester) async {
    final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = _NoSeedExerciseRepository(db);
    await repository.saveExercise(
      CustomExerciseModel(
        chineseName: '带图动作',
        bodyPart: '胸',
        equipment: '哑铃',
        primaryMuscles: '胸大肌',
        description: '',
        imagePaths: ['/tmp/nonexistent-exercise-thumb.jpg'],
      ),
    );

    await tester.pumpWidget(_testApp(ExerciseLibraryPage(repository: repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exercise-part-胸')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('带图动作'));
    await tester.pumpAndSettle();

    final imageFinder = find.byWidgetPredicate(
      (w) => w is Image && w.image is ResizeImage,
    );
    expect(imageFinder, findsOneWidget);
    final resized = tester.widget<Image>(imageFinder).image as ResizeImage;
    expect(resized.policy, ResizeImagePolicy.fit);
    expect(resized.allowUpscaling, isFalse);
  });

  testWidgets('home suppresses sub-minute clockTick rebuilds during active workout', (
    tester,
  ) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    try {
      final repository = _NoSeedTrainingRepository(db);
      final plan = LocalTrainingPlanModel(name: '首页分钟节流计划', totalWeeks: 1, daysPerWeek: 1);
      plan.days['1-1'] = LocalTrainingDayModel(
        week: 1,
        day: 1,
        name: '推日',
        actions: [LocalTrainingActionModel(name: '卧推')],
      );
      await repository.savePlan(plan);
      final savedPlan = (await repository.getPlans()).single;
      final day = savedPlan.days.values.single;
      await LocalGymSessionController.instance.startOrResume(savedPlan, day);

      await tester.pumpWidget(_testApp(HomePage(repository: repository)));
      await tester.pumpAndSettle();
      expect(find.textContaining('进行中'), findsOneWidget);

      // Clear frame flag, emit a sub-minute clockTick, and verify Home schedules zero frames.
      expect(tester.binding.hasScheduledFrame, isFalse);
      LocalGymSessionController.instance.clockTick.value++;
      expect(tester.binding.hasScheduledFrame, isFalse);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      if (LocalGymSessionController.instance.isActive) {
        await LocalGymSessionController.instance.finishSessionLocal(note: 'clockTick cleanup');
      }
      await locator.reset();
      await db.close();
    }
  });
}

Widget _testApp(
  Widget home, {
  double textScale = 1,
  ThemeData? theme,
  Locale locale = const Locale('zh'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme ?? yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
    home: Builder(
      builder: (context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(body: home),
        );
      },
    ),
  );
}

class _NoSeedTrainingRepository extends LocalTrainingRepository {
  _NoSeedTrainingRepository(super.database);

  @override
  Future<void> ensureSeedData() async {}

  @override
  Stream<List<LocalTrainingPlanModel>> watchPlans({bool? archived}) {
    return Stream.fromFuture(
      getPlans().then(
        (plans) =>
            archived == null ? plans : plans.where((plan) => plan.archived == archived).toList(),
      ),
    );
  }
}

class _NoSeedExerciseRepository extends CustomExerciseRepository {
  _NoSeedExerciseRepository(super.database);

  @override
  Future<void> ensureSeedData() async {}
}
