library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Button that requires pressing and holding for [duration] while a fill bar
/// sweeps left-to-right before firing [onComplete].
///
/// Releasing early animates the bar back, shakes horizontally, and temporarily
/// displays [holdHint]. For screen-reader accessibility (`accessibleNavigation`),
/// a semantic tap opens a confirmation dialog fallback.
class YoursHoldButton extends StatefulWidget {
  const YoursHoldButton({
    super.key,
    required this.label,
    required this.holdHint,
    required this.duration,
    required this.onComplete,
    this.danger = true,
    this.expand = true,
    this.enabled = true,
    this.busy = false,
    this.icon,
    this.confirmDialogTitle,
    this.confirmDialogMessage,
    this.confirmDialogActionLabel,
    this.confirmDialogCancelLabel,
  });

  final String label;
  final String holdHint;
  final Duration duration;
  final VoidCallback onComplete;
  final bool danger;
  final bool expand;
  final bool enabled;
  final bool busy;
  final IconData? icon;
  final String? confirmDialogTitle;
  final String? confirmDialogMessage;
  final String? confirmDialogActionLabel;
  final String? confirmDialogCancelLabel;

  @override
  State<YoursHoldButton> createState() => _YoursHoldButtonState();
}

class _YoursHoldButtonState extends State<YoursHoldButton>
    with TickerProviderStateMixin {
  late final AnimationController _fillController;
  late final AnimationController _shakeController;
  Timer? _hintTimer;
  int? _activePointer;
  Offset _downPosition = Offset.zero;
  bool _showingHint = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..addStatusListener(_handleFillStatus);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void didUpdateWidget(covariant YoursHoldButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _fillController.duration = widget.duration;
    }
    if ((!widget.enabled || widget.busy) && _activePointer != null) {
      _cancelHold(showHint: false);
    }
    if (!widget.busy && oldWidget.busy) {
      _completed = false;
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _fillController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  bool get _interactive => widget.enabled && !widget.busy;

  void _handleFillStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_completed) {
      _completed = true;
      _activePointer = null;
      _hintTimer?.cancel();
      if (_showingHint) {
        setState(() => _showingHint = false);
      }
      HapticFeedback.mediumImpact();
      widget.onComplete();
      if (mounted) {
        _fillController.value = 0;
        _completed = false;
      }
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!_interactive || _activePointer != null) {
      return;
    }
    _activePointer = event.pointer;
    _downPosition = event.position;
    _completed = false;
    _hintTimer?.cancel();
    if (_showingHint) {
      setState(() => _showingHint = false);
    }
    HapticFeedback.lightImpact();
    _fillController.forward(from: 0);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) {
      return;
    }
    if ((event.position - _downPosition).distance > 16.0) {
      _cancelHold(showHint: true);
    }
  }

  void _handlePointerUp(PointerEvent event) {
    if (event.pointer != _activePointer) {
      return;
    }
    if (_fillController.status == AnimationStatus.forward && !_completed) {
      _cancelHold(showHint: true);
    }
    _activePointer = null;
  }

  void _cancelHold({required bool showHint}) {
    _activePointer = null;
    if (_fillController.isAnimating || _fillController.value > 0) {
      final disableAnim = mounted && MediaQuery.disableAnimationsOf(context);
      if (disableAnim) {
        _fillController.value = 0;
      } else {
        _fillController.animateBack(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
    if (showHint && mounted) {
      final disableAnim = MediaQuery.disableAnimationsOf(context);
      if (!disableAnim) {
        _shakeController.forward(from: 0);
      }
      setState(() => _showingHint = true);
      _hintTimer?.cancel();
      _hintTimer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) {
          setState(() => _showingHint = false);
        }
      });
    }
  }

  Future<void> _openAccessibleDialog() async {
    if (!_interactive) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(widget.confirmDialogTitle ?? widget.label),
        content: Text(widget.confirmDialogMessage ?? widget.holdHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.confirmDialogCancelLabel ?? l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.yoursPalette.danger,
            ),
            child: Text(widget.confirmDialogActionLabel ?? widget.label),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final toneColor = widget.danger ? palette.danger : palette.fg;
    final fillColor = (widget.danger ? palette.danger : palette.accent)
        .withValues(alpha: 0.16);
    final displayText = _showingHint ? widget.holdHint : widget.label;
    final accessibleNav = MediaQuery.accessibleNavigationOf(context);

    final buttonBox = AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: _interactive ? 1.0 : 0.45,
      child: AnimatedBuilder(
        animation: Listenable.merge([_fillController, _shakeController]),
        builder: (context, child) {
          final shakeT = _shakeController.value;
          final dx = shakeT == 0
              ? 0.0
              : math.sin(shakeT * math.pi * 3.0) * (1.0 - shakeT) * 6.0;
          return Transform.translate(
            offset: Offset(dx, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border),
                ),
                child: SizedBox(
                  height: 50,
                  width: widget.expand ? double.infinity : null,
                  child: Stack(
                    fit: widget.expand
                        ? StackFit.expand
                        : StackFit.passthrough,
                    children: [
                      if (_fillController.value > 0)
                        Positioned.fill(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _fillController.value.clamp(0.0, 1.0),
                            child: ColoredBox(color: fillColor),
                          ),
                        ),
                      Center(child: child),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.busy)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: toneColor,
                  ),
                )
              else if (widget.icon != null)
                Icon(widget.icon, size: 18, color: toneColor),
              if (widget.busy || widget.icon != null) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  displayText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .yoursText(YoursTextRole.button)
                      .copyWith(color: toneColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _interactive,
      label: widget.label,
      hint: widget.holdHint,
      onTap: _interactive ? _openAccessibleDialog : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: accessibleNav && _interactive ? _openAccessibleDialog : null,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _handlePointerDown,
          onPointerMove: _handlePointerMove,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerUp,
          child: buttonBox,
        ),
      ),
    );
  }
}
