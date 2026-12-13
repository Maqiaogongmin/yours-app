part of '../profile_page.dart';

extension _ProfilePageBackupActions on _ProfilePageActions {
  Future<void> createBackup() async {
    setState(() {
      state._busy = true;
      state._backupOutcome = null;
    });
    state._publishDataManagementSnapshot();
    try {
      final exportVisible = !kIsWeb && !isHarmonyOS && !Platform.isAndroid && !Platform.isIOS;
      final result = await state._backupService.createBackup(exportVisible: exportVisible);
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._latestBackupUpdatedAt = result.createdAt;
      });
      state._publishDataManagementSnapshot();
      await state._loadPendingSyncCount();
      if (!state.mounted) {
        return;
      }
      final l10n = state.context.l10n;
      if (isHarmonyOS || exportVisible) {
        setState(() {
          state._backupOutcome = state._nextOutcome(
            l10n.profileBackupCreated(fileName(result.file.path)),
          );
        });
        state._publishDataManagementSnapshot();
        return;
      }
      try {
        await state._backupService.shareBackup(
          result.file,
          sharePositionOrigin: _sharePositionOrigin(),
          title: l10n.backupShareTitle,
          subject: l10n.backupShareSubject,
          text: l10n.backupShareText,
        );
      } on BackupShareTimeoutException {
        if (!state.mounted) {
          return;
        }
        setState(() {
          state._backupOutcome = state._nextOutcome(
            l10n.profileBackupShareTimedOut,
            tone: YoursOutcomeTone.muted,
          );
        });
        state._publishDataManagementSnapshot();
        return;
      }
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._backupOutcome = state._nextOutcome(
          l10n.profileBackupCreated(fileName(result.file.path)),
        );
      });
      state._publishDataManagementSnapshot();
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._backupOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(
            state.context.l10n.profileBackupFailed(
              localizedErrorDetail(state.context, error),
            ),
          ),
          tone: YoursOutcomeTone.danger,
        );
      });
      state._publishDataManagementSnapshot();
    } finally {
      if (state.mounted) {
        setState(() => state._busy = false);
        state._publishDataManagementSnapshot();
      }
    }
  }

  Future<void> exportLatestBackupToICloudDrive() async {
    setState(() {
      state._busy = true;
      state._backupOutcome = null;
    });
    state._publishDataManagementSnapshot();
    try {
      final result = await state._backupService.exportLatestBackupToICloudDrive();
      await state._loadLatestBackup();
      await state._loadICloudStatus();
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._latestICloudExportedAt = result.exportedAt;
        state._backupOutcome = state._nextOutcome(
          state.context.l10n.profileBackupExportedICloud(fileName(result.path)),
        );
      });
      state._publishDataManagementSnapshot();
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      final detail = localizedErrorDetail(state.context, error);
      setState(() {
        state._backupOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(state.context.l10n.profileICloudExportFailed(detail)),
          tone: YoursOutcomeTone.danger,
        );
      });
      state._publishDataManagementSnapshot();
    } finally {
      if (state.mounted) {
        setState(() => state._busy = false);
        state._publishDataManagementSnapshot();
      }
    }
  }

  Future<File?> pickBackupFile() async {
    return state._backupService.pickBackupFile();
  }

  Future<File?> pickICloudBackup() async {
    return state._backupService.pickICloudBackup();
  }

  Future<RestoreResult> restoreBackupFile(
    File backup, {
    bool fromICloud = false,
  }) async {
    setState(() => state._busy = true);
    state._publishDataManagementSnapshot();
    try {
      final result = await state._backupService.restoreBackup(backup);
      if (!state.mounted) {
        return result;
      }
      await state._loadLatestBackup();
      RedesignDataRefresh.instance.notifyRestored();
      await state._loadPendingSyncCount();
      if (state.mounted) {
        state._publishDataManagementSnapshot();
      }
      return result;
    } finally {
      if (state.mounted) {
        setState(() => state._busy = false);
        state._publishDataManagementSnapshot();
      }
    }
  }
}
