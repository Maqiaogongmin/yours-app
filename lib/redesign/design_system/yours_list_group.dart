library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/yours_components.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Solid grouped list card with 1px hairline separators between [children].
class YoursListGroup extends StatelessWidget {
  const YoursListGroup({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(vertical: 2),
    this.role = YoursSurfaceRole.card,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final YoursSurfaceRole role;

  @override
  Widget build(BuildContext context) {
    final radius = context.yoursRadius(YoursRadiusRole.card);
    return YoursSurfaceCard(
      role: role,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.yoursHairlineColor,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact grouped entry row matching the 62px editorial list aesthetic.
class YoursProfileRow extends StatelessWidget {
  const YoursProfileRow({
    super.key,
    required this.icon,
    required this.title,
    this.trailingValue,
    this.trailingNumeric = false,
    this.trailing,
    this.showChevron = true,
    this.onTap,
    this.iconTone = YoursTone.accent,
    this.iconMuted = false,
    this.minHeight = 62,
  });

  final IconData icon;
  final String title;
  final String? trailingValue;
  final bool trailingNumeric;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
  final YoursTone iconTone;
  final bool iconMuted;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final badgeFg = iconMuted ? palette.subtle : context.yoursTone(iconTone);
    final badgeBg = iconMuted
        ? palette.fg.withValues(alpha: 0.06)
        : (iconTone == YoursTone.accent
              ? palette.accentSoft
              : badgeFg.withValues(alpha: 0.14));
    final valueText = trailingValue?.trim();

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: badgeFg),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context
                    .yoursText(YoursTextRole.cardTitle)
                    .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            if (valueText != null && valueText.isNotEmpty) ...[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Text(
                  valueText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: trailingNumeric
                      ? context
                            .yoursText(YoursTextRole.time)
                            .copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: palette.muted,
                            )
                      : context
                            .yoursText(YoursTextRole.bodyMuted)
                            .copyWith(fontSize: 14),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ] else if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.subtle,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return row;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// 50px action button for bottom sheets ([YoursMorphSheet]).
class YoursSheetActionButton extends StatelessWidget {
  const YoursSheetActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.danger = false,
    this.busy = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool danger;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final active = enabled && !busy && onPressed != null;
    final fg = primary
        ? Colors.white
        : (danger ? palette.danger : palette.fg);
    final bg = primary ? palette.accent : palette.surface;

    return Semantics(
      button: true,
      enabled: active,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: enabled ? 1.0 : 0.4,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: active ? onPressed : null,
            child: Ink(
              height: 50,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
                border: primary ? null : Border.all(color: palette.border),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (busy)
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      )
                    else if (icon != null)
                      Icon(icon, size: 18, color: fg),
                    if (busy || icon != null) const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .yoursText(YoursTextRole.button)
                            .copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 48px compact action button inside Data Management cards.
class YoursDataActionButton extends StatelessWidget {
  const YoursDataActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.muted = false,
    this.running = false,
    this.dimmed = false,
    this.expand = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool muted;
  final bool running;
  final bool dimmed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final fg = primary
        ? Colors.white
        : (muted ? palette.subtle : palette.accent);
    final bg = primary
        ? palette.accent
        : context.yoursSurface(YoursSurfaceRole.elevated);
    final effectiveOpacity = dimmed ? 0.42 : 1.0;

    return Semantics(
      button: true,
      enabled: onTap != null && !running && !dimmed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: effectiveOpacity,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: (dimmed || running) ? null : onTap,
            child: Ink(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(15),
                border: primary ? null : Border.all(color: palette.border),
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (running)
                    SizedBox.square(
                      dimension: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  else
                    Icon(icon, size: 19, color: fg),
                  const SizedBox(width: 8),
                  if (expand)
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .yoursText(YoursTextRole.button)
                            .copyWith(fontSize: 14, color: fg),
                      ),
                    )
                  else
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .yoursText(YoursTextRole.button)
                          .copyWith(fontSize: 14, color: fg),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum YoursOutcomeTone { success, muted, danger }

/// Inline result feedback displayed directly inside a data management card
/// or workflow step instead of floating snackbars.
@immutable
class DataActionOutcome {
  const DataActionOutcome(
    this.message, {
    this.tone = YoursOutcomeTone.success,
    this.id = 0,
  });

  final String message;
  final YoursOutcomeTone tone;
  final int id;
}

/// Animated inline outcome text block that collapses cleanly when null,
/// auto-dismisses after 3.4s for success/muted outcomes, and stays visible for
/// danger errors. Tapping expands beyond 2 lines when truncated.
class YoursOutcomeLine extends StatefulWidget {
  const YoursOutcomeLine({
    super.key,
    required this.outcome,
    this.topSpacing = 12,
  });

  final DataActionOutcome? outcome;
  final double topSpacing;

  @override
  State<YoursOutcomeLine> createState() => _YoursOutcomeLineState();
}

class _YoursOutcomeLineState extends State<YoursOutcomeLine> {
  Timer? _dismissTimer;
  bool _visible = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _syncOutcome(widget.outcome);
  }

  @override
  void didUpdateWidget(covariant YoursOutcomeLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldOutcome = oldWidget.outcome;
    final nextOutcome = widget.outcome;
    if (oldOutcome?.id != nextOutcome?.id ||
        oldOutcome?.message != nextOutcome?.message ||
        oldOutcome?.tone != nextOutcome?.tone) {
      _syncOutcome(nextOutcome);
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _syncOutcome(DataActionOutcome? outcome) {
    _dismissTimer?.cancel();
    if (outcome == null || outcome.message.trim().isEmpty) {
      if (_visible || _expanded) {
        setState(() {
          _visible = false;
          _expanded = false;
        });
      }
      return;
    }
    setState(() {
      _visible = true;
      _expanded = false;
    });
    if (outcome.tone != YoursOutcomeTone.danger) {
      _dismissTimer = Timer(const Duration(milliseconds: 3400), () {
        if (mounted) {
          setState(() => _visible = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final outcome = widget.outcome;
    final palette = context.yoursPalette;
    final color = switch (outcome?.tone) {
      YoursOutcomeTone.danger => palette.danger,
      YoursOutcomeTone.muted => palette.muted,
      _ => palette.success,
    };
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final show = _visible && outcome != null && outcome.message.isNotEmpty;

    return AnimatedSize(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: const Cubic(0.2, 0.9, 0.3, 1),
      alignment: Alignment.topCenter,
      child: show
          ? Padding(
              padding: EdgeInsets.only(top: widget.topSpacing),
              child: GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Text(
                  outcome.message,
                  maxLines: _expanded ? null : 2,
                  overflow:
                      _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  style: context
                      .yoursText(YoursTextRole.bodyMuted)
                      .copyWith(fontWeight: FontWeight.w700, color: color),
                ),
              ),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }
}
