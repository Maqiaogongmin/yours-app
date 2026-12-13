import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/custom_exercise_database.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/navigation/main_shell.dart';
import 'package:yours/redesign/pages/exercises/exercise_library_page.dart';
import 'package:yours/redesign/pages/home/home_page.dart';
import 'package:yours/redesign/pages/plan/plan_page.dart';
import 'package:yours/redesign/pages/profile/profile_page.dart';
import 'package:yours/redesign/pages/profile/profile_volume_prefs.dart';
import 'package:yours/theme/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await locator.reset();
    SharedPreferences.setMockInitialValues({});
    final previousPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = previousPlatform);
    rootBundle.clear();
  });

  group('GlassTabs', () {
    Widget buildTabs({
      required int selected,
      required ValueChanged<int> onChanged,
      bool disableAnimations = false,
      double width = 238,
    }) {
      return MaterialApp(
        theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: GlassTabs(
                  key: const ValueKey('test-glass-tabs'),
                  count: 4,
                  selected: selected,
                  onChanged: onChanged,
                  segmentWidth: 58,
                  padding: 3,
                  semanticLabels: const ['日', '周', '月', '年'],
                  itemBuilder: (context, i, color, _) => Center(
                    child: Text(['日', '周', '月', '年'][i], style: TextStyle(color: color)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('tapping segment selects it and calls onChanged once', (tester) async {
      final calls = <int>[];
      var selected = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTabs(
              selected: selected,
              onChanged: (v) {
                calls.add(v);
                setState(() => selected = v);
              },
            );
          },
        ),
      );

      final rect = tester.getRect(find.byKey(const ValueKey('test-glass-tabs')));
      // Segment 3 (index 2, '月') center around 3 + 58 * 2.5 = 148
      await tester.tapAt(Offset(rect.left + 148, rect.center.dy));
      await tester.pumpAndSettle();

      expect(calls, [2]);
    });

    testWidgets('dragging does not call onChanged mid-drag and commits on release', (tester) async {
      final calls = <int>[];
      var selected = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTabs(
              selected: selected,
              onChanged: (v) {
                calls.add(v);
                setState(() => selected = v);
              },
            );
          },
        ),
      );

      final rect = tester.getRect(find.byKey(const ValueKey('test-glass-tabs')));
      final gesture = await tester.startGesture(Offset(rect.left + 32, rect.center.dy));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(174, 0)); // move from seg 0 to seg 3
      await tester.pump(const Duration(milliseconds: 32));
      expect(calls, isEmpty);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(calls, [3]);
    });

    testWidgets('fast fling carries forward past slow stop point and over-drag rubber-bands cleanly', (tester) async {
      final calls = <int>[];
      var selected = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTabs(
              selected: selected,
              onChanged: (v) {
                calls.add(v);
                setState(() => selected = v);
              },
            );
          },
        ),
      );

      // Fling from left side toward right
      await tester.fling(
        find.byKey(const ValueKey('test-glass-tabs')),
        const Offset(110, 0),
        1400,
      );
      await tester.pumpAndSettle();
      expect(calls, isNotEmpty);
      expect(calls.last, greaterThanOrEqualTo(2));

      // Over-drag past right boundary rubber-bands back to last index (3)
      await tester.dragFrom(
        tester.getCenter(find.byKey(const ValueKey('test-glass-tabs'))),
        const Offset(260, 0),
      );
      await tester.pumpAndSettle();
      expect(selected, 3);
    });

    testWidgets('external selected change updates lens and disableAnimations jumps without running spring', (tester) async {
      var selected = 0;
      late StateSetter updateHost;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            updateHost = setState;
            return buildTabs(
              selected: selected,
              disableAnimations: true,
              onChanged: (v) => selected = v,
            );
          },
        ),
      );

      updateHost(() => selected = 2);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keyboard ArrowRight and ArrowLeft switch selection', (tester) async {
      final calls = <int>[];
      var selected = 1;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTabs(
              selected: selected,
              onChanged: (v) {
                calls.add(v);
                setState(() => selected = v);
              },
            );
          },
        ),
      );

      final focusFinder = find
          .descendant(
            of: find.byKey(const ValueKey('test-glass-tabs')),
            matching: find.byType(Focus),
          )
          .first;
      tester.widget<Focus>(focusFinder).focusNode?.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(calls.last, 2);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(calls.last, 1);
    });
  });

  group('YoursRollingNumber', () {
    testWidgets('keeps right-to-left drum keys stable across digit count changes and exposes semantics', (tester) async {
      var value = 960;
      late StateSetter updateHost;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                updateHost = setState;
                return YoursRollingNumber(
                  value: value,
                  style: const TextStyle(fontSize: 32),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final d0Before = tester.state(find.byKey(const ValueKey('d0')));
      final d2Before = tester.state(find.byKey(const ValueKey('d2')));
      expect(find.bySemanticsLabel('960'), findsOneWidget);

      updateHost(() => value = 5600);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.state(find.byKey(const ValueKey('d0'))), same(d0Before));
      expect(tester.state(find.byKey(const ValueKey('d2'))), same(d2Before));
      expect(find.byKey(const ValueKey('s3')), findsOneWidget);
      expect(find.byKey(const ValueKey('d4')), findsOneWidget);
      expect(find.bySemanticsLabel('5,600'), findsOneWidget);
    });
  });

  group('ProfilePage and MainShell integration', () {
    testWidgets('ProfilePage persists selected VolumeRange and does not render AccountCard', (tester) async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
        profileVolumeRangePrefKey: VolumeRange.year.name,
      });
      final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
      locator.registerSingleton<LocalTrainingDatabase>(db);
      addTearDown(db.close);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
          home: const Scaffold(body: ProfilePage()),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('profile-account-card')), findsNothing);
      final glassTabs = tester.widget<GlassTabs>(find.byKey(const ValueKey('profile-volume-tabs')));
      expect(glassTabs.selected, VolumeRange.year.index);

      // Select '月' (index 2) and check preference persists
      final rect = tester.getRect(find.byKey(const ValueKey('profile-volume-tabs')));
      await tester.tapAt(Offset(rect.left + 148, rect.center.dy));
      await tester.pumpAndSettle();
      expect(await loadProfileVolumeRange(), VolumeRange.month);
    });

    testWidgets('MainShell preserves IndexedStack state and queries Profile only when tab is selected', (tester) async {
      final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
      final exerciseDb = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
      locator.registerSingleton<LocalTrainingDatabase>(db);
      locator.registerSingleton<CustomExerciseDatabase>(exerciseDb);
      addTearDown(db.close);
      addTearDown(exerciseDb.close);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
          home: const MainShell(),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();

      // Before visiting Profile tab, volume card has not been revealed yet
      expect(find.byKey(const ValueKey('profile-volume-tabs')), findsNothing);

      // Tap the 4th tab ('我的') inside the floating bar
      final navFinder = find.bySemanticsLabel('我的');
      expect(navFinder, findsOneWidget);
      await tester.tap(navFinder);
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator, skipOffstage: false).evaluate().isEmpty) {
          break;
        }
      }
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('profile-companion-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('profile-volume-tabs')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('MainShell preserves all 4 tab States across tab switches without showing loading spinners', (tester) async {
      final db = LocalTrainingDatabase.inMemory(NativeDatabase.memory());
      final exerciseDb = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
      locator.registerSingleton<LocalTrainingDatabase>(db);
      locator.registerSingleton<CustomExerciseDatabase>(exerciseDb);
      addTearDown(db.close);
      addTearDown(exerciseDb.close);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
          home: const MainShell(),
        ),
      );
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator, skipOffstage: false).evaluate().isEmpty) {
          break;
        }
      }
      await tester.pumpAndSettle();

      final homeState = tester.state(find.byType(HomePage, skipOffstage: false));
      final planState = tester.state(find.byType(PlanPage, skipOffstage: false));
      final exerciseState = tester.state(find.byType(ExerciseLibraryPage, skipOffstage: false));
      final profileState = tester.state(find.byType(ProfilePage, skipOffstage: false));

      Future<void> switchToAndAssertPreserved(String label) async {
        await tester.tap(find.bySemanticsLabel(label));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.pump(const Duration(milliseconds: 80));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(tester.state(find.byType(HomePage, skipOffstage: false)), same(homeState));
        expect(tester.state(find.byType(PlanPage, skipOffstage: false)), same(planState));
        expect(tester.state(find.byType(ExerciseLibraryPage, skipOffstage: false)), same(exerciseState));
        expect(tester.state(find.byType(ProfilePage, skipOffstage: false)), same(profileState));
      }

      await switchToAndAssertPreserved('训练计划');
      await switchToAndAssertPreserved('动作库');
      await switchToAndAssertPreserved('我的');
      await switchToAndAssertPreserved('首页');

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });
}
