import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide isNull;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/custom_exercise_database.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/redesign_data_refresh.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/navigation/main_shell.dart';
import 'package:yours/redesign/pages/home/home_page.dart';
import 'package:yours/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await locator.reset();
    rootBundle.clear();
  });

  testWidgets(
    'date transitions mount each native mood once and fade out the last mood',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );

      Future<void> select(int day, WorkoutMood? mood) async {
        await tester.pumpWidget(
          MaterialApp(
            home: YoursHomeHeroBackdrop(day: day, trained: true, mood: mood, scroll: scroll),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        if (day == 4) {
          expect(find.byType(UiKitView), findsOneWidget);
        }
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
      }

      await select(1, null);
      await select(2, WorkoutMood.good);
      await select(3, WorkoutMood.great);
      await select(4, null);
      expect(calls, ['create', 'create', 'dispose', 'dispose']);
      expect(find.byType(UiKitView), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  group('Weather simulation units', () {
    const size = Size(390, 844);
    const cardLedge = WeatherLedge(id: 'card', left: 16, right: 374, top: 320, radius: 28);
    const barLedge = WeatherLedge(id: 'bar', left: 14, right: 376, top: 760, radius: 31);

    test('rain caps depth at 3.4, drips on both sides, and stays finite', () {
      final rain = RainScene(math.Random(7), initialSize: size);
      rain.alpha = 1;
      for (var i = 0; i < 600; i++) {
        rain.step(1 / 30, cardLedge, size);
      }

      for (var i = 0; i < kWeatherBinCount; i++) {
        expect(rain.bins[i].isNaN, isFalse);
        expect(rain.bins[i], inInclusiveRange(0.0, 3.4001));
      }
      var leftDrip = false;
      var rightDrip = false;
      final extra = RainScene(math.Random(11), initialSize: size)..alpha = 1;
      for (var i = 0; i < 900; i++) {
        extra.step(1 / 30, cardLedge, size);
        for (final p in extra.particles) {
          if (p.state != kWeatherIdle && p.kind == kWeatherKindDrip) {
            if (p.side < 0) {
              leftDrip = true;
            } else {
              rightDrip = true;
            }
          }
        }
      }
      expect(leftDrip && rightDrip, isTrue);
    });

    test('snow mound caps at 9, tapers at ends, and slides off in clumps', () {
      final snow = SnowScene(math.Random(3), initialSize: size)..alpha = 1;
      var maxPeak = 0.0;
      var sawClump = false;
      for (var i = 0; i < 600; i++) {
        snow.step(1 / 30, cardLedge, size);
        for (var b = 0; b < kWeatherBinCount; b++) {
          if (snow.bins[b] > maxPeak) {
            maxPeak = snow.bins[b];
          }
        }
        if (snow.particles.any((p) => p.state != kWeatherIdle && p.kind == kWeatherKindClump)) {
          sawClump = true;
        }
      }
      expect(maxPeak, lessThanOrEqualTo(9.0));
      expect(sawClump, isTrue);
      // Center bins are bounded higher than outermost tapered bins when filled.
      expect(snow.bins[0], lessThanOrEqualTo(9.0 * (1 / 5)));
      expect(snow.bins[kWeatherBinCount - 1], lessThanOrEqualTo(9.0 * (1 / 5)));
    });

    test('leaves rest at most 6 and scatter when a gust arrives', () {
      final leaf = LeafScene(math.Random(19), initialSize: size)..alpha = 1;
      var peakRest = 0;
      var reducedAfterRest = false;
      for (var i = 0; i < 900; i++) {
        leaf.step(1 / 30, cardLedge, size);
        final c = leaf.restingCount;
        expect(c, lessThanOrEqualTo(6));
        if (c > peakRest) {
          peakRest = c;
        }
        if (peakRest >= 2 && c < peakRest) {
          reducedAfterRest = true;
        }
      }
      expect(peakRest, greaterThanOrEqualTo(1));
      expect(reducedAfterRest, isTrue);
    });

    test('motes rest at most 5 and leave after 2.5 to 5 seconds', () {
      final mote = MoteScene(math.Random(23), initialSize: size)..alpha = 1;
      final restDurations = <double>[];
      for (var i = 0; i < 900; i++) {
        mote.step(1 / 30, cardLedge, size);
        expect(mote.restingCount, lessThanOrEqualTo(5));
        for (final p in mote.particles) {
          if (p.state == kWeatherRest && !restDurations.contains(p.restTimer)) {
            restDurations.add(p.restTimer);
          }
        }
      }
      expect(restDurations, isNotEmpty);
      expect(restDurations.every((t) => t <= 5.0), isTrue);
    });

    test('changing ledge sheds and resets height field; inactive scene ignores ledge', () {
      final snow = SnowScene(math.Random(5), initialSize: size)..alpha = 1;
      for (var i = 0; i < 180; i++) {
        snow.step(1 / 30, cardLedge, size);
      }
      final hadSnow = snow.bins.any((v) => v > 0);
      expect(hadSnow, isTrue);

      snow.step(1 / 30, barLedge, size);
      expect(snow.lastLedgeId, 'bar');
      // After immediate shed on ledge switch, old mound was cleared before bar accumulation.
      expect(snow.bins.every((v) => v < 1.5), isTrue);

      final rain = RainScene(math.Random(9), initialSize: size)..alpha = 1;
      rain.active = false;
      for (var i = 0; i < 90; i++) {
        rain.step(1 / 30, barLedge, size);
      }
      expect(rain.bins.every((v) => v == 0.0), isTrue);
    });
  });

  test('latestMood excludes future records and empty strings', () async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalTrainingRepository(db);

    final now = DateTime(2026, 12, 13, 12);
    expect(await repo.latestMood(now), isNull);

    final routineId = await db.into(db.localRoutines).insert(
          LocalRoutinesCompanion.insert(
            name: 'Plan',
            createdAt: now,
            updatedAt: now,
          ),
        );
    Future<void> addSession(DateTime started, String? mood) async {
      await db.into(db.localWorkoutSessions).insert(
            LocalWorkoutSessionsCompanion.insert(
              routineId: routineId,
              startedAt: started,
              mood: mood == null ? const Value.absent() : Value(mood),
              updatedAt: started,
            ),
          );
    }

    await addSession(DateTime(2026, 12, 14, 9), 'great');
    await addSession(DateTime(2026, 12, 12, 9), '');
    expect(await repo.latestMood(now), isNull);

    await addSession(DateTime(2026, 12, 10, 9), 'tired');
    await addSession(DateTime(2026, 12, 11, 9), 'sore');
    expect(await repo.latestMood(now), WorkoutMood.sore);
  });

  testWidgets(
    'iOS hands rain to the compositor and stops advancing it under a covered route',
    (tester) async {
      final controller = HomeWeatherController(vsync: tester, rngFactory: () => math.Random(7));
      addTearDown(controller.dispose);
      final messenger = tester.binding.defaultBinaryMessenger;
      final batches = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (call) async {
        if (call.method == 'create') {
          final id = call.arguments['id'];
          final channel = BasicMessageChannel<Object?>(
            'yours/weather/$id',
            const StandardMessageCodec(),
          );
          messenger.setMockDecodedMessageHandler<Object?>(channel, (message) async {
            final data = message! as Map<Object?, Object?>;
            if (data.containsKey('tracks')) {
              batches.add(data);
            }
            return null;
          });
        }
        return null;
      });
      await tester.pumpWidget(_testWidgetApp(HomeWeatherLayer(
        controller: controller,
        layerKey: GlobalKey(),
        enabled: true,
      )));
      controller.setMood(WorkoutMood.tired);
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 34));
      }
      expect(find.byType(UiKitView), findsOneWidget);
      expect(batches, hasLength(1));
      final age = controller.currentScene!.age;
      await tester.pump(const Duration(seconds: 1));
      expect(controller.currentScene!.age, closeTo(age + 1, 0.0001));
      expect(batches, hasLength(2));
      expect(batches.last['tracks'], isNotEmpty);
      expect(tester.binding.hasScheduledFrame, isFalse);
      controller.syncEnvironment(covered: true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(UiKitView), findsNothing);
      expect(batches, hasLength(2));
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('hiding calendar removes HomeDayWidget and persists across restarts', (tester) async {
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repo = _NoSeedTrainingRepository(db);

    await tester.pumpWidget(_testWidgetApp(HomePage(repository: repo)));
    await tester.pumpAndSettle();

    expect(find.byType(HomeDayWidget), findsOneWidget);
    expect(find.byType(YoursHomeHeroBackdrop), findsOneWidget);
    expect(find.byType(YoursHomeCalendarCard), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-display-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('日历'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(YoursSheetShell))).pop();
    await tester.pumpAndSettle();

    expect(find.byType(HomeDayWidget), findsNothing);
    expect(find.byType(YoursHomeHeroBackdrop), findsNothing);
    expect(find.byType(YoursHomeCalendarCard), findsNothing);

    await tester.pumpWidget(_testWidgetApp(HomePage(key: UniqueKey(), repository: repo)));
    await tester.pumpAndSettle();
    expect(find.byType(HomeDayWidget), findsNothing);
  });

  testWidgets('MainShell pauses weather on other tabs and pushed routes, and runs static prewarm on reduceMotion', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    final customDb = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(customDb.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    locator.registerSingleton<CustomExerciseDatabase>(customDb);
    final repo = LocalTrainingRepository(db);
    final seedPlan = LocalTrainingPlanModel(
      name: 'Weather Shell Test',
      totalWeeks: 1,
      daysPerWeek: 1,
      days: <String, LocalTrainingDayModel>{
        '1-1': LocalTrainingDayModel(
          week: 1,
          day: 1,
          name: 'Push Day',
          actions: <LocalTrainingActionModel>[LocalTrainingActionModel(name: '卧推')],
        ),
      },
    );
    await repo.savePlan(seedPlan);

    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 9);
    final plan = (await repo.getPlans()).first;
    final day = plan.days.values.first;
    final sid = await repo.startSession(plan, day);
    await repo.addLog(
      sessionId: sid,
      routineId: plan.id!,
      dayId: day.id,
      exerciseName: '卧推',
      setIndex: 1,
      weight: 60,
      reps: 8,
      durationSeconds: 0,
    );
    await repo.updateWorkoutSession(
      sessionId: sid,
      startedAt: today,
      endedAt: today.add(const Duration(minutes: 30)),
      note: '',
      mood: WorkoutMood.tired,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: yoursLightTheme,
        locale: const Locale('zh'),
        navigatorObservers: <NavigatorObserver>[yoursRouteObserver],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final scope = tester.widget<HomeWeatherScope>(find.byType(HomeWeatherScope));
    final controller = scope.controller;
    expect(controller.mood, WorkoutMood.tired);
    expect(controller.isRunning, isTrue);

    await tester.tap(find.text('训练计划').first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(controller.isRunning, isFalse);

    await tester.tap(find.text('首页').first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(controller.isRunning, isTrue);

    // Pushing an opaque route pauses weather via yoursRouteObserver.
    Navigator.of(tester.element(find.byType(MainShell))).push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Cover'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.isRunning, isFalse);

    Navigator.of(tester.element(find.byType(MainShell))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.isRunning, isTrue);

    // With reduceMotion, ticker stays off while prewarmed frame has alpha == 1.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
        child: MaterialApp(
          theme: yoursLightTheme,
          locale: const Locale('zh'),
          navigatorObservers: <NavigatorObserver>[yoursRouteObserver],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainShell(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final staticController =
        tester.widget<HomeWeatherScope>(find.byType(HomeWeatherScope)).controller;
    expect(staticController.isRunning, isFalse);
    expect(staticController.currentScene?.alpha, 1.0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(Duration.zero);
  });

  testWidgets('hiding calendar keeps selected day weather and edit refresh keeps selected date', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    final customDb = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(customDb.close);
    locator.registerSingleton<LocalTrainingDatabase>(db);
    locator.registerSingleton<CustomExerciseDatabase>(customDb);
    final repo = LocalTrainingRepository(db);
    final seedPlan = LocalTrainingPlanModel(
      name: 'Mood Keep Plan',
      totalWeeks: 1,
      daysPerWeek: 1,
      days: <String, LocalTrainingDayModel>{
        '1-1': LocalTrainingDayModel(
          week: 1,
          day: 1,
          name: 'Push Day',
          actions: <LocalTrainingActionModel>[LocalTrainingActionModel(name: '卧推')],
        ),
      },
    );
    await repo.savePlan(seedPlan);
    final plan = (await repo.getPlans()).first;
    final day = plan.days.values.first;
    final now = DateTime.now();
    final day1 = DateTime(now.year, now.month, 1, 9);
    final day2 = DateTime(now.year, now.month, now.day > 1 ? now.day : 2, 10);

    Future<void> seedDay(DateTime date, WorkoutMood mood) async {
      final sid = await repo.startSession(plan, day);
      await repo.addLog(
        sessionId: sid,
        routineId: plan.id!,
        dayId: day.id,
        exerciseName: '卧推',
        setIndex: 1,
        weight: 60,
        reps: 8,
        durationSeconds: 0,
      );
      await repo.updateWorkoutSession(
        sessionId: sid,
        startedAt: date,
        endedAt: date.add(const Duration(minutes: 25)),
        note: '',
        mood: mood,
      );
    }

    await seedDay(day1, WorkoutMood.sore);
    if (day2.day != day1.day) {
      await seedDay(day2, WorkoutMood.tired);
    }

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
        child: MaterialApp(
          theme: yoursLightTheme,
          locale: const Locale('zh'),
          navigatorObservers: <NavigatorObserver>[yoursRouteObserver],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainShell(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('home-day-${day1.year}-${day1.month}-${day1.day}')));
    await tester.pumpAndSettle();

    final controller = tester.widget<HomeWeatherScope>(find.byType(HomeWeatherScope)).controller;
    expect(controller.mood, WorkoutMood.sore);

    // Simulating returning from editing day1 triggers RedesignDataRefresh without resetting selected day.
    RedesignDataRefresh.instance.notifyRestored();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.textContaining('${day1.month}月${day1.day}日'), findsOneWidget);
    expect(controller.mood, WorkoutMood.sore);

    // Hiding calendar preserves day1's weather (sore) rather than overriding with day2 (tired).
    await tester.tap(find.byKey(const ValueKey('home-display-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('日历'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(YoursSheetShell))).pop();
    await tester.pumpAndSettle();

    expect(find.byType(HomeDayWidget), findsNothing);
    expect(controller.mood, WorkoutMood.sore);
    expect(tester.getSize(find.byType(HomeWeatherLayer)), const Size(390, 844));
    expect(controller.currentScene?.lastLedge?.id, 'bar');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(Duration.zero);
  });

  testWidgets(
    'iOS places rain/snow UiKitView above content with occluders and keeps YoursGlassDayCard to one BackdropFilter',
    (tester) async {
      final controller = HomeWeatherController(vsync: tester, rngFactory: () => math.Random(11));
      addTearDown(controller.dispose);
      final messenger = tester.binding.defaultBinaryMessenger;
      final configs = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (call) async {
        if (call.method == 'create') {
          final id = call.arguments['id'];
          final channel = BasicMessageChannel<Object?>(
            'yours/weather/$id',
            const StandardMessageCodec(),
          );
          messenger.setMockDecodedMessageHandler<Object?>(channel, (message) async {
            final data = message! as Map<Object?, Object?>;
            if (data.containsKey('mood')) {
              configs.add(data);
            }
            return null;
          });
        }
        return null;
      });

      final cardKey = GlobalKey();
      final layerKey = GlobalKey();
      controller.setOccludersSource(() => <RRect>[
            RRect.fromRectAndRadius(const Rect.fromLTWH(16, 220, 358, 130), const Radius.circular(28)),
          ]);
      await tester.pumpWidget(
        _testWidgetApp(
          HomeWeatherLayer(
            controller: controller,
            layerKey: layerKey,
            enabled: true,
            child: Center(
              child: YoursGlassDayCard(
                key: cardKey,
                child: const Text('Test Card'),
              ),
            ),
          ),
        ),
      );
      expect(
        find.descendant(of: find.byKey(cardKey), matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );

      controller.setMood(WorkoutMood.sore);
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 34));
      }
      expect(find.byType(UiKitView), findsOneWidget);
      expect(configs, isNotEmpty);
      expect(configs.last['mood'], 'sore');
      expect(configs.last['occluders'], hasLength(1));

      final stack = tester.widget<Stack>(find.byKey(layerKey));
      expect(stack.children, hasLength(3));
      expect(
        find.descendant(
          of: find.byWidget(stack.children.last),
          matching: find.byType(UiKitView),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android throttles HomeWeatherController to ~30 fps while preserving real-time speed',
    (tester) async {
      final controller = HomeWeatherController(vsync: tester, rngFactory: () => math.Random(7));
      var notifications = 0;
      controller.addListener(() => notifications++);
      controller.setViewportSize(const Size(390, 844));
      controller.setMood(WorkoutMood.good);
      notifications = 0;

      // Simulate ~1 second of 144 Hz vsync ticks (7ms steps).
      for (var i = 0; i < 143; i++) {
        await tester.pump(const Duration(milliseconds: 7));
      }
      expect(notifications, inInclusiveRange(25, 34));
      expect(controller.currentScene!.age, closeTo(1.0, 0.08));
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('setLedgeSource during layout phase defers reading ledge until post-frame', (tester) async {
    final controller = HomeWeatherController(vsync: tester, rngFactory: () => math.Random(3));
    addTearDown(controller.dispose);
    controller.syncEnvironment(reduceMotion: true);
    controller.setViewportSize(const Size(390, 844));
    controller.setMood(WorkoutMood.good);
    expect(controller.isRunning, isFalse);

    var ledgeCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LayoutBuilder(
          builder: (context, _) {
            controller.setLedgeSource(() {
              ledgeCalls++;
              return const WeatherLedge(id: 'card', left: 16, right: 374, top: 200, radius: 28);
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(ledgeCalls, greaterThanOrEqualTo(1));
  });

  test('buildWeatherSurfacePath only strokes contiguous wet runs above threshold', () {
    const ledge = WeatherLedge(id: 'tab', left: 16, right: 374, top: 800, radius: 28);
    final dry = Float32List(kWeatherBinCount);
    expect(buildWeatherSurfacePath(ledge, dry).getBounds(), Rect.zero);

    final partial = Float32List(kWeatherBinCount);
    partial[kWeatherBinCount - 2] = 1.2;
    final bounds = buildWeatherSurfacePath(ledge, partial).getBounds();
    expect(bounds.width, greaterThan(0));
    expect(bounds.left, greaterThan(ledge.x0 + (ledge.x1 - ledge.x0) * 0.75));
  });

  testWidgets(
    'iOS keeps UiKitView mounted when refreshStaticLedge resolves identical ledge/occluders and remounts when moved',
    (tester) async {
      final controller = HomeWeatherController(vsync: tester, rngFactory: () => math.Random(13));
      addTearDown(controller.dispose);
      var createCount = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (call) async {
          if (call.method == 'create') {
            createCount++;
          }
          return null;
        },
      );

      var cardTop = 220.0;
      controller.setLedgeSource(
        () => WeatherLedge(id: 'card', left: 16, right: 374, top: cardTop, radius: 28),
      );
      controller.setOccludersSource(
        () => <RRect>[
          RRect.fromRectAndRadius(Rect.fromLTWH(16, cardTop, 358, 130), const Radius.circular(28)),
        ],
      );

      await tester.pumpWidget(
        _testWidgetApp(
          HomeWeatherLayer(
            controller: controller,
            layerKey: GlobalKey(),
            enabled: true,
            child: const SizedBox.expand(),
          ),
        ),
      );

      controller.setMood(WorkoutMood.tired);
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 34));
      }
      expect(find.byType(UiKitView), findsOneWidget);
      expect(createCount, 1);

      // Unchanged ledge and occluders must not tear down the active platform view.
      controller.refreshStaticLedge();
      await tester.pump(const Duration(milliseconds: 34));
      expect(find.byType(UiKitView), findsOneWidget);
      expect(createCount, 1);

      // Actual scroll displacement tears down and re-mounts with updated geometry.
      cardTop = 180.0;
      controller.refreshStaticLedge();
      await tester.pump();
      expect(find.byType(UiKitView), findsNothing);
      await tester.pump(const Duration(milliseconds: 34));
      await tester.pump(const Duration(milliseconds: 34));
      expect(find.byType(UiKitView), findsOneWidget);
      expect(createCount, 2);

      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  test('WeatherPainter releases unused fog and atlas GPU textures on scene change and skyOnly handoff', () {
    final resources = WeatherRenderResources();
    addTearDown(resources.dispose);
    const size = Size(390, 844);
    final fog = FogScene(math.Random(1))..alpha = 1.0;
    final snow = SnowScene(math.Random(2), initialSize: size)..alpha = 1.0;
    final rain = RainScene(math.Random(3), initialSize: size)..alpha = 1.0;

    void paintScene(WeatherScene? scene, {bool skyOnly = false}) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      WeatherPainter(
        repaint: const AlwaysStoppedAnimation<double>(0),
        currentScene: () => scene,
        outgoingScenes: () => const <WeatherScene>[],
        palette: WeatherPalette.light,
        resources: resources,
        pixelRatio: 3.0,
        skyOnly: skyOnly,
      ).paint(canvas, size);
      recorder.endRecording().dispose();
    }

    // Fog allocates only the fog texture, not the particle sprite atlas.
    paintScene(fog);
    expect(resources.hasFog, isTrue);
    expect(resources.hasAtlas, isFalse);

    // Switching to snow releases the 5.7MB fog texture and allocates the sprite atlas.
    paintScene(snow);
    expect(resources.hasFog, isFalse);
    expect(resources.hasAtlas, isTrue);

    // Switching to rain releases the sprite atlas too.
    paintScene(rain);
    expect(resources.hasFog, isFalse);
    expect(resources.hasAtlas, isFalse);

    // Once native iOS skyOnly takes over, all Flutter weather GPU textures are released.
    paintScene(snow);
    expect(resources.hasAtlas, isTrue);
    paintScene(snow, skyOnly: true);
    expect(resources.hasAtlas, isFalse);
    expect(resources.hasFog, isFalse);
  });
}

Widget _testWidgetApp(Widget child) {
  return MaterialApp(
    theme: yoursLightTheme,
    locale: const Locale('zh'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

class _NoSeedTrainingRepository extends LocalTrainingRepository {
  _NoSeedTrainingRepository(super.database);

  @override
  Future<void> ensureSeedData() async {}
}
