part of '../local_gym_mode_page.dart';

class _GymScrubberSection extends StatelessWidget {
  const _GymScrubberSection({
    required this.session,
    required this.deck,
    required this.activeExerciseIndex,
    required this.nearestIndex,
    required this.totalSets,
    required this.statusColorFor,
    required this.onScrubDrag,
    required this.onScrubCommit,
    required this.onStepSemantic,
  });

  final LocalGymSessionController session;
  final DeckPosition deck;
  final int activeExerciseIndex;
  final int nearestIndex;
  final int totalSets;
  final Color Function(GymSetStatus status) statusColorFor;
  final ValueChanged<double> onScrubDrag;
  final ValueChanged<int> onScrubCommit;
  final ValueChanged<int> onStepSemantic;

  @override
  Widget build(BuildContext context) {
    final sets = session.flatSets;
    return ValueListenableBuilder<int>(
      valueListenable: session.clockTick,
      builder: (context, _, _) => YoursWorkoutScrubber(
        positionListenable: deck.anim,
        positionValue: () => deck.value,
        setsPerExercise: session.setsPerExercise,
        exerciseLabels: [
          for (final action in session.actions) localizedExerciseName(context, action.name),
        ],
        activeExerciseIndex: activeExerciseIndex,
        segmentStateAt: (i) {
          if (session.isFlatDone(i)) {
            return ScrubberSegmentState.done;
          }
          if (session.isResting && !session.isRestOvertime && session.restTargetFlat == i) {
            return ScrubberSegmentState.resting;
          }
          if (i == session.expectedFlat) {
            return ScrubberSegmentState.expected;
          }
          return ScrubberSegmentState.pending;
        },
        statusColorAt: (i) => statusColorFor(session.statusOf(i)),
        restProgressFraction: session.restProgressFraction,
        tooltipTextBuilder: (i) {
          final ref = sets[i];
          final name = localizedExerciseName(context, session.actions[ref.exerciseIndex].name);
          return context.l10n.workoutScrubberTip(name, ref.setIndex);
        },
        semanticLabel: context.l10n.workoutScrubberSemantic,
        semanticValueBuilder: (i) {
          final ref = sets[i];
          final name = localizedExerciseName(context, session.actions[ref.exerciseIndex].name);
          return '${context.l10n.workoutScrubberTip(name, ref.setIndex)} (${i + 1}/$totalSets)';
        },
        onScrubDrag: onScrubDrag,
        onScrubCommit: onScrubCommit,
        onStepSemantic: onStepSemantic,
      ),
    );
  }
}
