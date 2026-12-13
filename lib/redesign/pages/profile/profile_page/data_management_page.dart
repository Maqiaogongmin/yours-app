part of '../profile_page.dart';

enum _DataOperation { backup, icloud, vaultExport, vaultImport, serverSync }

@visibleForTesting
class YoursDataManagementPage extends StatefulWidget {
  const YoursDataManagementPage({
    super.key,
    required this.snapshotListenable,
    required this.onCreateBackup,
    required this.onExportBackupToICloud,
    required this.onPickBackupFile,
    required this.onPickICloudBackup,
    required this.onRestoreBackupFile,
    required this.onRestoreLatestServerBackup,
    required this.onExportVault,
    required this.onImportVaultInbox,
    required this.onTestServerConnection,
    required this.onCopyServerDiagnostics,
    required this.onSaveServerSettings,
    required this.onSyncServer,
    this.serverBackupSettings,
  });

  final ValueListenable<YoursDataManagementSnapshot> snapshotListenable;
  final Future<void> Function() onCreateBackup;
  final Future<void> Function() onExportBackupToICloud;
  final Future<File?> Function() onPickBackupFile;
  final Future<File?> Function() onPickICloudBackup;
  final Future<RestoreResult> Function(File backup, {bool fromICloud})
  onRestoreBackupFile;
  final Future<RestoreResult> Function() onRestoreLatestServerBackup;
  final Future<void> Function() onExportVault;
  final Future<void> Function() onImportVaultInbox;
  final Future<ServerSyncStatus> Function(ServerBackupSettings draft)
  onTestServerConnection;
  final Future<void> Function(ServerBackupSettings draft) onCopyServerDiagnostics;
  final Future<void> Function(ServerSettingsSheetResult result)
  onSaveServerSettings;
  final Future<void> Function() onSyncServer;
  final ServerBackupSettings Function()? serverBackupSettings;

  @override
  State<YoursDataManagementPage> createState() =>
      _YoursDataManagementPageState();
}

class _YoursDataManagementPageState extends State<YoursDataManagementPage> {
  _DataOperation? _runningOp;

  Future<void> _runOperation(
    _DataOperation op,
    Future<void> Function() task,
  ) async {
    if (_runningOp != null) {
      return;
    }
    setState(() => _runningOp = op);
    try {
      await task();
    } finally {
      if (mounted) {
        setState(() => _runningOp = null);
      }
    }
  }

  Future<void> _openRestoreSheet(YoursDataManagementSnapshot snapshot) async {
    if (_runningOp != null || snapshot.busy) {
      return;
    }
    await showYoursMorphSheet<bool>(
      context,
      builder: (_) => YoursRestoreSheet(
        iCloudStatus: snapshot.iCloudStatus,
        latestBackupUpdatedAt: snapshot.latestBackupUpdatedAt,
        latestICloudExportedAt: snapshot.latestICloudExportedAt,
        onPickFile: widget.onPickBackupFile,
        onPickICloud: widget.onPickICloudBackup,
        onRestoreFile: widget.onRestoreBackupFile,
        onRestoreServer: widget.onRestoreLatestServerBackup,
      ),
    );
  }

