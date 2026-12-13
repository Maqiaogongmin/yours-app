part of '../profile_page.dart';

enum _RestoreStage { source, confirm, done }

/// 3-stage morphing bottom sheet for restoring from File, iCloud Drive, or
/// Server Snapshot. Uses [YoursHoldButton] (1300ms) and locks dismissal while
/// a restore operation is in flight.
@visibleForTesting
class YoursRestoreSheet extends StatefulWidget {
  const YoursRestoreSheet({
    super.key,
    required this.iCloudStatus,
    this.latestBackupUpdatedAt,
    this.latestICloudExportedAt,
    this.onPickFile,
    this.onPickICloud,
    this.onRestoreFile,
    this.initialServerRestore = false,
    this.serverBackupAt,
    this.initialWarning,
    this.onRestoreServer,
  });

  final ICloudDriveStatus? iCloudStatus;
  final DateTime? latestBackupUpdatedAt;
  final DateTime? latestICloudExportedAt;
  final Future<File?> Function()? onPickFile;
  final Future<File?> Function()? onPickICloud;
  final Future<RestoreResult> Function(File backup, {bool fromICloud})?
  onRestoreFile;
  final bool initialServerRestore;
  final DateTime? serverBackupAt;
  final String? initialWarning;
  final Future<RestoreResult> Function()? onRestoreServer;

  @override
  State<YoursRestoreSheet> createState() => _YoursRestoreSheetState();
}

class _YoursRestoreSheetState extends State<YoursRestoreSheet> {
  late _RestoreStage _stage;
  File? _pickedFile;
  bool _fromICloud = false;
  bool _picking = false;
  bool _restoring = false;
  String? _errorMessage;
  RestoreResult? _result;

  @override
  void initState() {
    super.initState();
    _stage = widget.initialServerRestore
        ? _RestoreStage.confirm
        : _RestoreStage.source;
  }

  Future<void> _pickSource({required bool iCloud}) async {
    if (_picking || _restoring) {
      return;
    }
    setState(() {
      _picking = true;
      _errorMessage = null;
    });
    try {
      final picked = iCloud
          ? await widget.onPickICloud?.call()
          : await widget.onPickFile?.call();
      if (!mounted) {
        return;
      }
      if (picked == null) {
        setState(() => _picking = false);
        return;
      }
      setState(() {
        _picking = false;
        _pickedFile = picked;
        _fromICloud = iCloud;
        _stage = _RestoreStage.confirm;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _picking = false;
        _errorMessage = localizedErrorDetail(context, error);
      });
    }
  }

