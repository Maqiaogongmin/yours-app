part of '../profile_page.dart';

@visibleForTesting
class YoursAboutSheet extends StatefulWidget {
  final String officialWebsiteUrl;
  final String privacyPolicyUrl;
  final String githubRepositoryUrl;
  final bool showUpdateCheck;
  final AppUpdateState updateState;
  final Future<void> Function() onCheckUpdate;
  final String? appVersion;

  const YoursAboutSheet({
    super.key,
    required this.officialWebsiteUrl,
    this.privacyPolicyUrl = _privacyPolicyUrl,
    required this.githubRepositoryUrl,
    required this.showUpdateCheck,
    required this.updateState,
    required this.onCheckUpdate,
    this.appVersion,
  });

  @override
  State<YoursAboutSheet> createState() => _YoursAboutSheetState();
}

class _YoursAboutSheetState extends State<YoursAboutSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  Timer? _failTimer;
  String? _failedRowKey;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _syncSpin();
  }

  @override
  void didUpdateWidget(covariant YoursAboutSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSpin();
  }

  @override
  void dispose() {
    _failTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  void _syncSpin() {
    if (widget.updateState.isChecking) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else if (_spinController.isAnimating) {
      _spinController.stop();
      _spinController.value = 0;
    }
  }

  Future<void> _openUrl(String rowKey, String url) async {
    final opened = await _openExternalUrl(context, url);
    if (!opened && mounted) {
      _failTimer?.cancel();
      setState(() => _failedRowKey = rowKey);
      _failTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _failedRowKey = null);
        }
      });
    }
  }

  Future<void> _handleUpdateTap() async {
    if (widget.updateState.hasUpdate) {
      await _openUrl('update', widget.updateState.downloadUrl);
      return;
    }
    await widget.onCheckUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.yoursPalette;
    final resolvedVersion =
        (widget.appVersion != null && widget.appVersion!.trim().isNotEmpty)
        ? widget.appVersion!.trim()
        : widget.updateState.currentVersion.trim();
    final versionLine = resolvedVersion.isEmpty
        ? l10n.aboutOpenSourceLocal
        : l10n.aboutVersionLine(resolvedVersion);

    return YoursMorphSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 18),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Image.asset(
                    'assets/images/yours-icon-512.png',
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aboutBrandTitle,
                        style: context
                            .yoursText(YoursTextRole.cardTitle)
                            .copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        versionLine,
                        style: context.yoursText(YoursTextRole.bodyMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          YoursListGroup(
            role: YoursSurfaceRole.panel,
            padding: EdgeInsets.zero,
            children: [
              _AboutRow(
                icon: Icons.public_rounded,
                title: l10n.aboutWebsiteTitle,
                value: _failedRowKey == 'web'
                    ? l10n.aboutLinkOpenFailed
                    : _hostLabel(widget.officialWebsiteUrl),
                valueTone: _failedRowKey == 'web' ? YoursTone.danger : null,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () => _openUrl('web', widget.officialWebsiteUrl),
              ),
              _AboutRow(
                icon: Icons.verified_user_outlined,
                title: l10n.privacyPolicy,
                value: _failedRowKey == 'privacy'
                    ? l10n.aboutLinkOpenFailed
                    : null,
                valueTone: _failedRowKey == 'privacy' ? YoursTone.danger : null,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () => _openUrl('privacy', widget.privacyPolicyUrl),
              ),
              _AboutRow(
                icon: Icons.code_rounded,
                title: l10n.aboutGithubTitle,
                value: _failedRowKey == 'github'
                    ? l10n.aboutLinkOpenFailed
                    : _lastPathSegment(widget.githubRepositoryUrl),
                valueTone: _failedRowKey == 'github' ? YoursTone.danger : null,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () => _openUrl('github', widget.githubRepositoryUrl),
              ),
              if (widget.showUpdateCheck)
                _AboutRow(
                  icon: Icons.sync_rounded,
                  iconRotation: widget.updateState.isChecking
                      ? _spinController
                      : null,
                  title: l10n.profileCheckUpdates,
                  value: _updateStatusText(context),
                  valueTone: _updateStatusTone(),
                  trailingIcon: widget.updateState.hasUpdate
                      ? Icons.open_in_new_rounded
                      : Icons.chevron_right_rounded,
                  onTap: widget.updateState.isChecking
                      ? null
                      : _handleUpdateTap,
                ),
            ],
          ),
          if (palette.brightness == Brightness.dark) const SizedBox(height: 2),
        ],
      ),
    );
  }

  String? _hostLabel(String url) {
    final host = Uri.tryParse(url)?.host.trim();
    return host == null || host.isEmpty ? null : host;
  }

  String? _lastPathSegment(String url) {
    final segments = Uri.tryParse(url)?.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments == null || segments.isEmpty) {
      return null;
    }
    return segments.last;
  }

  String? _updateStatusText(BuildContext context) {
    if (_failedRowKey == 'update') {
      return context.l10n.aboutLinkOpenFailed;
    }
    final state = widget.updateState;
    if (state.hasUpdate) {
      return context.l10n.aboutUpdateNewVersion(state.latestVersionLabel);
    }
    if (state.isChecking) {
      return context.l10n.aboutUpdateChecking;
    }
    if (state.status == AppUpdateStatus.upToDate) {
      return context.l10n.aboutUpdateLatest;
    }
    if (state.status == AppUpdateStatus.failed) {
      return context.l10n.aboutUpdateFailed;
    }
    return 'Android';
  }

  YoursTone? _updateStatusTone() {
    if (_failedRowKey == 'update' ||
        widget.updateState.status == AppUpdateStatus.failed) {
      return YoursTone.danger;
    }
    if (widget.updateState.hasUpdate) {
      return YoursTone.accent;
    }
    if (widget.updateState.status == AppUpdateStatus.upToDate) {
      return YoursTone.success;
    }
    return null;
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    required this.trailingIcon,
    this.value,
    this.valueTone,
    this.iconRotation,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final YoursTone? valueTone;
  final IconData trailingIcon;
  final Animation<double>? iconRotation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final leadingIcon = iconRotation == null
        ? Icon(icon, size: 18, color: palette.muted)
        : RotationTransition(
            turns: iconRotation!,
            child: Icon(icon, size: 18, color: palette.muted),
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                leadingIcon,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .yoursText(YoursTextRole.cardTitle)
                        .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                if (value != null && value!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .yoursText(YoursTextRole.bodyMuted, tone: valueTone)
                          .copyWith(fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 17, color: palette.subtle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
