part of '../profile_page.dart';

@visibleForTesting
class ServerSettingsSheetResult {
  const ServerSettingsSheetResult({
    required this.settings,
    this.testedStatus,
  });

  final ServerBackupSettings settings;
  final ServerSyncStatus? testedStatus;
}

class _ServerBackupSettingsSheet extends StatefulWidget {
  const _ServerBackupSettingsSheet({
    required this.initialSettings,
    required this.onTestConnection,
    required this.onCopyDiagnostics,
  });

  final ServerBackupSettings initialSettings;
  final Future<ServerSyncStatus> Function(ServerBackupSettings draft)
  onTestConnection;
  final Future<void> Function(ServerBackupSettings draft) onCopyDiagnostics;

  @override
  State<_ServerBackupSettingsSheet> createState() =>
      _ServerBackupSettingsSheetState();
}

class _ServerBackupSettingsSheetState
    extends State<_ServerBackupSettingsSheet> {
  late final TextEditingController _urlController;
  late final TextEditingController _tokenController;
  late final FocusNode _urlFocus;
  bool _obscureToken = true;
  bool _testing = false;
  bool _testedOk = false;
  bool _testedFailed = false;
  bool _copied = false;
  ServerSyncStatus? _testedStatus;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialSettings.baseUrl);
    _tokenController = TextEditingController(
      text: widget.initialSettings.apiToken,
    );
    _urlFocus = FocusNode();
    if (!widget.initialSettings.isConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _urlFocus.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _urlFocus.dispose();
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  ServerBackupSettings get _draft => ServerBackupSettings(
    baseUrl: _urlController.text.trim(),
    apiToken: _tokenController.text.trim(),
  );

  void _onFieldChanged() {
    setState(() {
      _testedOk = false;
      _testedFailed = false;
      _testedStatus = null;
    });
  }

  Future<void> _testConnection() async {
    if (_draft.baseUrl.isEmpty || _testing) {
      return;
    }
    setState(() {
      _testing = true;
      _testedOk = false;
      _testedFailed = false;
      _testedStatus = null;
    });
    try {
      final status = await widget.onTestConnection(_draft);
      if (!mounted) {
        return;
      }
      setState(() {
        _testing = false;
        _testedOk = status.available;
        _testedFailed = !status.available;
        _testedStatus = status.available ? status : null;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _testing = false;
        _testedOk = false;
        _testedFailed = true;
        _testedStatus = null;
      });
    }
  }

  Future<void> _copyDiagnostics() async {
    await widget.onCopyDiagnostics(_draft);
    if (!mounted) {
      return;
    }
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  void _pop([ServerSettingsSheetResult? result]) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pop(context, result);
  }

  void _clear() {
    _pop(
      const ServerSettingsSheetResult(
        settings: ServerBackupSettings(baseUrl: '', apiToken: ''),
      ),
    );
  }

  void _save() {
    _pop(
      ServerSettingsSheetResult(
        settings: _draft,
        testedStatus: _testedStatus,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final hasUrl = _urlController.text.trim().isNotEmpty;

    return YoursMorphSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.serverSync,
            style: context
                .yoursText(YoursTextRole.cardTitle)
                .copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          Text(l10n.serverFieldUrl, style: context.yoursText(YoursTextRole.label)),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('server-url-field'),
            controller: _urlController,
            focusNode: _urlFocus,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            cursorColor: palette.accent,
            onChanged: (_) => _onFieldChanged(),
            style: context.yoursText(YoursTextRole.body).copyWith(fontSize: 15),
            decoration: _inputDecoration(
              context,
              hintText: 'https://backup.example.com', // l10n-ignore-hardcoded
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                l10n.serverFieldApiKey,
                style: context.yoursText(YoursTextRole.label),
              ),
              const SizedBox(width: 5),
              Text(
                l10n.serverFieldOptional,
                style: context
                    .yoursText(YoursTextRole.label)
                    .copyWith(color: palette.subtle, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('server-key-field'),
            controller: _tokenController,
            obscureText: _obscureToken,
            autocorrect: false,
            enableSuggestions: false,
            cursorColor: palette.accent,
            onChanged: (_) => _onFieldChanged(),
            style: context.yoursText(YoursTextRole.body).copyWith(fontSize: 15),
            decoration: _inputDecoration(
              context,
              hintText: l10n.serverFieldApiKeyHint,
              suffixIcon: IconButton(
                key: const ValueKey('server-eye-btn'),
                tooltip: _obscureToken
                    ? l10n.serverShowKeyTooltip
                    : l10n.serverHideKeyTooltip,
                onPressed: () => setState(() => _obscureToken = !_obscureToken),
                icon: Icon(
                  _obscureToken
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 19,
                  color: _obscureToken ? palette.subtle : palette.accent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                height: 42,
                child: OutlinedButton(
                  key: const ValueKey('server-test-btn'),
                  onPressed: hasUrl && !_testing ? _testConnection : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.fg,
                    backgroundColor: palette.surface,
                    side: BorderSide(color: palette.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(
                    l10n.serverTestBtn,
                    style: context
                        .yoursText(YoursTextRole.button)
                        .copyWith(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ServerTestStatusRow(
                  testing: _testing,
                  testedOk: _testedOk,
                  testedFailed: _testedFailed,
                  testedStatus: _testedStatus,
                  copied: _copied,
                  onCopyDiagnostics: _copyDiagnostics,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          YoursSheetActionButton(
            key: const ValueKey('server-save-btn'),
            label: l10n.commonSave,
            primary: true,
            onPressed: _save,
          ),
          if (widget.initialSettings.isConfigured) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                key: const ValueKey('server-clear-btn'),
                onPressed: _clear,
                child: Text(
                  l10n.serverClearBtn,
                  style: context.yoursText(
                    YoursTextRole.button,
                    tone: YoursTone.danger,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hintText,
    Widget? suffixIcon,
  }) {
    final palette = context.yoursPalette;
    return InputDecoration(
      hintText: hintText,
      hintStyle: context
          .yoursText(YoursTextRole.bodyMuted)
          .copyWith(fontSize: 15, color: palette.subtle),
      filled: true,
      fillColor: palette.surface,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
    );
  }
}

class _ServerTestStatusRow extends StatelessWidget {
  const _ServerTestStatusRow({
    required this.testing,
    required this.testedOk,
    required this.testedFailed,
    required this.testedStatus,
    required this.copied,
    required this.onCopyDiagnostics,
  });

  final bool testing;
  final bool testedOk;
  final bool testedFailed;
  final ServerSyncStatus? testedStatus;
  final bool copied;
  final VoidCallback onCopyDiagnostics;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    if (!testing && !testedOk && !testedFailed) {
      return const SizedBox.shrink();
    }
    final dotColor = testing
        ? palette.subtle
        : (testedOk ? palette.success : palette.danger);
    final label = testing
        ? null
        : (testedOk
              ? l10n.serverTestAvailable(testedStatus?.eventCount ?? 0)
              : l10n.serverTestFailed);

    return Wrap(
      spacing: 7,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        if (label != null)
          Text(
            label,
            style: context
                .yoursText(YoursTextRole.bodyMuted)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        if (testedOk || testedFailed)
          GestureDetector(
            key: const ValueKey('server-copy-diag-btn'),
            onTap: onCopyDiagnostics,
            child: Text(
              copied ? l10n.serverCopied : l10n.serverCopyDiagnostics,
              style: context
                  .yoursText(YoursTextRole.label, tone: YoursTone.accent)
                  .copyWith(fontSize: 13),
            ),
          ),
      ],
    );
  }
}
