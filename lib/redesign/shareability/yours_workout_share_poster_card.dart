part of 'yours_workout_share_poster_page.dart';

class _PosterGlassCard extends StatefulWidget {
  const _PosterGlassCard({
    required this.data,
    required this.layout,
    required this.background,
    required this.posterIndex,
    required this.frontIndexListenable,
    required this.stackScaleListenable,
    required this.tier,
    required this.elementKeys,
    required this.recentlyRestored,
    required this.onRemove,
    required this.onTouchChanged,
  });

  final YoursWorkoutShareData data;
  final PosterLayout layout;
  final Widget background;
  final int posterIndex;
  final ValueListenable<int> frontIndexListenable;
  final ValueListenable<double> stackScaleListenable;
  final YoursGlassTier tier;
  final Map<PosterElement, GlobalKey> elementKeys;
  final PosterElement? recentlyRestored;
  final ValueChanged<PosterElement> onRemove;
  final ValueChanged<bool> onTouchChanged;

  @override
  State<_PosterGlassCard> createState() => _PosterGlassCardState();
}

class _PosterGlassCardState extends State<_PosterGlassCard> {
  bool _dragging = false;
  final _shadow = useYoursGlassRasterCache ? YoursGlassCache() : null;
  ui.FragmentShader? _shader;
  Size? _shaderSize;
  double? _shaderDpr;

  @override
  void dispose() {
    _shadow?.clear();
    _shader?.dispose();
    super.dispose();
  }

  bool get _isFront => widget.frontIndexListenable.value == widget.posterIndex;

