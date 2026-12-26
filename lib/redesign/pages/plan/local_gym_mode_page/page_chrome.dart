part of '../local_gym_mode_page.dart';

String _formatLocalGymDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final hours = duration.inHours;
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

String _formatRestMinutesSeconds(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = safe ~/ 60;
  final seconds = (safe % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

PreferredSizeWidget _localGymFallbackAppBar(
  BuildContext context,
  String title, {
  required LocalGymSessionController session,
  required VoidCallback onBack,
  required VoidCallback onEnd,
}) {
  final palette = context.yoursPalette;
  return AppBar(
    backgroundColor: palette.surface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    shape: Border(bottom: BorderSide(color: palette.border)),
    leading: IconButton(
      icon: Icon(Icons.arrow_back_ios_new_rounded, color: palette.fg),
      onPressed: onBack,
    ),
    title: Text(
      title,
      style: context
          .yoursText(YoursTextRole.body)
          .copyWith(color: palette.fg, fontWeight: FontWeight.w700),
    ),
    actions: [
      if (session.hasActions && !session.isFinished)
        IconButton(
          tooltip: context.l10n.workoutEnd,
          icon: Icon(Icons.close, color: palette.fg, size: 28),
          onPressed: session.isSaving ? null : onEnd,
        ),
    ],
  );
}

class _LocalGymTopBar extends StatelessWidget {
  const _LocalGymTopBar({
    required this.session,
    required this.title,
    required this.activeIndex,
    required this.onBack,
    required this.onTapRestPill,
    required this.onEnd,
  });

  final LocalGymSessionController session;
  final String title;
  final int activeIndex;
  final VoidCallback onBack;
  final VoidCallback onTapRestPill;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('gym-back-button'),
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: palette.fg, size: 20),
              onPressed: onBack,
            ),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context
                    .yoursText(YoursTextRole.cardTitle)
                    .copyWith(fontSize: 17, color: palette.fg),
              ),
            ),
            RepaintBoundary(
              child: ValueListenableBuilder<int>(
                valueListenable: session.clockTick,
                builder: (context, _, _) {
                  final showRestPill =
                      !session.isFinished &&
                      session.isResting &&
                      !session.isRestOvertime &&
                      session.restTargetFlat != activeIndex;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showRestPill) ...[
                        YoursGlassRestPill(
                          key: const ValueKey('gym-top-rest-pill'),
                          text: _formatRestMinutesSeconds(session.restRemainingSeconds),
                          onTap: onTapRestPill,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        _formatLocalGymDuration(session.elapsed),
                        key: const ValueKey('gym-elapsed-clock'),
                        textScaler: TextScaler.noScaling,
                        style: context.yoursText(YoursTextRole.time).copyWith(
                          fontSize: 15,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (!session.isFinished)
              IconButton(
                key: const ValueKey('gym-end-button'),
                tooltip: context.l10n.workoutEnd,
                icon: Icon(Icons.close_rounded, color: palette.fg, size: 24),
                onPressed: session.isSaving ? null : onEnd,
              )
            else
              const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}
