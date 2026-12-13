part of 'yours_workout_share_poster_page.dart';

Rect? _globalRectOf(GlobalKey? key) {
  final box = key?.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return null;
  }
  return box.localToGlobal(Offset.zero) & box.size;
}

OverlayEntry _buildFlyOverlayEntry({
  required AnimationController controller,
  required String label,
  required Color textColor,
  required Rect sourceRect,
  required Rect targetRect,
}) {
  const curve = Cubic(0.5, 0, 0.3, 1);
  return OverlayEntry(
    builder: (context) => AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = curve.transform(controller.value);
        final left = ui.lerpDouble(sourceRect.left, targetRect.left, t)!;
        final top = ui.lerpDouble(sourceRect.top, targetRect.top, t)!;
        final targetScale =
            (targetRect.height / math.max(1.0, sourceRect.height)).clamp(0.4, 1.0);
        final scale = ui.lerpDouble(1.0, targetScale, t)!;
        return Positioned(
          left: left,
          top: top,
          child: IgnorePointer(
            child: Opacity(
              opacity: ui.lerpDouble(1.0, 0.15, t)!,
              child: Transform.scale(
                alignment: Alignment.topLeft,
                scale: scale,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

(Offset, double) _computePosterMorphTransform({
  required GlobalKey stackAreaKey,
  required Rect? fromRect,
  required double t,
  required bool disableAnimations,
}) {
  if (fromRect == null || disableAnimations || t >= 0.999) {
    return (Offset.zero, 1.0);
  }
  final stackBox = stackAreaKey.currentContext?.findRenderObject() as RenderBox?;
  if (stackBox == null || !stackBox.hasSize) {
    final ease = const Cubic(0.22, 1, 0.36, 1).transform(t);
    return (Offset.zero, ui.lerpDouble(0.86, 1.0, ease)!);
  }
  final stackCenter = stackBox.localToGlobal(stackBox.size.center(Offset.zero));
  final baseScale = computePosterBaseScale(stackBox.size);
  final startScale = (fromRect.width / (kPosterWidth * baseScale)).clamp(0.45, 1.15);
  final ease = const Cubic(0.22, 1, 0.36, 1).transform(t);
  return (
    Offset.lerp(fromRect.center - stackCenter, Offset.zero, ease)!,
    ui.lerpDouble(startScale, 1.0, ease)!,
  );
}

class _PosterPageBody extends StatefulWidget {
  const _PosterPageBody({
    required this.routeAnim,
    required this.fromRect,
    required this.disableAnimations,
    required this.isZoomed,
    required this.saveDisabled,
    required this.saving,
    required this.savedDone,
    required this.stackAreaKey,
    required this.data,
    required this.kinds,
    required this.frontIndex,
    required this.layouts,
    required this.exportKeys,
    required this.elementKeys,
    required this.chipKeys,
    required this.recentlyRestored,
    required this.photoPath,
    required this.glintTokens,
    required this.savePulseToken,
    required this.pendingFlyElement,
    required this.justLandedElement,
    required this.onClose,
    required this.onSave,
    required this.onFrontIndexChanged,
    required this.onRemoveElement,
    required this.onRestoreElement,
    required this.onPickPhoto,
    required this.onToggleZoom,
  });

  final Animation<double> routeAnim;
  final Rect? fromRect;
  final bool disableAnimations;
  final bool isZoomed;
  final bool saveDisabled;
  final bool saving;
  final bool savedDone;
  final GlobalKey stackAreaKey;
  final YoursWorkoutShareData data;
  final List<PosterKind> kinds;
  final int frontIndex;
  final Map<PosterKind, PosterLayout> layouts;
  final Map<PosterKind, GlobalKey> exportKeys;
  final Map<PosterKind, Map<PosterElement, GlobalKey>> elementKeys;
  final Map<PosterKind, Map<PosterElement, GlobalKey>> chipKeys;
  final Map<PosterKind, PosterElement?> recentlyRestored;
  final String? photoPath;
  final Map<PosterKind, int> glintTokens;
  final int savePulseToken;
  final PosterElement? pendingFlyElement;
  final PosterElement? justLandedElement;
  final VoidCallback onClose;
  final VoidCallback onSave;
  final ValueChanged<int> onFrontIndexChanged;
  final void Function(PosterKind, PosterElement) onRemoveElement;
  final ValueChanged<PosterElement> onRestoreElement;
  final VoidCallback onPickPhoto;
  final VoidCallback onToggleZoom;

  @override
  State<_PosterPageBody> createState() => _PosterPageBodyState();
}

class _PosterPageBodyState extends State<_PosterPageBody> {
  CurvedAnimation? _bgCurve;
  CurvedAnimation? _chromeCurve;
  CurvedAnimation? _backdropCurve;

  @override
  void initState() {
    super.initState();
    _syncCurves();
  }

  @override
  void didUpdateWidget(_PosterPageBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeAnim != widget.routeAnim ||
        oldWidget.fromRect != widget.fromRect ||
        oldWidget.disableAnimations != widget.disableAnimations) {
      _syncCurves();
    }
  }

  @override
  void dispose() {
    _disposeCurves();
    super.dispose();
  }

  void _disposeCurves() {
    _bgCurve?.dispose();
    _chromeCurve?.dispose();
    _backdropCurve?.dispose();
    _bgCurve = null;
    _chromeCurve = null;
    _backdropCurve = null;
  }

  void _syncCurves() {
    _disposeCurves();
    if (widget.fromRect != null && !widget.disableAnimations) {
      _bgCurve = CurvedAnimation(
        parent: widget.routeAnim,
        curve: const Interval(0.0, 0.43, curve: Curves.easeOut),
      );
      _chromeCurve = CurvedAnimation(
        parent: widget.routeAnim,
        curve: const Interval(0.39, 1.0, curve: Curves.easeOut),
      );
      _backdropCurve = CurvedAnimation(
        parent: widget.routeAnim,
        curve: const Interval(0.14, 0.82, curve: Curves.easeOut),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.yoursGlass;
    final hasFrom = widget.fromRect != null;
    final animateFrom = hasFrom && !widget.disableAnimations;
    final bgAnim = _bgCurve ?? widget.routeAnim;
    final chromeAnim = _chromeCurve ?? widget.routeAnim;
    final backdropFade =
        _backdropCurve ?? const AlwaysStoppedAnimation<double>(1.0);

    final frontKind = widget.kinds[widget.frontIndex];
    final frontLayout = widget.layouts[frontKind]!;
    final screenSize = MediaQuery.sizeOf(context);
    final isTabletLandscape =
        screenSize.shortestSide >= 700 && screenSize.width > screenSize.height;

    final stackChild = _PosterStack(
      data: widget.data,
      kinds: widget.kinds,
      frontIndex: widget.frontIndex,
      layouts: widget.layouts,
      exportKeys: widget.exportKeys,
      elementKeys: widget.elementKeys,
      recentlyRestored: widget.recentlyRestored,
      photoPath: widget.photoPath,
      isZoomed: widget.isZoomed,
      hasFromRect: hasFrom,
      routeAnim: widget.routeAnim,
      backdropFade: backdropFade,
      glintTokens: widget.glintTokens,
      savePulseToken: widget.savePulseToken,
      onFrontIndexChanged: widget.onFrontIndexChanged,
      onRemoveElement: widget.onRemoveElement,
      onPickPhoto: widget.onPickPhoto,
      onToggleZoom: widget.onToggleZoom,
      onExitZoom: () {
        if (widget.isZoomed) {
          widget.onToggleZoom();
        }
      },
    );

    final topBarChild = _PosterTopBar(
      busy: widget.saving,
      done: widget.savedDone,
      saveDisabled: widget.saveDisabled,
      onClose: widget.onClose,
      onSave: widget.onSave,
    );

    final trayChild = ListenableBuilder(
      listenable: frontLayout.revision,
      builder: (context, _) => _RemovedTray(
        posterCount: widget.kinds.length,
        frontIndex: widget.frontIndex,
        hidden: frontLayout.hidden,
        chipKeys: widget.chipKeys[frontKind]!,
        pendingFlyElement: widget.pendingFlyElement,
        justLandedElement: widget.justLandedElement,
        onRestore: widget.onRestoreElement,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: bgAnim,
            child: IgnorePointer(child: ColoredBox(color: glass.shareBg)),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                _animatedChrome(chromeAnim, animateFrom, topBarChild),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: isTabletLandscape ? 520 : double.infinity,
                      height: double.infinity,
                      child: KeyedSubtree(
                        key: widget.stackAreaKey,
                        child: AnimatedBuilder(
                          animation: widget.routeAnim,
                          child: stackChild,
                          builder: (context, child) {
                            final morph = _computePosterMorphTransform(
                              stackAreaKey: widget.stackAreaKey,
                              fromRect: widget.fromRect,
                              t: widget.routeAnim.value,
                              disableAnimations: widget.disableAnimations,
                            );
                            final m = Matrix4.identity()
                              ..translateByDouble(morph.$1.dx, morph.$1.dy, 0.0, 1.0)
                              ..scaleByDouble(morph.$2, morph.$2, 1.0, 1.0);
                            return Transform(
                              alignment: Alignment.center,
                              transform: m,
                              child: child,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                _animatedChrome(chromeAnim, animateFrom, trayChild),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _animatedChrome(
    Animation<double> anim,
    bool slideDown,
    Widget child,
  ) {
    if (!slideDown) {
      return FadeTransition(opacity: anim, child: child);
    }
    return FadeTransition(
      opacity: anim,
      child: AnimatedBuilder(
        animation: anim,
        child: child,
        builder: (context, inner) {
          final dy = ui.lerpDouble(-8, 0, anim.value)!;
          return Transform.translate(offset: Offset(0, dy), child: inner);
        },
      ),
    );
  }
}

extension _PosterPageHelpers on _YoursWorkoutSharePosterPageState {
  void _dismissFlyOverlay() {
    final existing = _flyOverlay;
    _flyOverlay = null;
    existing?.remove();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _cycleFront(int delta) {
    if (_isZoomed || _kinds.length <= 1) {
      return;
    }
    _setFrontIndex(
      ((_frontIndex + delta) % _kinds.length + _kinds.length) % _kinds.length,
    );
  }

  void _handleClose() {
    if (_isZoomed) {
      _setZoomed(false);
      return;
    }
    Navigator.of(context).maybePop();
  }
}
