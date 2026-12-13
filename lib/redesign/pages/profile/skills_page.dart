import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/pages/profile/profile_page.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

const String _skillsRepositoryUrl =
    'https://github.com/Maqiaogongmin/YoursVault/tree/main/skills';
const String _skillsLinkCopiedPrefKey = 'skills.linkCopied';

/// Editorial appendix-style guide explaining `$yours-agent` and walking the
/// user through the 4-step local-first AI workflow.
class YoursSkillsPage extends StatefulWidget {
  const YoursSkillsPage({
    super.key,
    required this.snapshotListenable,
    required this.onExportVault,
    required this.onImportVaultInbox,
    this.prefs,
  });

  final ValueListenable<YoursDataManagementSnapshot> snapshotListenable;
  final Future<void> Function() onExportVault;
  final Future<void> Function() onImportVaultInbox;
  final SharedPreferencesAsync? prefs;

  @override
  State<YoursSkillsPage> createState() => _YoursSkillsPageState();
}

class _YoursSkillsPageState extends State<YoursSkillsPage> {
  late final SharedPreferencesAsync _prefs =
      widget.prefs ?? SharedPreferencesAsync();
  late final TextEditingController _promptController;
  bool _prefsInitialized = false;
  int? _activePreset = 0;
  bool _linkCopied = false;
  bool _exportedThisVisit = false;
  bool _promptCopied = false;
  bool _importedThisVisit = false;
  bool _exportBusy = false;
  bool _importBusy = false;
  bool _flashLinkCopied = false;
  bool _flashPromptCopied = false;
  String? _importStatusMessage;
  bool _importStatusError = false;
  Timer? _linkFlashTimer;
  Timer? _promptFlashTimer;