  Future<void> _openServerSettingsSheet() async {
    if (_runningOp != null) {
      return;
    }
    final initial =
        widget.serverBackupSettings?.call() ??
        const ServerBackupSettings(baseUrl: '', apiToken: '');
    final result = await showYoursMorphSheet<ServerSettingsSheetResult>(
      context,
      builder: (_) => _ServerBackupSettingsSheet(
        initialSettings: initial,
        onTestConnection: widget.onTestServerConnection,
        onCopyDiagnostics: widget.onCopyServerDiagnostics,
      ),
    );
    if (result != null && mounted) {
      await widget.onSaveServerSettings(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return YoursPageScaffold(
      title: context.l10n.dataManagement,
      child: ValueListenableBuilder<YoursDataManagementSnapshot>(
        valueListenable: widget.snapshotListenable,
        builder: (context, snapshot, _) {
          final isAnyBusy = _runningOp != null || snapshot.busy;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BackupCard(
                snapshot: snapshot,
                runningOp: _runningOp,
                anyBusy: isAnyBusy,
                onCreateBackup: () =>
                    _runOperation(_DataOperation.backup, widget.onCreateBackup),
                onExportICloud: () => _runOperation(
                  _DataOperation.icloud,
                  widget.onExportBackupToICloud,
                ),
                onOpenRestore: () => _openRestoreSheet(snapshot),
              ),
              const SizedBox(height: 14),
              _VaultCard(
                snapshot: snapshot,
                runningOp: _runningOp,
                anyBusy: isAnyBusy,
                onExportVault: () => _runOperation(
                  _DataOperation.vaultExport,
                  widget.onExportVault,
                ),
                onImportInbox: () => _runOperation(
                  _DataOperation.vaultImport,
                  widget.onImportVaultInbox,
                ),
              ),
              const SizedBox(height: 14),
              _ServerCard(
                snapshot: snapshot,
                runningOp: _runningOp,
                anyBusy: isAnyBusy,
                onOpenSettings: _openServerSettingsSheet,
                onSyncServer: () => _runOperation(
                  _DataOperation.serverSync,
                  widget.onSyncServer,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BackupCard extends StatefulWidget {
  const _BackupCard({
    required this.snapshot,
    required this.runningOp,
    required this.anyBusy,
    required this.onCreateBackup,
    required this.onExportICloud,
    required this.onOpenRestore,
  });

  final YoursDataManagementSnapshot snapshot;
  final _DataOperation? runningOp;
  final bool anyBusy;
  final VoidCallback onCreateBackup;
  final VoidCallback onExportICloud;
  final VoidCallback onOpenRestore;

  @override
  State<_BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends State<_BackupCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _nudgeController;
  DataActionOutcome? _localICloudHint;
  int _hintCounter = 0;

  @override
  void initState() {
    super.initState();
    _nudgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _nudgeController.dispose();
    super.dispose();
  }

  void _triggerICloudNudge(String message) {
    if (!MediaQuery.disableAnimationsOf(context)) {
      _nudgeController.forward(from: 0);
    }
    setState(() {
      _localICloudHint = DataActionOutcome(
        message,
        tone: YoursOutcomeTone.muted,
        id: ++_hintCounter,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final snap = widget.snapshot;
    final backupAt = snap.latestBackupUpdatedAt;
    final showICloud = Platform.isIOS || snap.iCloudStatus != null;
    final iCloudAvailable = snap.iCloudStatus?.available == true;
    final shareOnly = !kIsWeb && (isHarmonyOS || (!Platform.isIOS && !Platform.isAndroid));

    final iCloudLabel = !iCloudAvailable
        ? (snap.iCloudStatus?.state == 'signedOut'
              ? l10n.dataICloudSignedOut
              : l10n.dataICloudUnavailable)
        : (snap.latestICloudExportedAt != null
              ? l10n.dataICloudAt(
                  _dataManagementHmText(snap.latestICloudExportedAt!),
                )
              : l10n.dataSaveToICloud);

    final effectiveOutcome = snap.backupOutcome ?? _localICloudHint;

    return YoursSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 28,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dataLastBackupLabel,
                      style: context.yoursText(YoursTextRole.label),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      backupAt != null
                          ? _dataManagementDateText(backupAt)
                          : l10n.dataNoBackupYet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: backupAt != null
                          ? context.yoursText(YoursTextRole.metric).copyWith(
                              fontSize: 30,
                              height: 1.05,
                            )
                          : context
                                .yoursText(YoursTextRole.cardTitle)
                                .copyWith(fontSize: 20, color: palette.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: YoursDataActionButton(
                  key: const ValueKey('data-backup-create'),
                  icon: isHarmonyOS ? Icons.archive_outlined : Icons.ios_share_rounded,
                  label: shareOnly
                      ? l10n.dataCreateBackupOnly
                      : l10n.dataBackupAndShare,
                  running: widget.runningOp == _DataOperation.backup,
                  dimmed:
                      widget.anyBusy &&
                      widget.runningOp != _DataOperation.backup,
                  onTap: widget.onCreateBackup,
                ),
              ),
              if (showICloud) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _nudgeController,
                    builder: (context, child) {
                      final t = _nudgeController.value;
                      final dx = t == 0
                          ? 0.0
                          : ((t < 0.25 || (t >= 0.5 && t < 0.75)) ? -6.0 : 6.0) *
                                (1 - t);
                      return Transform.translate(
                        offset: Offset(dx, 0),
                        child: child,
                      );
                    },
                    child: YoursDataActionButton(
                      key: const ValueKey('data-backup-icloud'),
                      icon: Icons.cloud_upload_outlined,
                      label: iCloudLabel,
                      muted: !iCloudAvailable,
                      running: widget.runningOp == _DataOperation.icloud,
                      dimmed:
                          widget.anyBusy &&
                          widget.runningOp != _DataOperation.icloud,
                      onTap: iCloudAvailable
                          ? widget.onExportICloud
                          : () => _triggerICloudNudge(
                              snap.iCloudStatus?.message ?? iCloudLabel,
                            ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            !kIsWeb && Platform.isAndroid
                ? l10n.dataBackupAndroidPlaintextNote
                : l10n.dataBackupPlaintextNote,
            style: context
                .yoursText(YoursTextRole.bodyMuted)
                .copyWith(fontSize: 12, color: palette.subtle),
          ),
          YoursOutcomeLine(outcome: effectiveOutcome),
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: context.yoursHairlineColor),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('data-restore-entry'),
              onTap: widget.anyBusy ? null : widget.onOpenRestore,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: widget.anyBusy ? 0.42 : 1.0,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 19,
                        color: palette.danger,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.dataRestoreFromBackup,
                          style: context
                              .yoursText(YoursTextRole.body)
                              .copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: palette.subtle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultCard extends StatelessWidget {
  const _VaultCard({
    required this.snapshot,
    required this.runningOp,
    required this.anyBusy,
    required this.onExportVault,
    required this.onImportInbox,
  });

  final YoursDataManagementSnapshot snapshot;
  final _DataOperation? runningOp;
  final bool anyBusy;
  final VoidCallback onExportVault;
  final VoidCallback onImportInbox;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final exportedAt = snapshot.latestVaultExportedAt;
    final trailingText = exportedAt != null
        ? l10n.dataVaultExportedAt(_dataManagementDateText(exportedAt))
        : l10n.dataVaultNotExported;

    return YoursSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.folder_outlined,
                  size: 20,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.yoursVaultName,
                  style: context
                      .yoursText(YoursTextRole.cardTitle)
                      .copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  trailingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .yoursText(YoursTextRole.bodyMuted)
                      .copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: YoursDataActionButton(
                  key: const ValueKey('data-vault-export'),
                  icon: Icons.upload_rounded,
                  label: l10n.dataVaultExportBtn,
                  running: runningOp == _DataOperation.vaultExport,
                  dimmed:
                      anyBusy && runningOp != _DataOperation.vaultExport,
                  onTap: onExportVault,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: YoursDataActionButton(
                  key: const ValueKey('data-vault-import'),
                  icon: Icons.move_to_inbox_outlined,
                  label: l10n.dataVaultImportBtn,
                  running: runningOp == _DataOperation.vaultImport,
                  dimmed:
                      anyBusy && runningOp != _DataOperation.vaultImport,
                  onTap: onImportInbox,
                ),
              ),
            ],
          ),
          YoursOutcomeLine(outcome: snapshot.vaultOutcome),
        ],
      ),
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({
    required this.snapshot,
    required this.runningOp,
    required this.anyBusy,
    required this.onOpenSettings,
    required this.onSyncServer,
  });

  final YoursDataManagementSnapshot snapshot;
  final _DataOperation? runningOp;
  final bool anyBusy;
  final VoidCallback onOpenSettings;
  final VoidCallback onSyncServer;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;

    if (!snapshot.serverConfigured) {
      return YoursSurfaceCard(
        key: const ValueKey('data-server-entry'),
        padding: const EdgeInsets.all(16),
        onTap: anyBusy ? null : onOpenSettings,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.fg.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.cloud_off_rounded,
                size: 20,
                color: palette.subtle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.serverSync,
                style: context
                    .yoursText(YoursTextRole.cardTitle)
                    .copyWith(fontSize: 16),
              ),
            ),
            Text(
              l10n.dataServerUnconfigured,
              style: context
                  .yoursText(YoursTextRole.bodyMuted)
                  .copyWith(fontSize: 13),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 18, color: palette.subtle),
          ],
        ),
      );
    }

    final pending = snapshot.pendingSyncCount ?? 0;
    final statusError = snapshot.serverStatusError?.localizedDetail(context);
    final serverSnapAt = snapshot.serverSyncStatus?.latestBackupAt;
    final subStatus = statusError ??
        (serverSnapAt != null
            ? l10n.dataServerLatestSnapshot(
                _dataManagementDateText(serverSnapAt),
              )
            : l10n.dataServerNoSnapshot);

    return YoursSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.cloud_done_outlined,
                  size: 20,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.serverSync,
                  style: context
                      .yoursText(YoursTextRole.cardTitle)
                      .copyWith(fontSize: 16),
                ),
              ),
              IconButton(
                key: const ValueKey('data-server-settings'),
                tooltip: l10n.dataServerSettingsTooltip,
                onPressed: anyBusy ? null : onOpenSettings,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.tune_rounded, size: 20, color: palette.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    YoursRollingNumber(
                      value: pending,
                      style: context.yoursText(YoursTextRole.metric).copyWith(
                        fontSize: 30,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pending > 0
                          ? l10n.dataServerPendingCount
                          : l10n.dataServerAllSynced,
                      style: context.yoursText(YoursTextRole.label),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              YoursDataActionButton(
                key: const ValueKey('data-server-sync'),
                icon: Icons.sync_rounded,
                label: l10n.dataServerSyncNow,
                primary: true,
                expand: false,
                running: runningOp == _DataOperation.serverSync,
                dimmed: anyBusy && runningOp != _DataOperation.serverSync,
                onTap: onSyncServer,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subStatus,
            style: context
                .yoursText(
                  YoursTextRole.bodyMuted,
                  tone: statusError != null ? YoursTone.danger : null,
                )
                .copyWith(fontSize: 13),
          ),
          YoursOutcomeLine(outcome: snapshot.serverOutcome),
        ],
      ),
    );
  }
}
