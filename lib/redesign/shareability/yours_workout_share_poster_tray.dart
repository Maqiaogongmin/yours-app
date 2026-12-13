part of 'yours_workout_share_poster_page.dart';

class _RemovedTray extends StatelessWidget {
  const _RemovedTray({
    required this.posterCount,
    required this.frontIndex,
    required this.hidden,
    required this.chipKeys,
    required this.pendingFlyElement,
    required this.justLandedElement,
    required this.onRestore,
  });

  final int posterCount;
  final int frontIndex;
  final Set<PosterElement> hidden;
  final Map<PosterElement, GlobalKey> chipKeys;
  final PosterElement? pendingFlyElement;
  final PosterElement? justLandedElement;
  final ValueChanged<PosterElement> onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.yoursPalette;
    final visibleChips = PosterElement.values.where(hidden.contains).toList();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 76),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (posterCount > 1)
              Padding(
                padding: EdgeInsets.only(bottom: visibleChips.isEmpty ? 0 : 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (var i = 0; i < posterCount; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 6),
                      AnimatedContainer(
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        width: i == frontIndex ? 16 : 5,
                        height: 5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: palette.fg.withValues(alpha: i == frontIndex ? 0.65 : 0.22),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.start,
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final element in visibleChips)
                  _RemovedElementChip(
                    key: ValueKey<String>('share-tray-chip-${element.name}'),
                    chipKey: chipKeys[element]!,
                    label: _elementLabel(l10n, element),
                    hiddenWhileFlying: pendingFlyElement == element,
                    animateIn: !disableAnimations && justLandedElement == element,
                    dropDown: element == PosterElement.brand,
                    palette: palette,
                    restoreSemanticLabel: l10n.sharePosterRestoreElement(
                      _elementLabel(l10n, element),
                    ),
                    onTap: () => onRestore(element),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RemovedElementChip extends StatelessWidget {
  const _RemovedElementChip({
    super.key,
    required this.chipKey,
    required this.label,
    required this.hiddenWhileFlying,
    required this.animateIn,
    required this.dropDown,
    required this.palette,
    required this.restoreSemanticLabel,
    required this.onTap,
  });

  final GlobalKey chipKey;
  final String label;
  final bool hiddenWhileFlying;
  final bool animateIn;
  final bool dropDown;
  final YoursPalette palette;
  final String restoreSemanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pill = KeyedSubtree(
      key: chipKey,
      child: Semantics(
        button: true,
        label: restoreSemanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 30,
            padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.fg.withValues(alpha: 0.14)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(Icons.add_rounded, size: 14, color: palette.muted),
              ],
            ),
          ),
        ),
      ),
    );

    if (hiddenWhileFlying) {
      return Opacity(opacity: 0.0, child: pill);
    }
    if (!animateIn) {
      return pill;
    }
    if (dropDown) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        builder: (context, t, child) {
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, ui.lerpDouble(-12, 0, t)!),
              child: child,
            ),
          );
        },
        child: pill,
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: const Cubic(0.2, 1.4, 0.4, 1),
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: ui.lerpDouble(0.6, 1.0, t),
            child: child,
          ),
        );
      },
      child: pill,
    );
  }
}

String _elementLabel(AppLocalizations l10n, PosterElement element) {
  return switch (element) {
    PosterElement.brand => l10n.sharePosterBrandPill,
    PosterElement.date => l10n.sharePosterDate,
    PosterElement.name => l10n.sharePosterWorkoutName,
    PosterElement.volume => l10n.sharePosterTotalVolume,
    PosterElement.sets => l10n.sharePosterSetCount,
    PosterElement.exercises => l10n.sharePosterExerciseCount,
    PosterElement.freeRecords => l10n.sharePosterFreeRecord,
    PosterElement.duration => l10n.sharePosterDuration,
    PosterElement.note => l10n.sharePosterNote,
  };
}

class _PosterTopBar extends StatelessWidget {
  const _PosterTopBar({
    required this.busy,
    required this.done,
    required this.saveDisabled,
    required this.onClose,
    required this.onSave,
  });

  final bool busy;
  final bool done;
  final bool saveDisabled;
  final VoidCallback onClose;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
      child: SizedBox(
        height: 46,
        child: Row(
          children: <Widget>[
            Semantics(
              button: true,
              label: l10n.sharePosterBackSemantics,
              child: IconButton(
                key: const ValueKey<String>('share-close-button'),
                onPressed: onClose,
                icon: Icon(Icons.chevron_left_rounded, size: 30, color: palette.fg),
              ),
            ),
            const Spacer(),
            _GlassSaveButton(
              busy: busy,
              done: done,
              disabled: saveDisabled,
              onPressed: onSave,
            ),
          ],
        ),
      ),
    );
  }
}