  ui.ImageFilter _buildCardFilter(Size cardSize, double dpr) {
    final blur = ui.ImageFilter.blur(
      sigmaX: 3,
      sigmaY: 3,
      tileMode: ui.TileMode.clamp,
    );
    if (widget.tier != YoursGlassTier.full ||
        !isYoursRimRefractionReady ||
        cardSize.isEmpty) {
      return blur;
    }
    if (_shader == null || _shaderSize != cardSize || _shaderDpr != dpr) {
      _shader?.dispose();
      _shader = createYoursRimRefractionShader(
        cardSize,
        dpr,
        radius: math.min(kPosterRadius, cardSize.height / 2),
        band: 18,
        shift: 14,
      );
      _shaderSize = cardSize;
      _shaderDpr = dpr;
    }
    return ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(_shader!),
      inner: blur,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final l10n = context.l10n;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ListenableBuilder(
      listenable: widget.layout.revision,
      builder: (context, _) {
        final layout = widget.layout;
        final visibleDate = layout.isVisible(PosterElement.date);
        final visibleName = layout.isVisible(PosterElement.name) &&
            widget.data.displayTitle.isNotEmpty;
        final visibleStats =
            widget.data.statElements.where(layout.isVisible).toList();
        final visibleNote = layout.isVisible(PosterElement.note) &&
            widget.data.note.trim().isNotEmpty;
        final allHidden =
            !visibleDate && !visibleName && visibleStats.isEmpty && !visibleNote;

        final weekdays = l10n.homeWeekdays.split(RegExp(r'[,、]'));
        final weekday =
            weekdays[(widget.data.date.weekday - 1).clamp(0, weekdays.length - 1)]
                .trim();
        final dateLabel = l10n.sharePosterDateLabel(
          widget.data.date.year,
          widget.data.date.month,
          widget.data.date.day,
          weekday,
        );

        final content = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 312),
          child: AnimatedSize(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: const Cubic(0.2, 0.8, 0.2, 1),
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (visibleDate)
                    _wrapElement(
                      PosterElement.date,
                      l10n.sharePosterDate,
                      Text(
                        dateLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: palette.muted,
                        ),
                      ),
                    ),
                  if (visibleName)
                    Padding(
                      padding: EdgeInsets.only(top: visibleDate ? 3 : 0),
                      child: _wrapElement(
                        PosterElement.name,
                        l10n.sharePosterWorkoutName,
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            widget.data.displayTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: palette.fg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (visibleStats.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _buildPosterStatsRow(
                        stats: visibleStats,
                        data: widget.data,
                        l10n: l10n,
                        palette: palette,
                        elementKeys: widget.elementKeys,
                        recentlyRestored: widget.recentlyRestored,
                        onRemove: widget.onRemove,
                      ),
                    ),
                  if (visibleNote)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _wrapElement(
                        PosterElement.note,
                        l10n.sharePosterNote,
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            widget.data.note.trim(),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: palette.fg.withValues(alpha: 0.84),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        final radius = BorderRadius.circular(kPosterRadius);
        final cardBody = Stack(
          children: <Widget>[
            Positioned.fill(
              child: ClipRRect(
                borderRadius: radius,
                child: widget.tier == YoursGlassTier.off
                    ? ColoredBox(color: glass.dayCardSolid)
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final cardSize = constraints.biggest;
                          final topLeft = layout.resolvedTopLeft(cardSize);
                          return Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              ImageFiltered(
                                imageFilter: _buildCardFilter(cardSize, dpr),
                                child: ClipRect(
                                  child: OverflowBox(
                                    minWidth: kPosterWidth,
                                    maxWidth: kPosterWidth,
                                    minHeight: kPosterHeight,
                                    maxHeight: kPosterHeight,
                                    alignment: Alignment.topLeft,
                                    child: Transform.translate(
                                      offset: -topLeft,
                                      child: SizedBox(
                                        width: kPosterWidth,
                                        height: kPosterHeight,
                                        child: widget.background,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ColoredBox(color: glass.dayCardTint),
                            ],
                          );
                        },
                      ),
              ),
            ),
            content,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: YoursGlassRimStrokePainter(
                    radius: kPosterRadius,
                    rim: glass.rim,
                    edge: glass.edge,
                  ),
                ),
              ),
            ),
          ],
        );

        _shadow?.scale = _PosterWeatherScope.maybeOf(context)!.exportPixelRatio;
        final shadowed = CustomPaint(
          painter: YoursOuterShadowPainter(
            cache: layout.revision.value == 0 && !_dragging
                ? context.findAncestorStateOfType<_YoursWorkoutSharePosterPageState>()?._cardShadow
                : _shadow,
            radius: kPosterRadius,
            color: glass.dayCardShadow,
            blur: _dragging ? 46 : 40,
            dy: _dragging ? 34 : 26,
            spread: _dragging ? -24 : glass.dayCardSpread,
            opacity: widget.tier == YoursGlassTier.off ? 0.0 : 1.0,
          ),
          child: cardBody,
        );

        final interactiveCard = Semantics(
          customSemanticsActions: _buildCardCornerSemantics(
            l10n: l10n,
            layout: layout,
          ),
          child: Listener(
            onPointerDown: allHidden
                ? null
                : (_) {
                    if (_isFront) {
                      widget.onTouchChanged(true);
                    }
                  },
            onPointerUp: (_) => widget.onTouchChanged(false),
            onPointerCancel: (_) => widget.onTouchChanged(false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: allHidden
                  ? null
                  : (_) {
                      if (!_isFront) {
                        return;
                      }
                      HapticFeedback.selectionClick();
                      setState(() => _dragging = true);
                    },
              onPanUpdate: allHidden
                  ? null
                  : (details) {
                      if (!_isFront) {
                        return;
                      }
                      final scale = widget.stackScaleListenable.value *
                          (_dragging ? 1.03 : 1.0);
                      final delta =
                          Offset(details.delta.dx, -details.delta.dy) / scale;
                      layout.updateAnchor(layout.anchor + delta, layout.cardSize);
                    },
              onPanEnd: (_) {
                if (_dragging) {
                  setState(() => _dragging = false);
                }
              },
              onPanCancel: () {
                if (_dragging) {
                  setState(() => _dragging = false);
                }
              },
              child: shadowed,
            ),
          ),
        );

        return IgnorePointer(
          ignoring: allHidden,
          child: AnimatedOpacity(
            opacity: allHidden ? 0.0 : 1.0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 250),
            child: AnimatedScale(
              scale: allHidden ? 0.92 : (_dragging ? 1.03 : 1.0),
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: const Cubic(0.2, 1.3, 0.4, 1),
              child: interactiveCard,
            ),
          ),
        );
      },
    );
  }

  Widget _wrapElement(PosterElement element, String label, Widget child) {
    return _RemovableElementTap(
      elementKey: widget.elementKeys[element]!,
      justRestored: widget.recentlyRestored == element,
      semanticLabel: label,
      hideHint: context.l10n.sharePosterHideElement,
      onRemove: () {
        if (_isFront) {
          widget.onRemove(element);
        }
      },
      child: child,
    );
  }
}
