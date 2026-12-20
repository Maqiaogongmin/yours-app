import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/harmony_sqlite.dart' show isHarmonyOS;
import 'package:yours/redesign/data/custom_exercise_models.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/redesign_data_refresh.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/built_in_exercise_localizations.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/localization/localized_error.dart';
import 'package:yours/redesign/pages/plan/exercise_picker_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_session_controller.dart';
import 'package:yours/redesign/shareability/yours_workout_share_poster_page.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

part 'local_gym_mode_page/replacement_action_sheet.dart';
part 'local_gym_mode_page/replacement_flow.dart';
part 'local_gym_mode_page/session_header_cards.dart';
part 'local_gym_mode_page/session_log_card.dart';
part 'local_gym_mode_page/session_completion_cards.dart';
part 'local_gym_mode_page/session_fields.dart';
part 'local_gym_mode_page/session_actions.dart';
part 'local_gym_mode_page/session_sheets.dart';
part 'local_gym_mode_page/scrubber_section.dart';
part 'local_gym_mode_page/deck_stage.dart';
part 'local_gym_mode_page/bottom_bar.dart';
part 'local_gym_mode_page/input_bindings.dart';
part 'local_gym_mode_page/page_chrome.dart';

class LocalGymModePage extends StatefulWidget {
  final LocalTrainingPlanModel plan;
  final LocalTrainingDayModel? day;

  const LocalGymModePage({super.key, required this.plan, this.day});

  @override
  State<LocalGymModePage> createState() => _LocalGymModePageState();
}

