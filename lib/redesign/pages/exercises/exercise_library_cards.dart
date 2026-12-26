part of 'exercise_library_page.dart';

class _PartSection extends StatelessWidget {
  const _PartSection({
    required this.group,
    required this.expanded,
    required this.searchQuery,
    required this.highlightId,
    required this.deletingIds,
    required this.rowKeyFor,
    required this.onToggle,
    required this.onTapExercise,
  });

  final ExercisePartGroup group;
  final bool expanded;
  final String searchQuery;
  final int? highlightId;
  final Set<int> deletingIds;
  final GlobalKey? Function(CustomExerciseModel exercise) rowKeyFor;
  final VoidCallback onToggle;
  final ValueChanged<CustomExerciseModel> onTapExercise;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final partLabel = group.partKey.isEmpty
        ? context.l10n.exerciseUncategorized
        : localizedExerciseCategory(context, group.partKey);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: expanded,
          label: partLabel,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('exercise-part-${group.partKey}'),
              onTap: onToggle,
              child: SizedBox(
                height: 54,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          partLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context
                              .yoursText(YoursTextRole.cardTitle)
                              .copyWith(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          begin: expanded ? palette.fg : palette.subtle,
                          end: expanded ? palette.fg : palette.subtle,
                        ),
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        builder: (context, color, _) => Text(
                          '${group.exercises.length}',
                          style: context
                              .yoursText(YoursTextRole.time)
                              .copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      AnimatedRotation(
                        turns: expanded ? 0.25 : 0.0,
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 320),
                        curve: const Cubic(0.2, 0.9, 0.2, 1),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: palette.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 360),
          curve: const Cubic(0.2, 0.9, 0.2, 1),
          alignment: Alignment.topCenter,
          child: expanded
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < group.exercises.length; i++)
                      _ExerciseRow(
                        key: rowKeyFor(group.exercises[i]),
                        exercise: group.exercises[i],
                        searchQuery: searchQuery,
                        isLast: i == group.exercises.length - 1,
                        highlighted:
                            highlightId != null &&
                            group.exercises[i].id == highlightId,
                        deleting:
                            group.exercises[i].id != null &&
                            deletingIds.contains(group.exercises[i].id),
                        onTap: () => onTapExercise(group.exercises[i]),
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    super.key,
    required this.exercise,
    required this.searchQuery,
    required this.isLast,
    required this.highlighted,
    required this.deleting,
    required this.onTap,
  });

  final CustomExerciseModel exercise;
  final String searchQuery;
  final bool isLast;
  final bool highlighted;
  final bool deleting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final title = _exerciseDisplayTitle(context, exercise);
    final builtIn = localizedBuiltInExercise(context, exercise);
    final rawEq = exercise.equipment.trim();
    final equip = rawEq.isEmpty
        ? ''
        : (builtIn?.equipment ?? localizedExerciseCategory(context, rawEq));

    final row = Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('exercise-row-${exercise.id ?? exercise.syncId}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          color: highlighted
              ? palette.accentSoft
              : Colors.transparent,
          padding: EdgeInsets.fromLTRB(18, 9, 18, isLast ? 16 : 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: _HighlightedExerciseName(
                  text: title,
                  query: searchQuery,
                ),
              ),
              if (equip.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text(
                  equip,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .yoursText(YoursTextRole.bodyMuted)
                      .copyWith(fontSize: 12, color: palette.subtle),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return AnimatedSize(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: const Cubic(0.4, 0, 0.2, 1),
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 220),
        opacity: deleting ? 0.0 : 1.0,
        child: deleting
            ? const SizedBox(width: double.infinity, height: 0)
            : row,
      ),
    );
  }
}

class _HighlightedExerciseName extends StatelessWidget {
  const _HighlightedExerciseName({
    required this.text,
    required this.query,
  });

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final baseStyle = context
        .yoursText(YoursTextRole.body)
        .copyWith(fontSize: 15, fontWeight: FontWeight.w500, height: 1.35);
    final q = query.trim();
    if (q.isEmpty) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQ = q.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQ, start);
      if (index < 0) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start)));
        }
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + q.length),
          style: baseStyle.copyWith(
            backgroundColor: palette.accentSoft,
            color: palette.accent,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = index + q.length;
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _QuickCreateRow extends StatelessWidget {
  const _QuickCreateRow({
    required this.query,
    required this.onTap,
  });

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('exercise-quick-create'),
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Icon(Icons.add_rounded, size: 19, color: palette.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.exerciseCreateInline(query),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .yoursText(YoursTextRole.button, tone: YoursTone.accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseThumb extends StatelessWidget {
  const _ExerciseThumb({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final cacheExtent = (54 * MediaQuery.devicePixelRatioOf(context) * 2).ceil();
    return Container(
      width: 54,
      height: 54,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Image(
        image: ResizeImage(
          FileImage(File(path)),
          width: cacheExtent,
          height: cacheExtent,
          policy: ResizeImagePolicy.fit,
        ),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}
