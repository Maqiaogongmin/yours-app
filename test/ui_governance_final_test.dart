import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/backup_diagnostics_service.dart';
import 'package:yours/redesign/data/backup_models.dart';
import 'package:yours/redesign/data/backup_preferences_store.dart';
import 'package:yours/redesign/data/custom_exercise_database.dart';
import 'package:yours/redesign/data/custom_exercise_models.dart';
import 'package:yours/redesign/data/custom_exercise_repository.dart';
import 'package:yours/redesign/data/server_sync_client.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/pages/exercises/exercise_library_page.dart';
import 'package:yours/redesign/pages/profile/profile_page.dart';
import 'package:yours/redesign/pages/profile/skills_page.dart';
import 'package:yours/theme/theme.dart';

Widget _app(Widget home, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: yoursLightTheme.copyWith(splashFactory: NoSplash.splashFactory),
    home: Scaffold(body: home),
  );
}

class _NoSeedExerciseRepository extends CustomExerciseRepository {
  _NoSeedExerciseRepository(super.database);

  @override
  Future<void> ensureSeedData() async {}
}

final class _FakePrefsStore extends BackupPreferencesStore {
  _FakePrefsStore(this.settings);
  final ServerBackupSettings settings;

  @override
  Future<ServerBackupSettings> loadServerBackupSettings() async => settings;

  @override
  Future<String> deviceId() async => 'dev-1';

  @override
  Future<int> serverEventCursor() async => 7;

  @override
  Future<String?> serverLastFailure() async => null;
}

final class _SpySyncClient extends ServerSyncClient {
  ServerBackupSettings? lastSettings;

  @override
  Future<ServerSyncStatus> checkStatus({
    required ServerBackupSettings settings,
    required int supportedProtocolVersion,
  }) async {
    lastSettings = settings;
    return ServerSyncStatus(
      available: true,
      serverVersion: '2.0.0',
      protocolVersion: 2,
      identityMode: 'localId',
      eventCount: 42,
      latestCursor: 42,
      latestBackupBytes: 1024,
      latestBackupAt: DateTime(2026, 12, 12, 10),
      message: 'ok',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await locator.reset();
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
  });

  group('YoursHoldButton', () {
    testWidgets('early release cancels with hint, sustained hold fires onComplete', (tester) async {
      var completed = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: YoursHoldButton(
              label: '删除',
              holdHint: '按住删除',
              duration: const Duration(milliseconds: 500),
              onComplete: () => completed++,
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(YoursHoldButton));
      final shortGesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 200));
      await shortGesture.up();
      await tester.pump();
      expect(completed, 0);
      expect(find.text('按住删除'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(find.text('删除'), findsOneWidget);

      final holdGesture = await tester.startGesture(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 520));
      expect(completed, 1);
      await holdGesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('pointer drag >16px cancels hold', (tester) async {
      var completed = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: YoursHoldButton(
              label: '删除',
              holdHint: '按住删除',
              duration: const Duration(milliseconds: 400),
              onComplete: () => completed++,
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(YoursHoldButton));
      final dragGesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 100));
      await dragGesture.moveBy(const Offset(24, 0));
      await tester.pump(const Duration(milliseconds: 450));
      await dragGesture.up();
      expect(completed, 0);
      await tester.pump(const Duration(milliseconds: 1700));
    });

    testWidgets('accessibleNavigation tap opens AlertDialog confirmation fallback', (tester) async {
      var completed = 0;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: _app(
            Center(
              child: YoursHoldButton(
                label: '删除',
                holdHint: '按住删除',
                duration: const Duration(milliseconds: 900),
                confirmDialogTitle: '删除动作',
                confirmDialogMessage: '确定删除？',
                confirmDialogActionLabel: '确认删除',
                onComplete: () => completed++,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(YoursHoldButton));
      await tester.pumpAndSettle();
      expect(find.text('删除动作'), findsOneWidget);
      await tester.tap(find.text('确认删除'));
      await tester.pumpAndSettle();
      expect(completed, 1);
    });
  });

  group('YoursChoiceChips', () {
    testWidgets('selects preset, unselects on repeat tap, and adds custom chip inline', (tester) async {
      String? selected = '胸';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => YoursChoiceChips(
              presets: const ['胸', '背'],
              value: selected,
              onChanged: (next) => setState(() => selected = next),
            ),
          ),
        ),
      );

      await tester.tap(find.text('胸'));
      await tester.pump();
      expect(selected, isNull);

      await tester.tap(find.text('＋'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);

      await tester.enterText(find.byType(TextField), '小腿');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(selected, '小腿');
      expect(find.text('小腿'), findsOneWidget);

      // Matching existing preset text does not duplicate
      await tester.tap(find.text('＋'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '背');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(selected, '背');
      expect(find.text('背'), findsOneWidget);
    });
  });