class _LocalGymModePageState extends State<LocalGymModePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final LocalGymSessionController _session = LocalGymSessionController.instance;

  final _inputs = _LocalGymInputBindings();
  final _sessionNoteCtrl = TextEditingController();
  late final DeckPosition _deck;
  late final ValueNotifier<int> _visualNearest;

  String? _startError;
  WorkoutMood? _sessionMood;
  int _lastHandledCompletedEventId = 0;
  int? _sheenFlat;
  int _sheenTriggerId = 0;
  int _readyPulseTriggerId = 0;
  bool _wasRestOvertime = false;

  bool _isDraggingCard = false;
  double _dragStartPos = 0;
  double _rawDragPos = 0;

  Timer? _advanceTimer;
  Timer? _sheenClearTimer;
  Timer? _overtimeHapticTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastHandledCompletedEventId = _session.lastCompletedEventId;
    _wasRestOvertime = _session.isRestOvertime;

    final initialFlat = _session.hasActions
        ? (_session.isResting
              ? (_session.restTargetFlat ?? _session.flatIndex)
              : _session.flatIndex)
        : 0;
    _deck = DeckPosition(vsync: this, initial: initialFlat.toDouble())
      ..count = math.max(1, _session.flatSets.length);
    _visualNearest = ValueNotifier<int>(initialFlat);
    _deck.anim.addListener(_syncVisualNearest);

    _session.addListener(_onSessionChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startSession();
      }
    });
  }

  void _syncVisualNearest() {
    final nearest = _session.flatSets.isEmpty ? 0 : _deck.nearest;
    if (_visualNearest.value != nearest) {
      _visualNearest.value = nearest;
    }
  }

  void _setSessionMood(WorkoutMood? mood) {
    setState(() => _sessionMood = mood);
  }

  void _refreshUi() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _startSession() async {
    try {
      await _session.startOrResume(widget.plan, widget.day);
      if (!mounted) {
        return;
      }
      _sessionMood = null;
      _lastHandledCompletedEventId = _session.lastCompletedEventId;
      _wasRestOvertime = _session.isRestOvertime;
      _deck.count = math.max(1, _session.flatSets.length);
      final target = _session.isResting
          ? (_session.restTargetFlat ?? _session.flatIndex)
          : _session.flatIndex;
      if (_session.hasActions && target != _session.flatIndex) {
        _session.jumpToFlat(target);
      }
      _deck.jumpTo(target.toDouble());
      _syncVisualNearest();
      _syncInputsForPosition(force: true);
      setState(() {});
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _startError = localizedErrorDetail(context, error));
    }
  }

  void _onSessionChanged() {
    if (!mounted) {
      return;
    }
    _deck.count = math.max(1, _session.flatSets.length);
    _syncInputsForPosition();
    _handleCompletionEvent();
    _handleRestOvertimeTransition();

    if (_advanceTimer?.isActive != true &&
        !_isDraggingCard &&
        !_session.isFinished &&
        _session.hasActions &&
        _deck.isSettled &&
        _deck.nearest != _session.flatIndex) {
      _deck.jumpTo(_session.flatIndex.toDouble());
    }
    _syncVisualNearest();
    setState(() {});
  }

  void _syncInputsForPosition({bool force = false}) {
    _inputs.syncForPosition(_session, force: force);
  }

  Future<void> _exitWorkoutPage() async {
    if (!mounted) {
      return;
    }
    await Navigator.maybePop(context);
  }

  Future<void> _dismissKeyboardAndPersist() async {
    await _inputs.persist(_session);
    if (mounted) {
      FocusScope.of(context).unfocus();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      unawaited(_inputs.persist(_session));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    _deck.anim.removeListener(_syncVisualNearest);
    _advanceTimer?.cancel();
    _sheenClearTimer?.cancel();
    _overtimeHapticTimer?.cancel();
    _visualNearest.dispose();
    _deck.dispose();
    _inputs.dispose();
    _sessionNoteCtrl.dispose();
    super.dispose();
  }

  Color _statusColorFor(BuildContext context, GymSetStatus status) {
    final palette = context.yoursPalette;
    return switch (status) {
      GymSetStatus.done => palette.success,
      GymSetStatus.expected => palette.accent,
      GymSetStatus.pending => palette.subtle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    if (_startError != null || !_session.hasActions) {
      final body = _startError != null
          ? _LocalGymEmptyState(
              message: context.l10n.workoutTimerStartFailed(
                _startError ?? context.l10n.commonUnknownError,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(kGutter),
              child: _LocalGymEmptyState(message: context.l10n.workoutNoActions),
            );
      return Scaffold(
        backgroundColor: palette.bg,
        appBar: _localGymFallbackAppBar(
          context,
          context.l10n.workoutTimer,
          session: _session,
          onBack: _exitWorkoutPage,
          onEnd: _confirmEarlyFinishSession,
        ),
        body: body,
      );
    }

    final sets = _session.flatSets;
    final total = sets.length;
    final size = MediaQuery.sizeOf(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final isTabletLandscape = size.shortestSide >= 700 && size.width > size.height;
    final planTitle = _session.day?.name.trim().isNotEmpty == true
        ? _session.day!.name
        : (_session.plan?.name ?? widget.plan.name);

    return YoursWorkoutScene(
      child: Scaffold(
        backgroundColor: palette.bg,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => unawaited(_dismissKeyboardAndPersist()),
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _visualNearest,
                    builder: (context, nearestVal, _) {
                      final nearest = total == 0 ? 0 : nearestVal.clamp(0, total - 1);
                      final nearestRef = total == 0 ? const GymSetRef(0, 1) : sets[nearest];
                      final nearestStatus = total == 0
                          ? GymSetStatus.expected
                          : _session.statusOf(nearest);
                      final statusColor = _session.isFinished
                          ? palette.success
                          : _statusColorFor(context, nearestStatus);
                      return YoursGlassBackdrop(
                        setNumber: _session.isFinished ? total : nearestRef.setIndex,
                        statusColor: statusColor,
                        positionListenable: _deck.anim,
                        positionValue: () => _deck.value,
                        nearestIndex: nearest,
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      ValueListenableBuilder<int>(
                        valueListenable: _visualNearest,
                        builder: (context, nearestVal, _) {
                          final nearest = total == 0 ? 0 : nearestVal.clamp(0, total - 1);
                          return _LocalGymTopBar(
                            session: _session,
                            title: _session.isFinished ? context.l10n.workoutSummary : planTitle,
                            activeIndex: nearest,
                            onBack: _exitWorkoutPage,
                            onTapRestPill: () {
                              final target = _session.restTargetFlat;
                              if (target != null) {
                                unawaited(_settleDeckTo(target));
                              }
                            },
                            onEnd: _confirmEarlyFinishSession,
                          );
                        },
                      ),
                      _buildActiveArea(
                        context: context,
                        sets: sets,
                        total: total,
                        keyboardOpen: keyboardOpen,
                        isTabletLandscape: isTabletLandscape,
                      ),
                    ],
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
