part of '../profile_page.dart';

extension _ProfilePageSettingsActions on _ProfilePageActions {
  void showAboutYoursSheet() {
    showYoursMorphSheet<void>(
      state.context,
      builder: (_) => ValueListenableBuilder<AppUpdateState>(
        valueListenable: state._appUpdateService.state,
        builder: (context, updateState, _) => YoursAboutSheet(
          officialWebsiteUrl: _officialWebsiteUrl,
          privacyPolicyUrl: _privacyPolicyUrl,
          githubRepositoryUrl: _githubRepositoryUrl,
          showUpdateCheck: state._appUpdateService.supportsUpdateCheck,
          updateState: updateState,
          onCheckUpdate: _checkForUpdatesManually,
          appVersion: state._appVersion,
        ),
      ),
    );
  }

  void openDataManagement() {
    state._publishDataManagementSnapshot();
    Navigator.of(state.context).push(
      MaterialPageRoute<void>(
        builder: (_) => YoursDataManagementPage(
          snapshotListenable: state._dataManagementSnapshot,
          onCreateBackup: createBackup,
          onExportBackupToICloud: exportLatestBackupToICloudDrive,
          onPickBackupFile: pickBackupFile,
          onPickICloudBackup: pickICloudBackup,
          onRestoreBackupFile: restoreBackupFile,
          onRestoreLatestServerBackup: restoreLatestServerBackup,
          onExportVault: exportYoursVault,
          onImportVaultInbox: importYoursVaultInbox,
          onTestServerConnection: testServerConnection,
          onCopyServerDiagnostics: copyServerDiagnosticsWithSettings,
          onSaveServerSettings: saveServerSettings,
          onSyncServer: syncPendingChangesToServer,
          serverBackupSettings: () => state._serverBackupSettings,
        ),
      ),
    );
  }

  void openSkills() {
    state._publishDataManagementSnapshot();
    Navigator.of(state.context).push(
      MaterialPageRoute<void>(
        builder: (_) => YoursSkillsPage(
          snapshotListenable: state._dataManagementSnapshot,
          onExportVault: exportYoursVault,
          onImportVaultInbox: importYoursVaultInbox,
        ),
      ),
    );
  }

  void openSettings() {
    Navigator.of(state.context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsPage(),
      ),
    );
  }

  Future<void> _checkForUpdatesManually() async {
    await state._appUpdateService.checkForUpdates();
  }
}
