part of '../local_gym_mode_page.dart';

class _LocalGymGlassSetCard extends StatelessWidget {
  const _LocalGymGlassSetCard({
    required this.session,
    required this.data,
    required this.editable,
    required this.isFrontLive,
    required this.showShadow,
    this.shadowOpacity = 1.0,
    this.contentOpacity = 1.0,
    required this.isRestingHere,
    required this.sheenTriggerId,
    required this.empty,
    required this.weightCtrl,
    required this.repsCtrl,
    required this.freeWeightCtrl,
    required this.freeDurationCtrl,
    required this.onReplaceCurrentExercise,
    required this.onOpenNoteSheet,
    required this.onOpenCardMenu,
    required this.onAdjustRest,
    required this.onSkipRest,
    required this.onInputChanged,
  });

  final LocalGymSessionController session;
  final GymSetCardData data;
  final bool editable;
  final bool isFrontLive;
  final bool showShadow;
  final double shadowOpacity;
  final double contentOpacity;
  final bool isRestingHere;
  final int sheenTriggerId;
  final bool empty;
  final TextEditingController weightCtrl;
  final TextEditingController repsCtrl;
  final TextEditingController freeWeightCtrl;
  final TextEditingController freeDurationCtrl;
  final VoidCallback onReplaceCurrentExercise;
  final VoidCallback onOpenNoteSheet;
  final VoidCallback onOpenCardMenu;
  final ValueChanged<int> onAdjustRest;
  final VoidCallback onSkipRest;
  final VoidCallback onInputChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final tint = switch (data.status) {
      GymSetStatus.done => palette.success,
      GymSetStatus.expected => palette.accent,
      GymSetStatus.pending => palette.subtle,
    };
    if (empty) {
      return YoursGlassSurface(
        radius: kYoursWorkoutCardRadius,
        tint: tint,
        live: isFrontLive,
        empty: true,
        showShadow: showShadow,
        shadowOpacity: shadowOpacity,
        child: const SizedBox.expand(),
      );
    }
    final weightController = data.isFreeRecord ? freeWeightCtrl : weightCtrl;
    final secondaryController = data.isFreeRecord ? freeDurationCtrl : repsCtrl;
    final secondaryText = data.isFreeRecord ? data.durationText : data.repsText;
    final noteDisplay = editable ? session.currentSetNote : data.noteText;

    final cardBody = LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 36 ? constraints.maxHeight - 36 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: editable ? onReplaceCurrentExercise : null,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        localizedExerciseName(context, data.action.name),
                                        maxLines: 1,
                                        style: context.yoursText(YoursTextRole.pageTitle).copyWith(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          color: palette.fg,
                                          height: 1.12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 30,
                                height: 30,
                                child: IconButton(
                                  key: editable ? const ValueKey('gym-card-menu') : null,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: editable ? onOpenCardMenu : null,
                                  icon: Icon(
                                    Icons.more_horiz_rounded,
                                    size: 20,
                                    color: palette.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${data.setIndex}',
                                textScaler: TextScaler.noScaling,
                                style: context.yoursTextStyles.workoutNumber.copyWith(
                                  fontSize: 62,
                                  height: 1.0,
                                  color: palette.fg,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                context.l10n.workoutSetOfTotal(data.targetSets),
                                textScaler: TextScaler.noScaling,
                                style: context.yoursText(YoursTextRole.time).copyWith(
                                  fontSize: 18,
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          YoursWorkoutStepperField(
                            label: context.l10n.workoutWeight,
                            unit: context.l10n.workoutUnitKg,
                            editable: editable,
                            readOnlyText: data.weightText,
                            step: 2.5,
                            decimal: true,
                            controller: editable ? weightController : null,
                            fieldKey: editable ? const ValueKey('gym-weight-input') : null,
                            minusKey: editable ? const ValueKey('gym-weight-minus') : null,
                            plusKey: editable ? const ValueKey('gym-weight-plus') : null,
                            onChanged: onInputChanged,
                          ),
                          const SizedBox(height: 16),
                          YoursWorkoutStepperField(
                            label: data.isFreeRecord
                                ? context.l10n.workoutElapsed
                                : context.l10n.homeReps,
                            unit: data.isFreeRecord
                                ? context.l10n.workoutUnitSeconds
                                : context.l10n.workoutUnitReps,
                            editable: editable,
                            readOnlyText: secondaryText,
                            step: data.isFreeRecord ? 15 : 1,
                            decimal: false,
                            controller: editable ? secondaryController : null,
                            fieldKey: editable
                                ? ValueKey(
                                    data.isFreeRecord ? 'gym-duration-input' : 'gym-reps-input',
                                  )
                                : null,
                            minusKey: editable
                                ? ValueKey(
                                    data.isFreeRecord ? 'gym-duration-minus' : 'gym-reps-minus',
                                  )
                                : null,
                            plusKey: editable
                                ? ValueKey(
                                    data.isFreeRecord ? 'gym-duration-plus' : 'gym-reps-plus',
                                  )
                                : null,
                            onChanged: onInputChanged,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      YoursWorkoutNoteStrip(
                        key: editable ? const ValueKey('gym-note-trigger') : null,
                        noteText: noteDisplay,
                        emptyLabel: context.l10n.workoutAddNote,
                        onTap: editable ? onOpenNoteSheet : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          );

    return YoursGlassSurface(
      radius: kYoursWorkoutCardRadius,
      tint: tint,
      live: isFrontLive,
      empty: empty,
      showShadow: showShadow,
      shadowOpacity: shadowOpacity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(opacity: contentOpacity, child: RepaintBoundary(child: cardBody)),
          Positioned.fill(
            child: YoursRestLayers(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  YoursWorkoutRestFrostOverlay(
                    durationSeconds: editable ? session.restPlannedSeconds : 0,
                    active: isRestingHere,
                    isFront: isFrontLive,
                    opacity: contentOpacity,
                    clockTick: isRestingHere ? session.clockTick : null,
                    remainingFraction: () => session.restRemainingFraction,
                  ),
                  if (isRestingHere)
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 14,
                      child: YoursWorkoutRestControlBar(
                        isFront: isFrontLive,
                        opacity: contentOpacity,
                        clockTick: session.clockTick,
                        countdownText: () =>
                            _formatRestMinutesSeconds(session.restRemainingSeconds),
                        skipLabel: context.l10n.workoutRestSkipShort,
                        minusLabel: context.l10n.workoutLessRest15,
                        plusLabel: context.l10n.workoutMoreRest15,
                        onAdjust: onAdjustRest,
                        onSkip: onSkipRest,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: YoursWorkoutSheenOverlay(
              triggerId: sheenTriggerId,
              radius: kYoursWorkoutCardRadius,
            ),
          ),
        ],
      ),
    );
  }
}
