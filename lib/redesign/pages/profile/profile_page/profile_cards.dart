part of '../profile_page.dart';

class YoursDataManagementSnapshot {
  final DateTime? latestBackupUpdatedAt;
  final DateTime? latestICloudExportedAt;
  final DateTime? latestVaultExportedAt;
  final bool serverConfigured;
  final ICloudDriveStatus? iCloudStatus;
  final ServerSyncStatus? serverSyncStatus;
  final YoursDataManagementError? serverStatusError;
  final int? pendingSyncCount;
  final DataActionOutcome? backupOutcome;
  final DataActionOutcome? vaultOutcome;
  final DataActionOutcome? serverOutcome;
  final bool busy;

  const YoursDataManagementSnapshot({
    this.latestBackupUpdatedAt,
    this.latestICloudExportedAt,
    this.latestVaultExportedAt,
    this.serverConfigured = false,
    this.iCloudStatus,
    this.serverSyncStatus,
    this.serverStatusError,
    this.pendingSyncCount,
    this.backupOutcome,
    this.vaultOutcome,
    this.serverOutcome,
    this.busy = false,
  });
}

@visibleForTesting
class YoursDataManagementError {
  const YoursDataManagementError.raw(this.error) : fallbackText = null;

  const YoursDataManagementError.text(this.fallbackText) : error = null;

  final Object? error;
  final String? fallbackText;

  String localizedDetail(BuildContext context) {
    final rawError = error;
    if (rawError != null) {
      final rawText = '$rawError';
      if (rawText.contains('connection was closed') || rawText.contains('Tried to send Request')) {
        return context.l10n.profileDatabasePreparing;
      }
      return localizedErrorDetail(context, rawError);
    }
    return fallbackText ?? context.l10n.commonUnknownError;
  }
}

String _dataManagementDateText(DateTime value) {
  return '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}

String _dataManagementHmText(DateTime value) {
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
