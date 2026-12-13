library;

import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Single-select pill chip group with optional inline custom value entry.
class YoursChoiceChips extends StatefulWidget {
  const YoursChoiceChips({
    super.key,
    required this.presets,
    required this.value,
    required this.onChanged,
    this.labelBuilder,
    this.customHint,
    this.addSemanticLabel,
    this.allowCustom = true,
  });

  final List<String> presets;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String Function(String raw)? labelBuilder;
  final String? customHint;
  final String? addSemanticLabel;
  final bool allowCustom;

  @override
  State<YoursChoiceChips> createState() => _YoursChoiceChipsState();
}

class _YoursChoiceChipsState extends State<YoursChoiceChips> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _adding) {
      _commitCustom();
    }
  }

  void _startAdding() {
    setState(() {
      _adding = true;
      _controller.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _adding) {
        _focusNode.requestFocus();
      }
    });
  }

  void _commitCustom() {
    if (!_adding) {
      return;
    }
    final trimmed = _controller.text.trim();
    setState(() {
      _adding = false;
      _controller.clear();
    });
    if (trimmed.isEmpty) {
      return;
    }
    final normalized = trimmed.toLowerCase();
    for (final preset in widget.presets) {
      final presetLabel = widget.labelBuilder?.call(preset) ?? preset;
      if (preset.toLowerCase() == normalized ||
          presetLabel.toLowerCase() == normalized) {
        widget.onChanged(preset);
        return;
      }
    }
    final current = widget.value?.trim();
    if (current != null && current.toLowerCase() == normalized) {
      widget.onChanged(current);
      return;
    }
    widget.onChanged(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final active = widget.value?.trim() ?? '';
    final hasCustomActive =
        active.isNotEmpty && !widget.presets.contains(active);
    final items = <String>[
      ...widget.presets,
      if (hasCustomActive) active,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          _ChipPill(
            label: widget.labelBuilder?.call(item) ?? item,
            selected: item == active,
            onTap: () => widget.onChanged(item == active ? null : item),
          ),
        if (widget.allowCustom)
          if (_adding)
            SizedBox(
              width: 92,
              height: 34,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                textInputAction: TextInputAction.done,
                cursorColor: palette.accent,
                style: context
                    .yoursText(YoursTextRole.body)
                    .copyWith(fontSize: 14, fontWeight: FontWeight.w700, height: 1.1),
                onSubmitted: (_) => _commitCustom(),
                decoration: InputDecoration(
                  hintText: widget.customHint,
                  hintStyle: context
                      .yoursText(YoursTextRole.bodyMuted)
                      .copyWith(fontSize: 13, color: palette.subtle),
                  filled: true,
                  fillColor: palette.elevated,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: palette.accent, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: palette.accent, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: palette.accent, width: 1.5),
                  ),
                ),
              ),
            )
          else
            Semantics(
              button: true,
              label: widget.addSemanticLabel ?? '＋',
              child: GestureDetector(
                onTap: _startAdding,
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    '＋',
                    style: context
                        .yoursText(YoursTextRole.bodyMuted)
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w700, height: 1.0),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _ChipPill extends StatelessWidget {
  const _ChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? palette.accentSoft : palette.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? palette.accent : palette.border,
                width: selected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .yoursText(
                        YoursTextRole.body,
                        tone: selected ? YoursTone.accent : null,
                      )
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w700, height: 1.0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