  group('YoursMorphSheet & YoursRestoreSheet', () {
    testWidgets('YoursMorphSheet locked prevents scrim dismiss', (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showYoursMorphSheet<void>(
                context,
                builder: (_) => const YoursMorphSheet(
                  locked: true,
                  child: SizedBox(height: 120, child: Text('locked-content')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('locked-content'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('locked-content'), findsOneWidget);
    });

    testWidgets('YoursRestoreSheet 3-stage flow locks while restoring and finishes on done', (tester) async {
      final tmpDir = Directory.systemTemp.createTempSync('yours_restore_test_');
      addTearDown(() => tmpDir.deleteSync(recursive: true));
      final backupFile = File('${tmpDir.path}/yours-backup.zip')..writeAsBytesSync([1, 2, 3]);
      final safetyFile = File('${tmpDir.path}/safety.zip')..writeAsBytesSync([4, 5, 6]);
      final restoreCompleter = Completer<RestoreResult>();

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showYoursMorphSheet<bool>(
                context,
                builder: (_) => YoursRestoreSheet(
                  iCloudStatus: const ICloudDriveStatus(
                    available: false,
                    state: 'signedOut',
                    message: 'signedOut',
                  ),
                  onPickFile: () async => backupFile,
                  onPickICloud: () async => null,
                  onRestoreFile: (_, {bool fromICloud = false}) => restoreCompleter.future,
                ),
              ),
              child: const Text('open-restore'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open-restore'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('restore-stage-source')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('restore-source-file')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('restore-stage-confirm')), findsOneWidget);

      final holdCenter = tester.getCenter(find.byKey(const ValueKey('restore-hold-confirm')));
      final hold = await tester.startGesture(holdCenter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1350));
      await hold.up();
      await tester.pump();
      expect(find.text('正在恢复…'), findsOneWidget);

      // Scrim tap while locked does not dismiss
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(find.text('正在恢复…'), findsOneWidget);

      restoreCompleter.complete(
        RestoreResult(source: backupFile, safetyBackup: safetyFile, restoredFileCount: 3),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('restore-stage-done')), findsOneWidget);
      expect(find.textContaining('safety.zip'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('restore-done-ok')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('restore-stage-done')), findsNothing);
    });
  });

  group('ExerciseLibrary grouping & sheet flows', () {
    test('groupExercisesByPart orders fixed parts, alphabetical custom parts, and uncategorized last', () {
      final items = [
        CustomExerciseModel(chineseName: 'NoPart', bodyPart: '', equipment: '', primaryMuscles: '', description: ''),
        CustomExerciseModel(chineseName: 'Zulu', bodyPart: 'Z区', equipment: '', primaryMuscles: '', description: ''),
        CustomExerciseModel(chineseName: 'Alpha', bodyPart: 'A区', equipment: '', primaryMuscles: '', description: ''),
        CustomExerciseModel(chineseName: 'Bench', bodyPart: '胸', equipment: '杠铃', primaryMuscles: '', description: ''),
        CustomExerciseModel(chineseName: 'Squat', bodyPart: '腿', equipment: '杠铃', primaryMuscles: '', description: ''),
      ];

      final groups = groupExercisesByPart(items, '');
      expect(groups.map((g) => g.partKey).toList(), ['胸', '腿', 'A区', 'Z区', '']);

      final emptyUncat = groupExercisesByPart(items.sublist(1), '');
      expect(emptyUncat.any((g) => g.partKey.isEmpty), isFalse);
    });

    testWidgets('creates exercise via inline search row, expands and edits in-place, hold deletes', (tester) async {
      final db = CustomExerciseDatabase.inMemory(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = _NoSeedExerciseRepository(db);
      await repository.saveExercise(
        CustomExerciseModel(
          chineseName: '卧推',
          bodyPart: '胸',
          equipment: '杠铃',
          primaryMuscles: '',
          description: '',
        ),
      );

      await tester.pumpWidget(_app(ExerciseLibraryPage(repository: repository)));
      await tester.pumpAndSettle();

      // Accordion: chest starts collapsed
      expect(find.text('卧推'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('exercise-part-胸')));
      await tester.pumpAndSettle();
      expect(find.text('卧推'), findsOneWidget);

      // Search & quick create
      final searchField = find.descendant(
        of: find.byKey(const ValueKey('exercise-search')),
        matching: find.byType(TextField),
      );
      await tester.enterText(searchField, '保加利亚蹲');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('exercise-quick-create')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('腿'));
      await tester.tap(find.text('腿'));
      await tester.ensureVisible(find.text('哑铃'));
      await tester.tap(find.text('哑铃'));
      await tester.ensureVisible(find.byKey(const ValueKey('exercise-editor-save')));
      await tester.tap(find.byKey(const ValueKey('exercise-editor-save')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1500));

      // Auto expanded leg group with new item
      expect(find.text('保加利亚蹲'), findsOneWidget);

      // Tap to open view mode, hold delete for 900ms
      await tester.tap(find.text('保加利亚蹲'));
      await tester.pumpAndSettle();
      final delCenter = tester.getCenter(find.byKey(const ValueKey('exercise-detail-delete')));
      final delHold = await tester.startGesture(delCenter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 950));
      await delHold.up();
      await tester.pumpAndSettle();

      expect(find.text('保加利亚蹲'), findsNothing);
    });
  });

  group('BackupDiagnosticsService override', () {
    test('tests unsaved draft settings without reading stored preferences', () async {
      final store = _FakePrefsStore(
        const ServerBackupSettings(baseUrl: 'https://saved.example.com', apiToken: 'saved-tok'),
      );
      final client = _SpySyncClient();
      final diag = BackupDiagnosticsService(
        preferences: store,
        serverClient: client,
        supportedServerProtocolVersion: 2,
      );

      const draft = ServerBackupSettings(
        baseUrl: 'https://draft.example.com',
        apiToken: 'draft-secret-xyz',
      );
      final status = await diag.checkServerSyncStatus(override: draft);
      expect(status.eventCount, 42);
      expect(client.lastSettings?.baseUrl, 'https://draft.example.com');
      expect(client.lastSettings?.apiToken, 'draft-secret-xyz');

      final report = await diag.serverDiagnosticsText(override: draft);
      expect(report, contains('baseUrl: https://draft.example.com'));
      expect(report, contains('apiKeyConfigured: true'));
      expect(report, isNot(contains('draft-secret-xyz')));
    });
  });

  group('YoursSkillsPage', () {
    testWidgets('tracks next step, persists link copy, updates prompt presets, copies full command', (tester) async {
      final clipboardLog = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<dynamic, dynamic>;
          clipboardLog.add(args['text'] as String);
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final snapshot = ValueNotifier<YoursDataManagementSnapshot>(
        const YoursDataManagementSnapshot(),
      );
      addTearDown(snapshot.dispose);

      await tester.pumpWidget(
        _app(
          YoursSkillsPage(
            snapshotListenable: snapshot,
            onExportVault: () async {
              snapshot.value = YoursDataManagementSnapshot(
                latestVaultExportedAt: DateTime(2026, 12, 12, 10),
                vaultOutcome: const DataActionOutcome('ok', id: 1),
              );
            },
            onImportVaultInbox: () async {
              snapshot.value = YoursDataManagementSnapshot(
                latestVaultExportedAt: DateTime(2026, 12, 12, 10),
                vaultOutcome: const DataActionOutcome('导入了 1 个计划', id: 2),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Copy link
      await tester.scrollUntilVisible(
        find.text('复制链接'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('复制链接'));
      await tester.pump();
      expect(clipboardLog.last, 'https://github.com/Maqiaogongmin/YoursVault/tree/main/skills');
      expect(find.text('链接已复制'), findsOneWidget);

      // Step 2: Export Vault
      final exportBtn = find
          .descendant(
            of: find.byKey(const ValueKey('skills-step-2')),
            matching: find.text('导出'),
          )
          .last;
      await tester.ensureVisible(exportBtn);
      await tester.pumpAndSettle();
      await tester.tap(exportBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('导出'), findsWidgets);

      // Step 3: Select preset & copy prompt
      await tester.ensureVisible(find.byKey(const ValueKey('skills-preset-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('skills-preset-2')));
      await tester.pump();
      await tester.ensureVisible(find.text('复制'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('复制'));
      await tester.pump();
      expect(
        clipboardLog.last,
        r'用 $yours-agent 处理我的 Yours Vault。看看我近三个月的杠铃卧推是不是停滞了，下个月怎么调。',
      );

      // Step 4: Import inbox
      final importBtn = find
          .descendant(
            of: find.byKey(const ValueKey('skills-step-4')),
            matching: find.text('导入'),
          )
          .last;
      await tester.ensureVisible(importBtn);
      await tester.pumpAndSettle();
      await tester.tap(importBtn);
      await tester.pumpAndSettle();
      expect(find.text('导入了 1 个计划'), findsOneWidget);

      // Advance flash timers cleanly
      await tester.pump(const Duration(milliseconds: 1600));
    });
  });
}
