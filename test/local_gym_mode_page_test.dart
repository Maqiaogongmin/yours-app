import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/design_system/yours_workout_deck.dart';
import 'package:yours/redesign/design_system/yours_workout_scrubber.dart';
import 'package:yours/redesign/pages/plan/local_gym_mode_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_session_controller.dart';
import 'package:yours/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildApp(Widget child, {EdgeInsets viewInsets = EdgeInsets.zero}) {
    return MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          viewInsets: viewInsets,
        ),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'iOS snapshots empty backs without shifting the card or freezing the front',
    (tester) async {
      const cardKey = ValueKey('card');
      Future<void> show(double d, {required bool live, EdgeInsets? insets}) async {
        await tester.pumpWidget(buildApp(Center(
          child: SizedBox(
            width: 300,
            height: 360,
            child: YoursWorkoutDeckCardShell(
              live: live,
              interactive: live,
              backInsets: insets,
              pose: poseFor(d, const Size(300, 360)),
              child: YoursGlassSurface(key: cardKey, live: live, child: const SizedBox.expand()),
            ),
          ),
        )));
        expect(find.byType(ImageFiltered), findsOneWidget);
        expect(find.byType(BackdropFilter), live ? findsOneWidget : findsNothing);
      }

      await show(1.5, live: false);
      final original = tester.getRect(find.byKey(cardKey));
      expect(find.byType(SnapshotWidget), findsNothing);
      final shadow = YoursGlassSurface.cardShadowInsets(tester.element(find.byKey(cardKey)));
      await show(1.5, live: false, insets: shadow);
      expect(find.byType(SnapshotWidget), findsOneWidget);
      expect(tester.getRect(find.byKey(cardKey)), original);
      await show(3, live: false, insets: EdgeInsets.zero);
      expect(find.byType(SnapshotWidget), findsOneWidget);
      await show(0.6, live: true);
      expect(find.byType(SnapshotWidget), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('projected cards blur the scene outside the transform and keep controls live', (
    tester,
  ) async {
    var taps = 0;
    Widget card(double d, {bool back = false}) => buildApp(
      WorkoutDeckLayers(
        child: Center(
          child: SizedBox(
            width: 300,
            height: 360,
            child: YoursWorkoutDeckCardShell(
              live: !back,
              interactive: !back,
              pose: poseFor(d, const Size(300, 360)),
              child: YoursGlassSurface(
                live: !back,
                empty: back,
                child: Center(
                  child: YoursGlassChipButton(
                    semanticLabel: 'add',
                    onTap: () => taps++,
                    child: const Text('+'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(card(2, back: true));
    expect(find.text('+'), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    await tester.pumpWidget(card(1, back: true));
    await tester.pumpWidget(card(-0.44));
    final blur = find.byType(BackdropFilter);
    expect(blur, findsOneWidget);
    expect(find.ancestor(of: blur, matching: find.byType(ClipPath)), findsOneWidget);
    expect(find.descendant(of: blur, matching: find.byType(YoursGlassSurface)), findsNothing);
    await tester.pumpWidget(card(0));
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  Future<({LocalTrainingDatabase db, LocalTrainingPlanModel plan, LocalTrainingDayModel day})>
  seedWorkout({int restSeconds = 90}) async {
    await locator.reset();
    final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
    locator.registerSingleton<LocalTrainingDatabase>(db);
    final repo = LocalTrainingRepository(db);
    final plan = LocalTrainingPlanModel(name: '交互验收计划', totalWeeks: 1, daysPerWeek: 1);
    plan.days['1-1'] = LocalTrainingDayModel(
      week: 1,
      day: 1,
      name: '推日 A',
      actions: [
        LocalTrainingActionModel(
          name: '杠铃卧推',
          targetSets: 3,
          targetReps: 8,
          targetWeight: 60,
          targetRestSeconds: restSeconds,
        ),
        LocalTrainingActionModel(
          name: '绳索夹胸',
          targetSets: 2,
          targetReps: 12,
          targetWeight: 15,
          targetRestSeconds: restSeconds,
        ),
      ],
    );
    await repo.savePlan(plan);
    final savedPlan = (await repo.getPlans()).single;
    final day = savedPlan.days.values.single;
    await LocalGymSessionController.instance.startOrResume(savedPlan, day);
    return (db: db, plan: savedPlan, day: day);
  }

  Future<void> cleanUpWorkout(WidgetTester tester, LocalTrainingDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    if (LocalGymSessionController.instance.isActive) {
      await LocalGymSessionController.instance.finishSessionLocal(
        note: 'test cleanup',
      );
    }
    await locator.reset();
    await db.close();
  }

  testWidgets('stepper buttons and direct typing both update controller and persist draft', (
    tester,
  ) async {
    final seeded = await seedWorkout(restSeconds: 0);
    try {
      await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('gym-weight-plus')));
      await tester.pump();
      final weightCtrl = tester
          .widget<TextField>(find.byKey(const ValueKey('gym-weight-input')))
          .controller!;
      expect(weightCtrl.text, '62.5');

      await tester.tap(find.byKey(const ValueKey('gym-weight-minus')));
      await tester.pump();
      expect(weightCtrl.text, '60');

      await tester.enterText(find.byKey(const ValueKey('gym-weight-input')), '67.5');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      final drafts = await seeded.db.select(seeded.db.localWorkoutSetDrafts).get();
      expect(drafts.single.weightText, '67.5');
    } finally {
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  Future<void> pumpSpringSettle(WidgetTester tester, {int steps = 16}) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  testWidgets('scrubber pulses only when the expected segment is visible', (tester) async {
    final position = ValueNotifier<double>(0);
    addTearDown(position.dispose);
    Widget track(int count) => buildApp(Center(
      child: SizedBox(
        width: 440,
        child: YoursWorkoutScrubber(
          positionListenable: position,
          positionValue: () => position.value,
          setsPerExercise: [count],
          exerciseLabels: const ['卧推'],
          activeExerciseIndex: 0,
          segmentStateAt: (i) =>
              i == 0 ? ScrubberSegmentState.expected : ScrubberSegmentState.pending,
          statusColorAt: (_) => Colors.orange,
          restProgressFraction: () => 0,
          tooltipTextBuilder: (i) => '$i',
          semanticLabel: '组',
          semanticValueBuilder: (i) => '$i',
          onScrubDrag: (_) {},
          onScrubCommit: (_) {},
          onStepSemantic: (_) {},
        ),
      ),
    ));

    await tester.pumpWidget(track(20));
    await pumpSpringSettle(tester);
    expect(tester.binding.hasScheduledFrame, isFalse);
    position.value = 1;
    await pumpSpringSettle(tester);
    expect(tester.binding.hasScheduledFrame, isTrue);
    position.value = 0;
    await pumpSpringSettle(tester);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(track(5));
    await pumpSpringSettle(tester);
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('horizontal fling flips card while short drag snaps back', (tester) async {
    final seeded = await seedWorkout(restSeconds: 0);
    try {
      await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
      await tester.pump();
      await tester.pump();

      expect(LocalGymSessionController.instance.flatIndex, 0);

      // Short drag < half card width -> snaps back to set 0.
      await tester.drag(find.byKey(const ValueKey('gym-card-stage')), const Offset(-60, 0));
      await pumpSpringSettle(tester);
      expect(LocalGymSessionController.instance.flatIndex, 0);

      // Fast horizontal fling -> flips to set 1.
      await tester.fling(
        find.byKey(const ValueKey('gym-card-stage')),
        const Offset(-260, 0),
        1000,
      );
      await pumpSpringSettle(tester);
      expect(LocalGymSessionController.instance.flatIndex, 1);
      final viewport = find.descendant(
        of: find.byType(LocalGymModePage),
        matching: find.ancestor(
          of: find.byKey(const ValueKey('gym-card-stage')),
          matching: find.byType(ClipRect),
        ),
      );
      expect(tester.getRect(viewport.first), tester.getRect(find.byType(LocalGymModePage)));
    } finally {
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  testWidgets('scrubber semantic onIncrease advances flatIndex', (tester) async {
    final seeded = await seedWorkout(restSeconds: 0);
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
      await tester.pump();
      await tester.pump();

      final scrubberNode = find.semantics.byLabel('组别进度滑块');
      expect(scrubberNode, findsOneWidget);
      tester.semantics.increase(scrubberNode);
      await pumpSpringSettle(tester);
      expect(LocalGymSessionController.instance.flatIndex, 1);
    } finally {
      handle.dispose();
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  testWidgets('upcoming set saves directly in one tap and omits bottom hint bar', (tester) async {
    final seeded = await seedWorkout(restSeconds: 0);
    try {
      await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
      await tester.pump();
      await tester.pump();

      await tester.fling(
        find.byKey(const ValueKey('gym-card-stage')),
        const Offset(-260, 0),
        1000,
      );
      await pumpSpringSettle(tester);
      expect(LocalGymSessionController.instance.flatIndex, 1);
      expect(find.text('完成第 2 组'), findsOneWidget);
      expect(find.byKey(const ValueKey('gym-hint-jump')), findsNothing);
      expect(find.textContaining('回到该做的'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('gym-primary-button')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await pumpSpringSettle(tester);
      expect(await seeded.db.select(seeded.db.localWorkoutLogs).get(), hasLength(1));
    } finally {
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  testWidgets('rest frost overlay and control bar adjust and skip rest', (tester) async {
    final seeded = await seedWorkout(restSeconds: 90);
    try {
      await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('gym-primary-button')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(milliseconds: 800));
      await pumpSpringSettle(tester);

      expect(LocalGymSessionController.instance.isResting, isTrue);
      expect(find.byKey(const ValueKey('gym-rest-skip')), findsOneWidget);

      final session = LocalGymSessionController.instance;
      final scrubber = tester.widget<YoursWorkoutScrubber>(find.byType(YoursWorkoutScrubber));
      final tick = session.clockTick.value;
      await tester.pump(const Duration(seconds: 1));
      expect(session.clockTick.value, tick + 1);
      expect(tester.widget<YoursWorkoutScrubber>(find.byType(YoursWorkoutScrubber)), same(scrubber));

      await tester.tap(find.byKey(const ValueKey('gym-rest-plus-15')));
      await tester.pump();
      expect(LocalGymSessionController.instance.restPlannedSeconds, 105);

      await tester.tap(find.byKey(const ValueKey('gym-rest-skip')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump(const Duration(milliseconds: 650));

      expect(LocalGymSessionController.instance.isResting, isFalse);
      expect(find.byKey(const ValueKey('gym-rest-skip')), findsNothing);
    } finally {
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  testWidgets('compact screen with soft keyboard open does not overflow', (tester) async {
    final seeded = await seedWorkout(restSeconds: 0);
    try {
      await tester.pumpWidget(
        buildApp(
          LocalGymModePage(plan: seeded.plan, day: seeded.day),
          viewInsets: const EdgeInsets.only(bottom: 300),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
    } finally {
      await cleanUpWorkout(tester, seeded.db);
    }
  });

  testWidgets(
    'iOS stationary workout mode schedules zero idle frames, skips rear card bodies, and isolates 1Hz clock repaints',
    (tester) async {
      final seeded = await seedWorkout(restSeconds: 90);
      try {
        await tester.pumpWidget(buildApp(LocalGymModePage(plan: seeded.plan, day: seeded.day)));
        await tester.pump();
        await pumpSpringSettle(tester);

        // Stationary on iOS uses native scrubber pulse and schedules zero Flutter frames.
        expect(tester.binding.hasScheduledFrame, isFalse);

        // Only the front card mounts interactive steppers & rest overlay; empty rear cards skip them.
        expect(find.byType(YoursWorkoutStepperField), findsNWidgets(2));
        expect(find.byType(YoursRestLayers), findsOneWidget);
        expect(find.byType(SnapshotWidget), findsNWidgets(3));

        // Elapsed clock and workout scene sit in separate RepaintBoundaries so 1Hz ticks
        // do not dirty the root YoursWorkoutScene or front glass card.
        RenderRepaintBoundary nearestBoundary(Finder finder) {
          RenderObject? node = tester.renderObject(finder);
          while (node != null && node is! RenderRepaintBoundary) {
            node = node.parent;
          }
          return node! as RenderRepaintBoundary;
        }

        final sceneBoundary =
            tester.renderObject(find.byType(YoursWorkoutScene)) as RenderRepaintBoundary;
        final clockBoundary = nearestBoundary(find.byKey(const ValueKey('gym-elapsed-clock')));
        final frontCardBoundary = nearestBoundary(find.byType(YoursWorkoutStepperField).first);
        expect(clockBoundary, isNot(same(sceneBoundary)));
        expect(clockBoundary, isNot(same(frontCardBoundary)));

        final session = LocalGymSessionController.instance;
        final tick = session.clockTick.value;
        await tester.pump(const Duration(seconds: 1));
        expect(session.clockTick.value, tick + 1);
        expect(tester.binding.hasScheduledFrame, isFalse);
      } finally {
        await cleanUpWorkout(tester, seeded.db);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'back-card snapshot reuses cached raster across sub-bucket depth changes and disposes on live transition',
    (tester) async {
      var paints = 0;
      Widget buildCard(double d, {required bool live}) {
        return buildApp(
          Center(
            child: SizedBox(
              width: 300,
              height: 360,
              child: Builder(
                builder: (context) => YoursWorkoutDeckCardShell(
                  live: live,
                  interactive: live,
                  backInsets: live ? null : YoursGlassSurface.cardShadowInsets(context),
                  pose: poseFor(d, const Size(300, 360)),
                  child: CustomPaint(
                    painter: _CountingPainter(() => paints++),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      // Initial back-card capture at d = 1.40 (blurSigma = 1.26 -> qSigma = 1.25, qDim = 0.20).
      await tester.pumpWidget(buildCard(1.40, live: false));
      expect(find.byType(SnapshotWidget), findsOneWidget);
      expect(paints, 1);

      // Sub-bucket micro-drag (d = 1.42 -> qSigma = 1.25, qDim = 0.20) reuses cached ui.Image!
      await tester.pumpWidget(buildCard(1.42, live: false));
      expect(paints, 1);

      // Crossing quantized depth step (d = 2.0 -> qSigma = 1.75, qDim = 0.30) recaptures once.
      await tester.pumpWidget(buildCard(2.0, live: false));
      expect(paints, 2);

      // Transitioning to live front card unmounts SnapshotWidget cleanly.
      await tester.pumpWidget(buildCard(0.0, live: true));
      expect(find.byType(SnapshotWidget), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('TickerMode(enabled: false) pauses scrubber pulse and rest frost wave tickers', (
    tester,
  ) async {
    final position = ValueNotifier<double>(0);
    addTearDown(position.dispose);

    await tester.pumpWidget(
      buildApp(
        TickerMode(
          enabled: false,
          child: Column(
            children: [
              YoursWorkoutScrubber(
                positionListenable: position,
                positionValue: () => position.value,
                setsPerExercise: const [4],
                exerciseLabels: const ['卧推'],
                activeExerciseIndex: 0,
                segmentStateAt: (i) =>
                    i == 0 ? ScrubberSegmentState.expected : ScrubberSegmentState.pending,
                statusColorAt: (_) => Colors.orange,
                restProgressFraction: () => 0.5,
                tooltipTextBuilder: (i) => '$i',
                semanticLabel: '组',
                semanticValueBuilder: (i) => '$i',
                onScrubDrag: (_) {},
                onScrubCommit: (_) {},
                onStepSemantic: (_) {},
              ),
              SizedBox(
                width: 300,
                height: 200,
                child: YoursWorkoutRestFrostOverlay(
                  active: true,
                  isFront: true,
                  durationSeconds: 90,
                  remainingFraction: () => 0.75,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}

class _CountingPainter extends CustomPainter {
  _CountingPainter(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) {
    onPaint();
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x22FFFFFF));
  }

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}
