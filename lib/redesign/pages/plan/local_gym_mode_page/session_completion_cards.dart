part of '../local_gym_mode_page.dart';

class _LocalGymSummaryCard extends StatelessWidget {
  const _LocalGymSummaryCard({
    required this.session,
    required this.sessionNoteCtrl,
    required this.mood,
    required this.onMoodChanged,
    required this.onUndoCurrentSet,
    required this.onFinishSession,
  });

  final LocalGymSessionController session;
  final TextEditingController sessionNoteCtrl;
  final WorkoutMood? mood;
  final ValueChanged<WorkoutMood?> onMoodChanged;
  final VoidCallback onUndoCurrentSet;
  final Future<void> Function({bool openPoster}) onFinishSession;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return YoursGlassSurface(
      radius: kYoursWorkoutCardRadius,
      tint: palette.success,
      live: true,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.workoutComplete,
              style: context
                  .yoursText(YoursTextRole.pageTitle)
                  .copyWith(fontSize: 26, fontWeight: FontWeight.w800, color: palette.fg),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.workoutCompletedMixedSummary(
                session.actions.length,
                session.completedStandardSetCount,
                session.completedFreeRecordCount,
              ),
              style: context
                  .yoursText(YoursTextRole.body)
                  .copyWith(fontSize: 14, color: palette.muted),
            ),
            const SizedBox(height: 16),
            YoursMoodPicker(value: mood, onChanged: onMoodChanged),
            const SizedBox(height: 12),
            _LocalGymSessionNoteField(controller: sessionNoteCtrl),
            const SizedBox(height: 18),
            if (session.canUndoSet) ...[
              YoursDangerAction(
                label: context.l10n.workoutUndoLastReturnLog,
                onPressed: session.isSaving ? null : onUndoCurrentSet,
              ),
              const SizedBox(height: 10),
            ],
            YoursPrimaryAction(
              label: context.l10n.workoutFinishSave,
              onPressed: session.isSaving ? null : () => onFinishSession(),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: session.isSaving ? null : () => onFinishSession(openPoster: true),
              icon: const Icon(Icons.ios_share_outlined),
              label: Text(context.l10n.sharePosterCreate),
            ),
          ],
        ),
      ),
    );
  }
}
