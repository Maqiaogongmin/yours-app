part of '../profile_page.dart';

extension _ProfilePageServerActions on _ProfilePageActions {
  Future<ServerSyncStatus> testServerConnection(
    ServerBackupSettings draft,
  ) async {
    return state._backupService.checkServerSyncStatus(override: draft);
  }

  Future<void> copyServerDiagnosticsWithSettings(
    ServerBackupSettings draft,
  ) async {
    try {
      final text = await state._backupService.serverDiagnosticsText(
        override: draft,
      );
      await Clipboard.setData(ClipboardData(text: text));
    } on Object catch (error) {
      await Clipboard.setData(
        ClipboardData(
          text:
              'Yours server sync diagnostics\n'
              'generatedAt: ${DateTime.now().toIso8601String()}\n'
              'copyFallbackError: $error\n',
        ),
      );
    }
  }

  Future<void> saveServerSettings(ServerSettingsSheetResult result) async {
    final saved = result.settings;
    await state._backupService.saveServerBackupSettings(saved);
    if (!state.mounted) {
      return;
    }
    setState(() {
      state._serverBackupSettings = saved;
      if (!saved.isConfigured) {
        state._serverSyncStatus = null;
        state._serverStatusError = null;
      } else if (result.testedStatus != null) {
        state._serverSyncStatus = result.testedStatus;
        state._serverStatusError = null;
      }
      state._serverOutcome = state._nextOutcome(
        saved.isConfigured
            ? state.context.l10n.profileServerAddressSaved
            : state.context.l10n.profileServerAddressCleared,
        tone: saved.isConfigured
            ? YoursOutcomeTone.success
            : YoursOutcomeTone.muted,
      );
    });
    state._publishDataManagementSnapshot();
  }

  Future<void> syncPendingChangesToServer() async {
    final l10n = state.context.l10n;
    if (!state._serverBackupSettings.isConfigured) {
      setState(() {
        state._serverOutcome = state._nextOutcome(
          l10n.profileConfigureServerFirst,
          tone: YoursOutcomeTone.muted,
        );
      });
      state._publishDataManagementSnapshot();
      return;
    }
    setState(() {
      state._busy = true;
      state._serverOutcome = null;
    });
    state._publishDataManagementSnapshot();
    try {
      final result = await state._backupService.syncNowWithServer();
      if (!state.mounted) {
        return;
      }
      await _handleServerSmartSyncResult(result);
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      final detail = localizedErrorDetail(state.context, error);
      await state._loadPendingSyncCount();
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._serverOutcome = state._nextOutcome(
          _sanitizeOutcomeMessage(l10n.profileServerSyncFailed(detail)),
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

  Future<void> _handleServerSmartSyncResult(
    ServerSmartSyncResult result,
  ) async {
    final l10n = state.context.l10n;
    switch (result.state) {
      case ServerSmartSyncState.synced:
        final sync = result.sync;
        if (sync == null) {
          setState(() {
            state._serverOutcome = state._nextOutcome(
              l10n.profileServerSyncComplete,
            );
          });
          state._publishDataManagementSnapshot();
          return;
        }
        setState(() {
          state._latestBackup = sync.backup.file;
          state._latestBackupUpdatedAt = sync.backup.createdAt;
        });
        state._publishDataManagementSnapshot();
        await state._loadPendingSyncCount();
        await _refreshServerSyncStatus();
        if (sync.appliedEventCount > 0) {
          RedesignDataRefresh.instance.notifyRestored();
        }
        if (!state.mounted) {
          return;
        }
        setState(() {
          state._serverOutcome = state._nextOutcome(
            sync.uploadedCount == 0 &&
                    sync.downloadedEventCount == 0 &&
                    sync.appliedEventCount == 0
                ? l10n.profileServerAlreadyLatest
                : l10n.profileServerSyncSummary(
                    sync.uploadedCount,
                    sync.downloadedEventCount,
                    sync.appliedEventCount,
                  ),
          );
        });
        state._publishDataManagementSnapshot();
      case ServerSmartSyncState.needsInitialRestore:
        await _showServerRestoreSheet(
          serverBackupAt: result.status?.latestBackupAt,
        );
      case ServerSmartSyncState.canFallbackRestore:
        final reason = result.errorMessage == null
            ? null
            : _sanitizeOutcomeMessage(result.errorMessage!);
        await _showServerRestoreSheet(
          serverBackupAt: result.status?.latestBackupAt,
          initialWarning: reason == null
              ? null
              : l10n.profileNormalSyncFailedMessage(reason),
        );
      case ServerSmartSyncState.failed:
        await state._loadPendingSyncCount();
        await _refreshServerSyncStatus();
        if (!state.mounted) {
          return;
        }
        setState(() {
          state._serverOutcome = state._nextOutcome(
            _sanitizeOutcomeMessage(
              l10n.profileServerSyncFailed(
                result.errorMessage ?? l10n.commonUnknownError,
              ),
            ),
            tone: YoursOutcomeTone.danger,
          );
        });
        state._publishDataManagementSnapshot();
    }
  }

  Future<void> _showServerRestoreSheet({
    DateTime? serverBackupAt,
    String? initialWarning,
  }) async {
    await showYoursMorphSheet<bool>(
      state.context,
      builder: (_) => YoursRestoreSheet(
        iCloudStatus: state._iCloudStatus,
        initialServerRestore: true,
        serverBackupAt: serverBackupAt,
        initialWarning: initialWarning,
        onRestoreServer: restoreLatestServerBackup,
      ),
    );
  }

  Future<void> _refreshServerSyncStatus() async {
    if (!state._serverBackupSettings.isConfigured) {
      return;
    }
    try {
      final status = await state._backupService.checkServerSyncStatus();
      if (!state.mounted) {
        return;
      }
      setState(() {
        state._serverSyncStatus = status;
        state._serverStatusError = null;
      });
      state._publishDataManagementSnapshot();
    } on Object catch (error) {
      if (!state.mounted) {
        return;
      }
      setState(() => state._serverStatusError = _dataManagementError(error));
      state._publishDataManagementSnapshot();
    }
  }

  Future<RestoreResult> restoreLatestServerBackup() async {
    setState(() => state._busy = true);
    state._publishDataManagementSnapshot();
    try {
      final result = await state._backupService.restoreLatestServerBackup();
      if (!state.mounted) {
        return result;
      }
      setState(() => state._latestBackup = result.source);
      RedesignDataRefresh.instance.notifyRestored();
      await state._loadLatestBackup();
      await state._loadPendingSyncCount();
      state._publishDataManagementSnapshot();
      return result;
    } finally {
      if (state.mounted) {
        setState(() => state._busy = false);
        state._publishDataManagementSnapshot();
      }
    }
  }
}
