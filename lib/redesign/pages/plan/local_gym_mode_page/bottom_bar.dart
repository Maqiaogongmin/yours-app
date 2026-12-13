part of '../local_gym_mode_page.dart';

class _GymBottomBar extends StatelessWidget {
  const _GymBottomBar({
    required this.session,
    required this.activeIndex,
    required this.controlsEnabled,
    required this.pulseTriggerId,
    required this.onPrimaryPressed,
  });

  final LocalGymSessionController session;
  final int activeIndex;
  final bool controlsEnabled;
  final int pulseTriggerId;
  final VoidCallback onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    final sets = session.flatSets;
    if (sets.isEmpty) {
      return const SizedBox.shrink();
    }
    final cur = activeIndex.clamp(0, sets.length - 1);
    final data = session.cardDataFor(cur);

    final YoursWorkoutPrimaryButtonTone tone;
    final String buttonLabel;

    if (data.isDone) {
      tone = YoursWorkoutPrimaryButtonTone.edit;
      buttonLabel = session.isSaving
          ? context.l10n.homeSaving
          : context.l10n.workoutUpdateSetAction(data.setIndex);
    } else {
      tone = YoursWorkoutPrimaryButtonTone.accent;
      buttonLabel = session.isSaving
          ? context.l10n.homeSaving
          : (data.isFreeRecord
              ? context.l10n.workoutCompleteFreeRecord
              : context.l10n.workoutCompleteSetAction(data.setIndex));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: YoursWorkoutPrimaryButton(
        key: const ValueKey('gym-primary-button'),
        label: buttonLabel,
        tone: tone,
        enabled: controlsEnabled,
        pulseTriggerId: pulseTriggerId,
        onPressed: onPrimaryPressed,
      ),
    );
  }
}
