import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/theme/theme.dart';

void main() {
  testWidgets('YoursMoodPicker throws burst particles on tap and cleans up cleanly', (
    tester,
  ) async {
    WorkoutMood? selected;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: yoursLightTheme,
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: YoursMoodPicker(
                    value: selected,
                    onChanged: (next) => setState(() => selected = next),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    // Tap first mood -> selects it and spawns throw burst (5 staggered particles)
    await tester.tap(find.byKey(const ValueKey<String>('mood-picker-great')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(selected, WorkoutMood.great);
    expect(find.byType(Positioned), findsAtLeastNWidgets(2));

    // Wait for all staggered particles (up to 1s delay + 1.8s duration) to exit cleanly
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Quick tap again on selected mood toggles off to null
    await tester.tap(find.byKey(const ValueKey<String>('mood-picker-great')));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('YoursMoodPicker press-and-hold spawns repeated bursts without deselecting', (
    tester,
  ) async {
    WorkoutMood? selected = WorkoutMood.good;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: yoursLightTheme,
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: YoursMoodPicker(
                  value: selected,
                  onChanged: (next) => setState(() => selected = next),
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final target = find.byKey(const ValueKey<String>('mood-picker-good'));
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 650));
    await gesture.up();
    expect(selected, WorkoutMood.good);
    expect(find.byType(Positioned), findsAtLeastNWidgets(2));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('YoursMoodPicker skips throw particles when disableAnimations is true', (
    tester,
  ) async {
    WorkoutMood? selected;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: yoursLightTheme,
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: YoursMoodPicker(
                value: selected,
                onChanged: (next) => selected = next,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('mood-picker-meh')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(selected, WorkoutMood.meh);
    expect(find.byType(Positioned), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
