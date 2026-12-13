part of '../profile_page.dart';

class YoursDataManagementSnapshot {
  final String? latestBackupName;
  final DateTime? latestBackupUpdatedAt;
  final DateTime? latestICloudExportedAt;
  final String? latestVaultPath;
  final DateTime? latestVaultExportedAt;
  final bool serverConfigured;
  final ICloudDriveStatus? iCloudStatus;
  final YoursDataManagementActivity? iCloudActivity;
  final ServerSyncStatus? serverSyncStatus;
  final YoursDataManagementError? serverStatusError;
  final int? pendingSyncCount;
  final DataActionOutcome? backupOutcome;
  final DataActionOutcome? vaultOutcome;
  final DataActionOutcome? serverOutcome;
  final bool busy;

  const YoursDataManagementSnapshot({
    this.latestBackupName,
    this.latestBackupUpdatedAt,
    this.latestICloudExportedAt,
    this.latestVaultPath,
    this.latestVaultExportedAt,
    this.serverConfigured = false,
    this.iCloudStatus,
    this.iCloudActivity,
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
enum YoursDataManagementActivityKind {
  recentVaultExport,
  recentVaultExportFailed,
  recentBackupExport,
  recentBackupExportFailed,
  recentRestoreFailed,
  restoringICloud,
  recentICloudRestore,
}

@visibleForTesting
class YoursDataManagementActivity {
  const YoursDataManagementActivity._({
    required this.kind,
    this.fileName,
    this.error,
  });

  final YoursDataManagementActivityKind kind;
  final String? fileName;
  final YoursDataManagementError? error;

  const YoursDataManagementActivity.recentVaultExport(String fileName)
    : this._(kind: YoursDataManagementActivityKind.recentVaultExport, fileName: fileName);

  const YoursDataManagementActivity.recentVaultExportFailed(YoursDataManagementError error)
    : this._(kind: YoursDataManagementActivityKind.recentVaultExportFailed, error: error);

  const YoursDataManagementActivity.recentBackupExport(String fileName)
    : this._(kind: YoursDataManagementActivityKind.recentBackupExport, fileName: fileName);

  const YoursDataManagementActivity.recentBackupExportFailed(YoursDataManagementError error)
    : this._(kind: YoursDataManagementActivityKind.recentBackupExportFailed, error: error);

  const YoursDataManagementActivity.recentRestoreFailed(YoursDataManagementError error)
    : this._(kind: YoursDataManagementActivityKind.recentRestoreFailed, error: error);

  const YoursDataManagementActivity.restoringICloud()
    : this._(kind: YoursDataManagementActivityKind.restoringICloud);

  const YoursDataManagementActivity.recentICloudRestore(String fileName)
    : this._(kind: YoursDataManagementActivityKind.recentICloudRestore, fileName: fileName);

  String localizedText(BuildContext context) {
    return switch (kind) {
      YoursDataManagementActivityKind.recentVaultExport => context.l10n.profileRecentVaultExport(
        fileName ?? '',
      ),
      YoursDataManagementActivityKind.recentVaultExportFailed =>
        context.l10n.profileRecentVaultExportFailed(_localizedErrorDetail(context)),
      YoursDataManagementActivityKind.recentBackupExport => context.l10n.profileRecentBackupExport(
        fileName ?? '',
      ),
      YoursDataManagementActivityKind.recentBackupExportFailed =>
        context.l10n.profileRecentExportFailed(_localizedErrorDetail(context)),
      YoursDataManagementActivityKind.recentRestoreFailed =>
        context.l10n.profileRecentRestoreFailed(_localizedErrorDetail(context)),
      YoursDataManagementActivityKind.restoringICloud => context.l10n.profileRestoringICloud,
      YoursDataManagementActivityKind.recentICloudRestore =>
        context.l10n.profileRecentICloudRestore(fileName ?? ''),
    };
  }

  String _localizedErrorDetail(BuildContext context) {
    return (error ?? const YoursDataManagementError.text(null)).localizedDetail(context);
  }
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

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return YoursPageHeader(title: title);
  }
}
