part of 'yours_workout_share_poster_page.dart';

class _CardAnchor extends SingleChildLayoutDelegate {
  _CardAnchor(this.layout) : super(relayout: layout.revision);

  final PosterLayout layout;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: kPosterWidth - kPosterInset * 2,
      maxHeight: kPosterHeight - PosterLayout.minGap * 2,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    layout.cardSize = childSize;
    return layout.resolvedTopLeft(childSize);
  }

  @override
  bool shouldRelayout(_CardAnchor oldDelegate) => oldDelegate.layout != layout;
}

class _RemovableElementTap extends StatelessWidget {
  const _RemovableElementTap({
    required this.elementKey,
    required this.justRestored,
    required this.semanticLabel,
    required this.hideHint,
    required this.onRemove,
    required this.child,
  });

  final GlobalKey elementKey;
  final bool justRestored;
  final String semanticLabel;
  final String hideHint;
  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final keyedChild = KeyedSubtree(key: elementKey, child: child);
    final animatedChild = (!justRestored || disableAnimations)
        ? keyedChild
        : TweenAnimationBuilder<double>(
            key: ValueKey<Object>(keyedChild.key!),
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOut,
            builder: (context, t, inner) {
              final sigma = (1 - t) * 4;
              Widget result = Opacity(opacity: t.clamp(0.0, 1.0), child: inner);
              if (sigma > 0.05) {
                result = ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: sigma,
                    sigmaY: sigma,
                    tileMode: ui.TileMode.clamp,
                  ),
                  child: result,
                );
              }
              return result;
            },
            child: keyedChild,
          );

    return Semantics(
      button: true,
      label: semanticLabel,
      onTapHint: hideHint,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRemove,
        child: animatedChild,
      ),
    );
  }
}

Widget _buildPosterStatsRow({
  required List<PosterElement> stats,
  required YoursWorkoutShareData data,
  required AppLocalizations l10n,
  required YoursPalette palette,
  required Map<PosterElement, GlobalKey> elementKeys,
  required PosterElement? recentlyRestored,
  required ValueChanged<PosterElement> onRemove,
}) {
  final items = <Widget>[
    for (final stat in stats)
      _buildSingleStat(
        stat: stat,
        data: data,
        l10n: l10n,
        palette: palette,
        elementKeys: elementKeys,
        recentlyRestored: recentlyRestored,
        onRemove: onRemove,
      ),
  ];
  if (items.length <= 3) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 12),
              items[i],
            ],
          ],
        ),
      ),
    );
  }
  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Wrap(spacing: 12, runSpacing: 6, children: items),
  );
}

Widget _buildSingleStat({
  required PosterElement stat,
  required YoursWorkoutShareData data,
  required AppLocalizations l10n,
  required YoursPalette palette,
  required Map<PosterElement, GlobalKey> elementKeys,
  required PosterElement? recentlyRestored,
  required ValueChanged<PosterElement> onRemove,
}) {
  final (value, unit, label) = switch (stat) {
    PosterElement.volume => (
        formatYoursWholeNumber(data.totalVolume.round()),
        l10n.workoutUnitKg,
        l10n.sharePosterTotalVolume,
      ),
    PosterElement.sets => (
        '${data.setCount}',
        l10n.homeMetricSetsUnit,
        l10n.sharePosterSetCount,
      ),
    PosterElement.exercises => (
        '${data.exerciseCount}',
        l10n.sharePosterExercisesUnit,
        l10n.sharePosterExerciseCount,
      ),
    PosterElement.freeRecords => (
        '${data.freeRecordCount}',
        l10n.homeMetricItemsUnit,
        l10n.sharePosterFreeRecord,
      ),
    PosterElement.duration => (
        '${data.duration.inMinutes}',
        l10n.homeMetricMinutesUnit,
        l10n.sharePosterDuration,
      ),
    _ => ('', '', ''),
  };

  return _RemovableElementTap(
    elementKey: elementKeys[stat]!,
    justRestored: recentlyRestored == stat,
    semanticLabel: label,
    hideHint: l10n.sharePosterHideElement,
    onRemove: () => onRemove(stat),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontFamily: 'RobotoCondensed',
            fontSize: 22,
            height: 1.0,
            fontVariations: const <FontVariation>[FontVariation('wght', 800)],
            color: palette.fg,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          unit,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: palette.muted,
          ),
        ),
      ],
    ),
  );
}

Map<CustomSemanticsAction, VoidCallback> _buildCardCornerSemantics({
  required AppLocalizations l10n,
  required PosterLayout layout,
}) {
  final size = layout.cardSize;
  final topY = math.max(kPosterInset, kPosterHeight - size.height - kPosterInset);
  final rightX = math.max(kPosterInset, kPosterWidth - size.width - kPosterInset);
  return <CustomSemanticsAction, VoidCallback>{
    CustomSemanticsAction(label: l10n.sharePosterMoveTopLeft): () =>
        layout.updateAnchor(Offset(kPosterInset, topY), size),
    CustomSemanticsAction(label: l10n.sharePosterMoveTopRight): () =>
        layout.updateAnchor(Offset(rightX, topY), size),
    CustomSemanticsAction(label: l10n.sharePosterMoveBottomLeft): () =>
        layout.updateAnchor(const Offset(kPosterInset, kPosterInset), size),
    CustomSemanticsAction(label: l10n.sharePosterMoveBottomRight): () =>
        layout.updateAnchor(Offset(rightX, kPosterInset), size),
  };
}
