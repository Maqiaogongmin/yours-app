part of '../profile_page.dart';

extension _ProfilePageVaultActions on _ProfilePageActions {
  Future<void> exportYoursVault() async {
    setState(() {
      state._busy = true;
      state._vaultOutcome = null;
    });
    state._publishDataManagementSnapshot();
    try {
      final result = await state._vaultService.exportDefaultVault();
      if (!state.mounted) {
        return;
      }
      final l10n = state.context.l10n;
      final summary = Platform.isAndroid
          ? l10n.profileVaultExportAndroidSummary(
              result.planCount,
              result.workoutCount,
              result.exerciseCount,
            )
          : l10n.profileVaultExportSummary(
              result.planCount,
              result.workoutCount,
              result.exerciseCount,
            );
      setState(() {
        state._latestVaultDirectory = result.directory;
        state._latestVaultExportedAt = result.exportedAt;
        if (Platform.isIOS || isHarmonyOS) {
          state._iCloudActivity = YoursDataManagementActivity.recentVaultExport(
            _dataManagementDateText(result.exportedAt),
          );
        }
        state._vaultOutcome = state._nextOutcome(summary);
      });
      state._publishDataManagementSnapshot();
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      setState(() {
        if (Platform.isIOS || isHarmonyOS) {
          state._iCloudActivity =
              YoursDataManagementActivity.recentVaultExportFailed(
                _dataManagementError(error),
              );
        }
        state._vaultOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(
            state.context.l10n.profileVaultExportFailed(_friendlyDataError(error)),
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

  Future<void> importYoursVaultInbox() async {
    final l10n = state.context.l10n;
    setState(() {
      state._busy = true;
      state._vaultOutcome = null;
    });
    state._publishDataManagementSnapshot();
    try {
      final result = await state._vaultService.importAutomaticInbox();
      if (!state.mounted) {
        return;
      }
      final importedAny = result.importedPlans > 0 || result.importedExercises > 0;
      if (importedAny) {
        RedesignDataRefresh.instance.notifyRestored();
        await state._loadPendingSyncCount();
      }
      if (!state.mounted) {
        return;
      }
      if (result.importedPlans == 0 &&
          result.importedExercises == 0 &&
          result.skippedFiles.isEmpty) {
        setState(() {
          state._vaultOutcome = state._nextOutcome(
            l10n.profileVaultImportNoFiles(result.scannedSources.join('、')),
            tone: YoursOutcomeTone.muted,
          );
        });
        state._publishDataManagementSnapshot();
        return;
      }
      final skippedText = result.skippedFiles.isEmpty
          ? ''
          : l10n.profileSkippedFiles(result.skippedFiles.length);
      final summary = l10n.profileVaultImportSummary(
        result.importedPlans,
        result.importedExercises,
        skippedText,
      );
      final firstFailure =
          result.failedFiles.isEmpty ? null : result.failedFiles.first;
      final archiveWarning = result.archiveFailures.isEmpty
          ? ''
          : ' ${l10n.profileVaultImportArchiveFailed(result.archiveFailures.length)}';
      final sourceNotice = result.unavailableSources.isEmpty
          ? ''
          : ' ${l10n.profileVaultImportSourcesUnavailable(result.unavailableSources.join('、'))}';
      final fullMessage = firstFailure == null
          ? '$summary$archiveWarning$sourceNotice'
          : '$summary ${firstFailure.fileName}: ${firstFailure.message}$archiveWarning$sourceNotice';
      final tone = firstFailure != null && !importedAny
          ? YoursOutcomeTone.danger
          : (importedAny ? YoursOutcomeTone.success : YoursOutcomeTone.muted);
      setState(() {
        state._vaultOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(fullMessage),
          tone: tone,
        );
      });
      state._publishDataManagementSnapshot();
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._vaultOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(
            state.context.l10n.profileVaultImportFailed(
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
}