  @override
  void initState() {
    super.initState();
    _promptController = TextEditingController();
    unawaited(_loadPersistedState());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefsInitialized) {
      _prefsInitialized = true;
      _promptController.text = context.l10n.skillsPresetCycleText;
    }
  }

  @override
  void dispose() {
    _linkFlashTimer?.cancel();
    _promptFlashTimer?.cancel();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _loadPersistedState() async {
    try {
      final copied = await _prefs.getBool(_skillsLinkCopiedPrefKey) ?? false;
      if (mounted && copied) {
        setState(() => _linkCopied = true);
      }
    } on Object {
      // Fall back to uncopied state if preferences are unavailable.
    }
  }

  Future<void> _copySkillsLink() async {
    await Clipboard.setData(const ClipboardData(text: _skillsRepositoryUrl));
    try {
      await _prefs.setBool(_skillsLinkCopiedPrefKey, true);
    } on Object {
      // Keep session state even if persistence fails.
    }
    if (!mounted) {
      return;
    }
    _linkFlashTimer?.cancel();
    setState(() {
      _linkCopied = true;
      _flashLinkCopied = true;
    });
    _linkFlashTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _flashLinkCopied = false);
      }
    });
  }

  Future<void> _exportVault() async {
    if (_exportBusy) {
      return;
    }
    final prevId = widget.snapshotListenable.value.vaultOutcome?.id;
    setState(() => _exportBusy = true);
    try {
      await widget.onExportVault();
      if (!mounted) {
        return;
      }
      final outcome = widget.snapshotListenable.value.vaultOutcome;
      if (outcome != null &&
          outcome.id != prevId &&
          outcome.tone != YoursOutcomeTone.danger) {
        setState(() => _exportedThisVisit = true);
      }
    } finally {
      if (mounted) {
        setState(() => _exportBusy = false);
      }
    }
  }

  Future<void> _copyPrompt() async {
    final l10n = context.l10n;
    final trimmed = _promptController.text
        .trim()
        .replaceAll(RegExp(r'[。.]$'), '');
    final fullPrompt = trimmed.isEmpty
        ? '${l10n.skillsPromptPrefix}\$yours-agent${l10n.skillsPromptMiddle}'
        : '${l10n.skillsPromptPrefix}\$yours-agent${l10n.skillsPromptMiddle}'
              '$trimmed${l10n.skillsPromptEnd}';
    await Clipboard.setData(ClipboardData(text: fullPrompt));
    if (!mounted) {
      return;
    }
    _promptFlashTimer?.cancel();
    setState(() {
      _promptCopied = true;
      _flashPromptCopied = true;
    });
    _promptFlashTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _flashPromptCopied = false);
      }
    });
  }

  Future<void> _importInbox() async {
    if (_importBusy) {
      return;
    }
    final prevId = widget.snapshotListenable.value.vaultOutcome?.id;
    setState(() => _importBusy = true);
    try {
      await widget.onImportVaultInbox();
      if (!mounted) {
        return;
      }
      final outcome = widget.snapshotListenable.value.vaultOutcome;
      if (outcome != null && outcome.id != prevId) {
        setState(() {
          _importStatusMessage = outcome.message;
          _importStatusError = outcome.tone == YoursOutcomeTone.danger;
          if (outcome.tone == YoursOutcomeTone.success) {
            _importedThisVisit = true;
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _importBusy = false);
      }
    }
  }

  void _selectPreset(int index, String text) {
    setState(() {
      _activePreset = index;
      _promptController.text = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: palette.bg,
      body: ValueListenableBuilder<YoursDataManagementSnapshot>(
        valueListenable: widget.snapshotListenable,
        builder: (context, snapshot, _) {
          final step1Done = _linkCopied;
          final step2Done =
              _exportedThisVisit || snapshot.latestVaultExportedAt != null;
          final step3Done = _promptCopied;
          final step4Done = _importedThisVisit;
          final nextIndex = [
            step1Done,
            step2Done,
            step3Done,
            step4Done,
          ].indexOf(false);

          final exportStatus = _exportedThisVisit
              ? l10n.skillsStep2Status(l10n.skillsJustNow)
              : (snapshot.latestVaultExportedAt != null
                    ? l10n.skillsStep2Status(
                        _formatMonthDay(snapshot.latestVaultExportedAt!),
                      )
                    : null);

          return Column(
            children: [
              _AppendixTopBar(
                onBack: () => Navigator.maybePop(context),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    26,
                    16,
                    36 + context.shellBottomInset,
                  ),
                  children: [
                    Text(
                      l10n.skillsTitle,
                      style: context
                          .yoursText(YoursTextRole.pageTitle)
                          .copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.68,
                            height: 1.1,
                          ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 14, bottom: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 26,
                          height: 2,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    Text(
                      l10n.skillsLead,
                      style: context
                          .yoursText(YoursTextRole.body)
                          .copyWith(fontSize: 16, height: 1.45),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'SKILL  yours-agent',
                      style: context.yoursMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.54,
                        color: palette.subtle,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _AppendixSection(
                      number: '01',
                      heading: 'WHAT IT DOES',
                      subheading: l10n.skillsSec1Sub,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _CapabilityRow(
                            index: '1.1',
                            title: l10n.skillsCap1Title,
                            desc: l10n.skillsCap1Desc,
                          ),
                          _Hairline(),
                          _CapabilityRow(
                            index: '1.2',
                            title: l10n.skillsCap2Title,
                            desc: l10n.skillsCap2Desc,
                          ),
                          _Hairline(),
                          _CapabilityRow(
                            index: '1.3',
                            title: l10n.skillsCap3Title,
                            desc: l10n.skillsCap3Desc,
                          ),
                          _Hairline(),
                          _CapabilityRow(
                            index: '1.4',
                            title: l10n.skillsCap4Title,
                            desc: l10n.skillsCap4Desc,
                          ),
                          _Hairline(),
                          _CapabilityRow(
                            index: '1.5',
                            title: l10n.skillsCap5Title,
                            desc: l10n.skillsCap5Desc,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.skillsFineNote,
                            style: context
                                .yoursText(YoursTextRole.bodyMuted)
                                .copyWith(fontSize: 12.5, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _AppendixSection(
                      number: '02',
                      heading: 'HOW TO USE',
                      subheading: l10n.skillsSec2Sub,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StepRow(
                            key: const ValueKey('skills-step-1'),
                            index: '2.1',
                            title: l10n.skillsStep1Title,
                            descRich: Text.rich(
                              TextSpan(
                                style: context
                                    .yoursText(YoursTextRole.bodyMuted)
                                    .copyWith(fontSize: 13.5, height: 1.45),
                                children: [
                                  TextSpan(text: l10n.skillsStep1DescPrefix),
                                  TextSpan(
                                    text: 'skills/yours-agent',
                                    style: context.yoursMono(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: palette.fg,
                                    ),
                                  ),
                                  TextSpan(text: l10n.skillsStep1DescSuffix),
                                ],
                              ),
                            ),
                            statusText:
                                step1Done ? l10n.skillsStep1Status : null,
                            actionLabel: _flashLinkCopied
                                ? l10n.serverCopied
                                : l10n.skillsStep1Action,
                            done: step1Done,
                            isNext: nextIndex == 0,
                            onAction: _copySkillsLink,
                          ),
                          _Hairline(),
                          _StepRow(
                            key: const ValueKey('skills-step-2'),
                            index: '2.2',
                            title: l10n.skillsStep2Title,
                            descText: l10n.skillsStep2Desc,
                            statusText: exportStatus,
                            actionLabel: l10n.skillsStep2Action,
                            done: step2Done,
                            isNext: nextIndex == 1,
                            busy: _exportBusy,
                            onAction: _exportVault,
                          ),
                          _Hairline(),
                          _StepRow(
                            key: const ValueKey('skills-step-3'),
                            index: '2.3',
                            title: l10n.skillsStep3Title,
                            descText: l10n.skillsStep3Desc,
                            statusText:
                                step3Done ? l10n.skillsStep3Status : null,
                            actionLabel: _flashPromptCopied
                                ? l10n.serverCopied
                                : l10n.skillsStep3Action,
                            done: step3Done,
                            isNext: nextIndex == 2,
                            onAction: _copyPrompt,
                            extra: _PromptBlock(
                              controller: _promptController,
                              activePreset: _activePreset,
                              onChanged: () =>
                                  setState(() => _activePreset = null),
                              onSelectPreset: _selectPreset,
                            ),
                          ),
                          _Hairline(),
                          _StepRow(
                            key: const ValueKey('skills-step-4'),
                            index: '2.4',
                            title: l10n.skillsStep4Title,
                            descText: l10n.skillsStep4Desc,
                            statusText: _importStatusMessage,
                            statusError: _importStatusError,
                            actionLabel: l10n.skillsStep4Action,
                            done: step4Done,
                            isNext: nextIndex == 3,
                            busy: _importBusy,
                            onAction: _importInbox,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.only(top: 14, bottom: 6),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: palette.border),
                        ),
                      ),
                      child: Text(
                        'AI PLANS AND ANALYZES.\nYOURS RECORDS REALITY.',
                        style: context.yoursMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.9,
                          letterSpacing: 1.76,
                          color: palette.subtle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatMonthDay(DateTime value) {
    final mm = value.month.toString().padLeft(2, '0');
    final dd = value.day.toString().padLeft(2, '0');
    return '$mm-$dd';
  }
}

class _AppendixTopBar extends StatelessWidget {
  const _AppendixTopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Container(
      color: palette.bg,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 50,
          padding: const EdgeInsets.only(left: 6, right: 18),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: Icon(
                  Icons.chevron_left_rounded,
                  size: 24,
                  color: palette.fg,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'YOURS / APPENDIX',
                style: context.yoursMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                ),
              ),
              const Spacer(),
              Text(
                'SKILLS',
                style: context.yoursMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.76,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppendixSection extends StatelessWidget {
  const _AppendixSection({
    required this.number,
    required this.heading,
    required this.subheading,
    required this.child,
  });

  final String number;
  final String heading;
  final String subheading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Container(
      padding: const EdgeInsets.only(top: 18),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            number,
            style: context.yoursMono(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.44,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            heading,
            style: context
                .yoursText(YoursTextRole.cardTitle)
                .copyWith(fontSize: 18, letterSpacing: 0.54),
          ),
          const SizedBox(height: 3),
          Text(
            subheading,
            style: context.yoursMono(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.98,
              color: palette.muted,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({
    required this.index,
    required this.title,
    required this.desc,
  });

  final String index;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 42,
            child: Text(
              index,
              style: context.yoursMono(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.82,
                color: palette.subtle,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context
                      .yoursText(YoursTextRole.cardTitle)
                      .copyWith(fontSize: 15, height: 1.33),
                ),
                const SizedBox(height: 1),
                Text(
                  desc,
                  style: context
                      .yoursText(YoursTextRole.bodyMuted)
                      .copyWith(fontSize: 13.5, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    super.key,
    required this.index,
    required this.title,
    this.descText,
    this.descRich,
    this.statusText,
    this.statusError = false,
    required this.actionLabel,
    required this.done,
    required this.isNext,
    this.busy = false,
    required this.onAction,
    this.extra,
  });

  final String index;
  final String title;
  final String? descText;
  final Widget? descRich;
  final String? statusText;
  final bool statusError;
  final String actionLabel;
  final bool done;
  final bool isNext;
  final bool busy;
  final VoidCallback onAction;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final pillColor = isNext ? palette.accent : palette.fg;
    final pillBorder = isNext ? palette.accent : palette.border;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  index,
                  style: context.yoursMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.82,
                    color: done ? palette.fg : palette.subtle,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context
                          .yoursText(YoursTextRole.cardTitle)
                          .copyWith(fontSize: 15, height: 1.33),
                    ),
                    const SizedBox(height: 1),
                    if (descRich != null)
                      descRich!
                    else if (descText != null)
                      Text(
                        descText!,
                        style: context
                            .yoursText(YoursTextRole.bodyMuted)
                            .copyWith(fontSize: 13.5, height: 1.45),
                      ),
                    if (statusText != null && statusText!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        statusText!,
                        style: context.yoursMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.66,
                          color: statusError ? palette.danger : palette.subtle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                enabled: !busy,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: busy ? 0.45 : 1.0,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: busy ? null : onAction,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: pillBorder),
                        ),
                        child: Text(
                          actionLabel,
                          style: context.yoursMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.48,
                            color: pillColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (extra != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 42),
              child: extra,
            ),
          ],
        ],
      ),
    );
  }
}

class _PromptBlock extends StatelessWidget {
  const _PromptBlock({
    required this.controller,
    required this.activePreset,
    required this.onChanged,
    required this.onSelectPreset,
  });

  final TextEditingController controller;
  final int? activePreset;
  final VoidCallback onChanged;
  final void Function(int index, String text) onSelectPreset;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final presets = [
      (l10n.skillsPresetCycle, l10n.skillsPresetCycleText),
      (l10n.skillsPresetLib, l10n.skillsPresetLibText),
      (l10n.skillsPresetBench, l10n.skillsPresetBenchText),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 9),
          padding: const EdgeInsets.fromLTRB(12, 2, 0, 2),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: palette.fg, width: 2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: context
                      .yoursText(YoursTextRole.body)
                      .copyWith(fontSize: 14, height: 1.55),
                  children: [
                    if (l10n.skillsPromptPrefix.isNotEmpty)
                      TextSpan(text: l10n.skillsPromptPrefix),
                    TextSpan(
                      text: r'$yours-agent',
                      style: context.yoursMono(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.fg,
                      ),
                    ),
                    TextSpan(text: l10n.skillsPromptMiddle),
                  ],
                ),
              ),
              TextField(
                key: const ValueKey('skills-prompt-input'),
                controller: controller,
                maxLines: null,
                textInputAction: TextInputAction.done,
                cursorColor: palette.fg,
                onChanged: (_) => onChanged(),
                style: context
                    .yoursText(YoursTextRole.body)
                    .copyWith(fontSize: 14, height: 1.55),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: 2),
                  border: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.subtle),
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.subtle),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.fg, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            for (var i = 0; i < presets.length; i++)
              GestureDetector(
                key: ValueKey('skills-preset-$i'),
                onTap: () => onSelectPreset(i, presets[i].$2),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: activePreset == i
                            ? palette.fg
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    presets[i].$1,
                    style: context.yoursMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.48,
                      color: activePreset == i ? palette.fg : palette.subtle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: context.yoursHairlineColor);
  }
}
