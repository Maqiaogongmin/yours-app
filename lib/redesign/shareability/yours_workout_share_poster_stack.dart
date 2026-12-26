part of 'yours_workout_share_poster_page.dart';

const SpringDescription _kPosterBrowseSpring = SpringDescription(
  mass: 1,
  stiffness: 300,
  damping: 17,
);

class _PosterStack extends StatefulWidget {
  const _PosterStack({
    required this.data,
    required this.kinds,
    required this.frontIndex,
    required this.layouts,
    required this.exportKeys,
    required this.elementKeys,
    required this.recentlyRestored,
    required this.photoPath,
    required this.isZoomed,
    required this.hasFromRect,
    required this.routeAnim,
    required this.glintTokens,
    required this.savePulseToken,
    required this.onFrontIndexChanged,
    required this.onRemoveElement,
    required this.onPickPhoto,
    required this.onToggleZoom,
    required this.onExitZoom,
  });

  final YoursWorkoutShareData data;
  final List<PosterKind> kinds;
  final int frontIndex;
  final Map<PosterKind, PosterLayout> layouts;
  final Map<PosterKind, GlobalKey> exportKeys;
  final Map<PosterKind, Map<PosterElement, GlobalKey>> elementKeys;
  final Map<PosterKind, PosterElement?> recentlyRestored;
  final String? photoPath;
  final bool isZoomed;
  final bool hasFromRect;
  final Animation<double> routeAnim;
  final Map<PosterKind, int> glintTokens;
  final int savePulseToken;
  final ValueChanged<int> onFrontIndexChanged;
  final void Function(PosterKind kind, PosterElement element) onRemoveElement;
  final VoidCallback onPickPhoto;
  final VoidCallback onToggleZoom;
  final VoidCallback onExitZoom;

  @override
  State<_PosterStack> createState() => _PosterStackState();
}