  Future<void> _executeRestore() async {
    if (_restoring) {
      return;
    }
    setState(() {
      _restoring = true;
      _errorMessage = null;
    });
    try {
      final result = widget.initialServerRestore
          ? await widget.onRestoreServer!.call()
          : await widget.onRestoreFile!.call(
              _pickedFile!,
              fromICloud: _fromICloud,
            );
      if (!mounted) {
        return;
      }
      setState(() {
        _restoring = false;
        _result = result;
        _stage = _RestoreStage.done;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _restoring = false;
        _errorMessage = localizedErrorDetail(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = switch (_stage) {
      _RestoreStage.source => _buildSourceStage(context),
      _RestoreStage.confirm => _buildConfirmStage(context),
      _RestoreStage.done => _buildDoneStage(context),
    };
    return YoursMorphSheet(locked: _restoring, child: child);
  }

  Widget _buildSourceStage(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.yoursPalette;
    final showICloud = Platform.isIOS || widget.iCloudStatus != null;
    final iCloudOk = widget.iCloudStatus?.available == true;
    final iCloudSubtitle = iCloudOk
        ? (widget.latestICloudExportedAt != null
              ? l10n.restoreSourceICloudRecent(
                  _dataManagementDateText(widget.latestICloudExportedAt!),
                )
              : l10n.restoreSourceICloudPick)
        : (widget.iCloudStatus?.state == 'signedOut'
              ? l10n.dataICloudSignedOut
              : l10n.dataICloudUnavailable);

    return Column(
      key: const ValueKey('restore-stage-source'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.restoreSourceTitle,
          style: context
              .yoursText(YoursTextRole.cardTitle)
              .copyWith(fontSize: 24),
        ),
        const SizedBox(height: 14),
        _RestoreOptionTile(
          key: const ValueKey('restore-source-file'),
          icon: Icons.description_outlined,
          title: l10n.restoreSourceFile,
          subtitle: l10n.restoreSourceFileSub,
          enabled: !_picking,
          onTap: () => _pickSource(iCloud: false),
        ),
        if (showICloud) ...[
          const SizedBox(height: 10),
          _RestoreOptionTile(
            key: const ValueKey('restore-source-icloud'),
            icon: Icons.cloud_outlined,
            title: l10n.restoreSourceICloud,
            subtitle: iCloudSubtitle,
            enabled: !_picking && iCloudOk,
            onTap: iCloudOk ? () => _pickSource(iCloud: true) : null,
          ),
        ],
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            style: context
                .yoursText(YoursTextRole.bodyMuted, tone: YoursTone.danger)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ],
        if (palette.brightness == Brightness.dark) const SizedBox(height: 2),
      ],
    );
  }

  Widget _buildConfirmStage(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.yoursPalette;
    final title = widget.initialServerRestore
        ? l10n.restoreServerSnapshotLabel
        : l10n.restoreDefaultLabel;
    final fileName = _pickedFile?.path.replaceAll(r'\', '/').split('/').last;
    final timestamp = widget.initialServerRestore
        ? widget.serverBackupAt
        : _pickedFile?.lastModifiedSync();
    final metaParts = <String>[
      if (fileName != null && fileName.isNotEmpty) fileName,
      if (timestamp != null) _dataManagementDateText(timestamp),
      if (_fromICloud) l10n.restoreSourceICloud,
    ];

    return Column(
      key: const ValueKey('restore-stage-confirm'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.restoreConfirmTitle,
          style: context
              .yoursText(YoursTextRole.cardTitle)
              .copyWith(fontSize: 24),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 22, color: palette.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context
                          .yoursText(YoursTextRole.cardTitle)
                          .copyWith(fontSize: 15),
                    ),
                    if (metaParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        metaParts.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.yoursText(YoursTextRole.bodyMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.initialWarning != null &&
            widget.initialWarning!.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            widget.initialWarning!,
            style: context.yoursText(
              YoursTextRole.bodyMuted,
              tone: YoursTone.danger,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.restoreConfirmWarn,
          style: context
              .yoursText(YoursTextRole.bodyMuted)
              .copyWith(fontSize: 14, height: 1.55),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            _errorMessage!,
            style: context
                .yoursText(YoursTextRole.bodyMuted, tone: YoursTone.danger)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: 18),
        YoursHoldButton(
          key: const ValueKey('restore-hold-confirm'),
          label: _restoring ? l10n.restoreInProgress : l10n.restoreHoldAction,
          holdHint: l10n.restoreHoldAction,
          duration: const Duration(milliseconds: 1300),
          danger: true,
          busy: _restoring,
          enabled: !_restoring,
          confirmDialogTitle: l10n.restoreConfirmTitle,
          confirmDialogMessage: l10n.restoreConfirmWarn,
          confirmDialogActionLabel: l10n.commonRestore,
          onComplete: _executeRestore,
        ),
      ],
    );
  }

  Widget _buildDoneStage(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.yoursPalette;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final safetyPath = _result?.safetyBackup.path ?? '';
    final safetyName = safetyPath.replaceAll(r'\', '/').split('/').last;

    return Column(
      key: const ValueKey('restore-stage-done'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: disableAnimations ? 1.0 : 0.4, end: 1.0),
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 460),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: palette.success.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check_rounded,
                size: 28,
                color: palette.success,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.restoreDoneTitle,
          textAlign: TextAlign.center,
          style: context
              .yoursText(YoursTextRole.cardTitle)
              .copyWith(fontSize: 20),
        ),
        if (safetyName.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            l10n.restoreDoneSafety(safetyName),
            textAlign: TextAlign.center,
            style: context.yoursText(YoursTextRole.bodyMuted),
          ),
        ],
        const SizedBox(height: 22),
        YoursSheetActionButton(
          key: const ValueKey('restore-done-ok'),
          label: l10n.restoreDoneOk,
          primary: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

class _RestoreOptionTile extends StatelessWidget {
  const _RestoreOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: enabled ? 1.0 : 0.45,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled ? onTap : null,
            child: Ink(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 66),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 22, color: palette.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: context
                                  .yoursText(YoursTextRole.cardTitle)
                                  .copyWith(fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context
                                  .yoursText(YoursTextRole.bodyMuted)
                                  .copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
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
        ),
      ),
    );
  }
}
