part of 'yours_workout_share_poster_page.dart';

class _GlassSaveButton extends StatefulWidget {
  const _GlassSaveButton({
    required this.busy,
    required this.done,
    required this.disabled,
    required this.onPressed,
  });

  final bool busy;
  final bool done;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  State<_GlassSaveButton> createState() => _GlassSaveButtonState();
}

class _GlassSaveButtonState extends State<_GlassSaveButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  final _shadow = useYoursGlassRasterCache ? YoursGlassCache() : null;
  late final AnimationController _dipCtrl;

  @override
  void initState() {
    super.initState();
    _dipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    if (widget.busy) {
      _dipCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(_GlassSaveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy && !_dipCtrl.isAnimating) {
      _dipCtrl.repeat();
    } else if (!widget.busy && _dipCtrl.isAnimating) {
      _dipCtrl.stop();
      _dipCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    _dipCtrl.dispose();
    _shadow?.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final l10n = context.l10n;
    final tier = YoursGlassTier.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = !widget.disabled && !widget.busy && !widget.done;

    final semanticLabel = widget.done
        ? l10n.sharePosterSavedSemantics
        : (widget.busy
            ? l10n.sharePosterSaving
            : (widget.disabled
                ? l10n.sharePosterSaveNeedPhoto
                : l10n.sharePosterSaveSemantics));

    final iconBox = SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedBuilder(
            animation: _dipCtrl,
            builder: (context, child) {
              final dy = math.sin(_dipCtrl.value * math.pi) * 3.0;
              return Transform.translate(offset: Offset(0, dy), child: child);
            },
            child: AnimatedOpacity(
              opacity: widget.done ? 0.0 : 1.0,
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: AnimatedScale(
                scale: widget.done ? 0.4 : 1.0,
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: Icon(Icons.download_rounded, size: 20, color: palette.fg),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: widget.done ? 1.0 : 0.0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: AnimatedRotation(
              turns: widget.done ? 0.0 : -0.2,
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 420),
              curve: const Cubic(0.2, 1.4, 0.4, 1),
              child: AnimatedScale(
                scale: widget.done ? 1.0 : 0.4,
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: const Cubic(0.2, 1.4, 0.4, 1),
                child: Icon(Icons.check_rounded, size: 20, color: palette.success),
              ),
            ),
          ),
        ],
      ),
    );

    final content = SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 0, 17, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            iconBox,
            const SizedBox(width: 6),
            Text(
              l10n.sharePosterSaveShort,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: palette.fg,
              ),
            ),
          ],
        ),
      ),
    );

    _shadow?.scale = MediaQuery.devicePixelRatioOf(context);
    final shell = tier == YoursGlassTier.off
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: glass.edge),
            ),
            child: content,
          )
        : CustomPaint(
            painter: YoursOuterShadowPainter(
              cache: _shadow,
              radius: 20,
              color: Colors.black.withValues(alpha: 0.40),
              blur: 20,
              dy: 10,
              spread: -12,
              opacity: 1.0,
            ),
            foregroundPainter: _SaveButtonRimPainter(
              rim: glass.rim,
              edge: glass.edge,
              leftTint: palette.accent.withValues(alpha: 0.48),
              rightTint: glass.chromaticRight.withValues(alpha: 0.40),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: glass.chip,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      glass.fillTop,
                      glass.fillMid,
                      glass.fillBottom,
                    ],
                  ),
                ),
                child: content,
              ),
            ),
          );

    return Semantics(
      button: true,
      enabled: !widget.disabled,
      label: semanticLabel,
      child: Opacity(
        opacity: widget.disabled ? 0.42 : 1.0,
        child: GestureDetector(
          key: const ValueKey<String>('share-save-button'),
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled
              ? (_) {
                  setState(() => _pressed = false);
                  widget.onPressed();
                }
              : null,
          onTapCancel: () {
            if (_pressed) {
              setState(() => _pressed = false);
            }
          },
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 150),
            curve: const Cubic(0.22, 1, 0.36, 1),
            child: shell,
          ),
        ),
      ),
    );
  }
}

class _SaveButtonRimPainter extends CustomPainter {
  const _SaveButtonRimPainter({
    required this.rim,
    required this.edge,
    required this.leftTint,
    required this.rightTint,
  });

  final Color rim;
  final Color edge;
  final Color leftTint;
  final Color rightTint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 1), Paint()..color = rim);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 2, 4, size.height - 4),
      Paint()
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2.5)
        ..color = leftTint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - 4, 2, 4, size.height - 4),
      Paint()
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2.5)
        ..color = rightTint,
    );
    canvas.restore();
    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_SaveButtonRimPainter oldDelegate) {
    return oldDelegate.rim != rim ||
        oldDelegate.edge != edge ||
        oldDelegate.leftTint != leftTint ||
        oldDelegate.rightTint != rightTint;
  }
}