class _PosterStackState extends State<_PosterStack> with TickerProviderStateMixin {
  late final AnimationController _posCtrl;
  late final AnimationController _zoomCtrl;
  late final AnimationController _spreadCtrl;
  late final AnimationController _snapCtrl;
  late final ValueNotifier<int> _frontNotifier;
  late final ValueNotifier<double> _scaleNotifier;
  late final Map<PosterKind, GlobalKey> _boundaryKeys;
  final _staticBacks = SnapshotController(allowSnapshotting: true);
  Timer? _spreadTimer;
  ui.Image? _shadow;
  bool _zoomingIn = true;
  bool _dragging = false;
  bool _cardTouched = false;
  double _dragStartPos = 0;
  double _dragDx = 0;
  double _baseScale = 1.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _staticBacks.clear();
    _shadow?.dispose();
    _shadow = _paintSlotShadow(context.yoursPalette);
  }

  void _clearStaticBacks() {
    _staticBacks.clear();
  }

  @override
  void initState() {
    super.initState();
    yoursRimRefractionReady.addListener(_clearStaticBacks);
    _frontNotifier = ValueNotifier<int>(widget.frontIndex);
    _scaleNotifier = ValueNotifier<double>(_baseScale);
    _boundaryKeys = {for (final k in widget.kinds) k: GlobalKey()};
    _posCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.frontIndex.toDouble(),
    );
    _zoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
      reverseDuration: const Duration(milliseconds: 420),
      value: widget.isZoomed ? 1 : 0,
    );
    _spreadCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.hasFromRect ? 0 : 1,
    );
    _snapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    widget.routeAnim.addStatusListener(_onRouteStatusChanged);
    if (widget.hasFromRect) {
      _spreadTimer = Timer(const Duration(milliseconds: 300), () {
        if (!mounted || widget.routeAnim.status == AnimationStatus.reverse) {
          return;
        }
        if (MediaQuery.disableAnimationsOf(context)) {
          _spreadCtrl.value = 1;
        } else {
          _spreadCtrl.animateTo(
            1,
            duration: const Duration(milliseconds: 410),
            curve: const Cubic(0.31, 2.34, 0.64, 1),
          );
        }
      });
    }
  }

  @override
  void didUpdateWidget(_PosterStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeAnim != widget.routeAnim) {
      oldWidget.routeAnim.removeStatusListener(_onRouteStatusChanged);
      widget.routeAnim.addStatusListener(_onRouteStatusChanged);
    }
    _frontNotifier.value = widget.frontIndex;
    _scaleNotifier.value = _baseScale * (widget.isZoomed ? kPosterZoomScale : 1.0);
    if (oldWidget.frontIndex != widget.frontIndex && !_dragging) {
      _animateToTarget(widget.frontIndex);
    }
    if (oldWidget.isZoomed != widget.isZoomed) {
      _zoomingIn = widget.isZoomed;
      if (MediaQuery.disableAnimationsOf(context)) {
        _zoomCtrl.value = widget.isZoomed ? 1 : 0;
      } else if (widget.isZoomed) {
        HapticFeedback.selectionClick();
        _zoomCtrl.forward();
      } else {
        _zoomCtrl.reverse();
      }
    }
    if (oldWidget.savePulseToken != widget.savePulseToken &&
        widget.savePulseToken > 0 &&
        !MediaQuery.disableAnimationsOf(context)) {
      _snapCtrl.forward(from: 0);
    }
  }

  void _onRouteStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.reverse || !widget.hasFromRect || !mounted) {
      return;
    }
    _spreadTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _spreadCtrl.value = 0;
    } else {
      _spreadCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    yoursRimRefractionReady.removeListener(_clearStaticBacks);
    widget.routeAnim.removeStatusListener(_onRouteStatusChanged);
    _spreadTimer?.cancel();
    _shadow?.dispose();
    _staticBacks.dispose();
    _frontNotifier.dispose();
    _scaleNotifier.dispose();
    _posCtrl.dispose();
    _zoomCtrl.dispose();
    _spreadCtrl.dispose();
    _snapCtrl.dispose();
    super.dispose();
  }

  void _animateToTarget(int targetIndex, {double velocity = 0}) {
    if (widget.kinds.length <= 1) {
      _posCtrl.value = 0;
      return;
    }
    final current = _posCtrl.value;
    final target = targetIndex.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _posCtrl.value = target;
      return;
    }
    _posCtrl.animateWith(
      SpringSimulation(_kPosterBrowseSpring, current, target, velocity),
    );
  }

  void _handleDragStart(DragStartDetails details) {
    if (widget.kinds.length <= 1 || _cardTouched) {
      return;
    }
    if (widget.isZoomed) {
      widget.onExitZoom();
    }
    _dragging = true;
    _dragStartPos = _posCtrl.value;
    _dragDx = 0;
    _posCtrl.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_dragging) {
      return;
    }
    _dragDx += details.delta.dx;
    final atEnd = (widget.frontIndex == 0 && _dragDx > 0) ||
        (widget.frontIndex == widget.kinds.length - 1 && _dragDx < 0);
    final damp = atEnd ? 0.18 : 0.55;
    _posCtrl.value = _dragStartPos - (_dragDx * damp) / 56.0;
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_dragging) {
      return;
    }
    _dragging = false;
    final count = widget.kinds.length;
    final vx = details.primaryVelocity ?? 0;
    final moved = _dragDx * 0.55;
    var target = widget.frontIndex;
    if (moved < -28 || vx < -300) {
      target = (widget.frontIndex + 1).clamp(0, count - 1);
    } else if (moved > 28 || vx > 300) {
      target = (widget.frontIndex - 1).clamp(0, count - 1);
    }
    final velocity = (-vx / 56.0).clamp(-10.0, 10.0);
    _animateToTarget(target, velocity: velocity);
    if (target != widget.frontIndex) {
      widget.onFrontIndexChanged(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = widget.kinds.length;
    final frontKind = widget.kinds[widget.frontIndex];
    final kindLabel = switch (frontKind) {
      PosterKind.date => l10n.sharePosterKindDate,
      PosterKind.mood => l10n.sharePosterKindMood,
      PosterKind.photo => l10n.sharePosterKindPhoto,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final baseScale = computePosterBaseScale(constraints.biggest);
        if (_baseScale != baseScale) {
          _baseScale = baseScale;
          _scaleNotifier.value = _baseScale * (widget.isZoomed ? kPosterZoomScale : 1.0);
        }

        final cachedPosters = List<Widget>.generate(count, (i) {
          final kind = widget.kinds[i];
          final isFront = i == widget.frontIndex;
          final poster = RepaintBoundary(
            key: _boundaryKeys[kind],
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  left: -_slotShadowInset,
                  top: -_slotShadowInset,
                  right: -_slotShadowInset,
                  bottom: -_slotShadowInset,
                  child: IgnorePointer(
                    child: RawImage(image: _shadow, fit: BoxFit.fill),
                  ),
                ),
                _SharePosterView(
                  data: widget.data,
                  kind: kind,
                  snapshot: !isFront &&
                          kind != PosterKind.mood &&
                          (kind != PosterKind.photo || widget.photoPath == null) &&
                          widget.recentlyRestored[kind] == null
                      ? _staticBacks
                      : null,
                  posterIndex: i,
                  layout: widget.layouts[kind]!,
                  exportKey: widget.exportKeys[kind]!,
                  frontIndexListenable: _frontNotifier,
                  stackScaleListenable: _scaleNotifier,
                  photoPath: widget.photoPath,
                  glintToken: widget.glintTokens[kind] ?? 0,
                  elementKeys: widget.elementKeys[kind]!,
                  recentlyRestored: widget.recentlyRestored[kind],
                  onRemoveElement: (el) => widget.onRemoveElement(kind, el),
                  onPickPhoto: widget.onPickPhoto,
                  onToggleZoom: widget.onToggleZoom,
                  onCardTouchChanged: (active) => _cardTouched = active,
                ),
              ],
            ),
          );
          if (isFront) {
            return poster;
          }
          return ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.isZoomed
                  ? widget.onToggleZoom
                  : () => widget.onFrontIndexChanged(i),
              child: AbsorbPointer(child: poster),
            ),
          );
        });

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: _handleDragStart,
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          onHorizontalDragCancel: () {
            if (_dragging) {
              _dragging = false;
              _animateToTarget(widget.frontIndex);
            }
          },
          onTap: widget.isZoomed ? widget.onToggleZoom : null,
          child: Semantics(
            container: true,
            label: l10n.sharePosterPosterIndex(kindLabel, widget.frontIndex + 1, count),
            onIncrease: widget.frontIndex < count - 1
                ? () => widget.onFrontIndexChanged(widget.frontIndex + 1)
                : null,
            onDecrease: widget.frontIndex > 0
                ? () => widget.onFrontIndexChanged(widget.frontIndex - 1)
                : null,
            child: SizedBox.expand(
              child: AnimatedBuilder(
                animation: Listenable.merge([_posCtrl, _zoomCtrl, _spreadCtrl, _snapCtrl]),
                builder: (context, _) {
                  final zoomE = const Cubic(0.22, 1, 0.36, 1).transform(_zoomCtrl.value);
                  final snapV = _snapCtrl.value;
                  final snapScale = !_snapCtrl.isAnimating && snapV == 0
                      ? 1.0
                      : (snapV <= 0.35
                          ? ui.lerpDouble(1.0, 0.975, snapV / 0.35)!
                          : ui.lerpDouble(0.975, 1.0, (snapV - 0.35) / 0.65)!);
                  final pos = _posCtrl.value;
                  final indices = List<int>.generate(count, (i) => i)
                    ..sort((a, b) => (b - pos).abs().compareTo((a - pos).abs()));

                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      for (final i in indices)
                        _TransformedPosterSlot(
                          slot: StackSlot.at(i - pos),
                          isFront: i == widget.frontIndex,
                          baseScale: baseScale,
                          zoomE: zoomE,
                          zoomCtrlValue: _zoomCtrl.value,
                          zoomingIn: _zoomingIn,
                          zoomAnimating: _zoomCtrl.isAnimating,
                          snapScale: snapScale,
                          spread: _spreadCtrl.value,
                          child: cachedPosters[i],
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
