part of '../local_gym_mode_page.dart';

extension _LocalGymSessionActions on _LocalGymModePageState {
  void _handleCompletionEvent() {
    final eventId = _session.lastCompletedEventId;
    if (eventId == _lastHandledCompletedEventId) {
      return;
    }
    _lastHandledCompletedEventId = eventId;
    final savedFlat = _session.lastCompletedFlat;
    final advanceTo = _session.lastCompletedAdvanceToFlat;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!disableAnimations &&
        savedFlat != null &&
        advanceTo != null &&
        savedFlat != advanceTo &&
        !_session.isFinished) {
      _deck.jumpTo(savedFlat.toDouble());
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 260), () {
        if (!mounted) {
          return;
        }
        _refreshUi();
        unawaited(_settleDeckTo(advanceTo));
      });
    } else if (advanceTo != null && !_session.isFinished) {
      unawaited(_settleDeckTo(advanceTo));
    }
  }

  void _handleRestOvertimeTransition() {
    final overtimeNow = _session.isRestOvertime;
    if (overtimeNow && !_wasRestOvertime) {
      unawaited(HapticFeedback.heavyImpact());
      _overtimeHapticTimer?.cancel();
      _overtimeHapticTimer = Timer(const Duration(milliseconds: 120), () {
        if (mounted) {
          unawaited(HapticFeedback.heavyImpact());
        }
      });
      final target = _session.restTargetFlat;
      if (target != null) {
        _sheenFlat = target;
        _sheenTriggerId++;
        _sheenClearTimer?.cancel();
        _sheenClearTimer = Timer(const Duration(milliseconds: 1100), () {
          if (mounted && _sheenFlat == target) {
            _sheenFlat = null;
            _refreshUi();
          }
        });
        if (_deck.nearest == target) {
          _readyPulseTriggerId++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.workoutRestDoneToast),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
    _wasRestOvertime = overtimeNow;
  }

  Future<void> _settleDeckTo(int target, {double velocity = 0}) async {
    final n = _session.flatSets.length;
    if (n == 0) {
      return;
    }
    final clamped = target.clamp(0, n - 1);
    final settledCleanly = await _deck.settleTo(
      clamped,
      velocity: velocity,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
    if (!mounted || !settledCleanly) {
      return;
    }
    if (clamped != _session.flatIndex) {
      await _inputs.persist(_session);
      _session.jumpToFlat(clamped);
      _inputs.syncForPosition(_session, force: true);
    } else {
      _refreshUi();
    }
  }

  Future<void> _saveCurrentSet() async {
    await _inputs.persist(_session);
    if (_session.isCurrentFreeRecord) {
      await _session.completeFreeRecord(
        weight: _inputs.freeWeight,
        durationSeconds: _inputs.freeDurationSeconds,
        restSeconds: _inputs.freeRestSeconds,
      );
    } else {
      await _session.saveSet(
        weight: _inputs.standardWeight,
        reps: _inputs.standardReps,
        restSeconds: _inputs.standardRestSeconds,
      );
    }
  }

  Future<void> _onPrimaryActionPressed(int activeIndex) async {
    if (_isDraggingCard ||
        !_deck.isSettled ||
        _session.isSaving ||
        _advanceTimer?.isActive == true) {
      return;
    }
    await _dismissKeyboardAndPersist();
    if (!mounted) {
      return;
    }
    if (activeIndex != _session.flatIndex) {
      _session.jumpToFlat(activeIndex);
      _inputs.syncForPosition(_session, force: true);
    }

    final data = _session.cardDataFor(activeIndex);
    await _saveCurrentSet();
    if (data.isDone && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.workoutSetUpdated(data.setIndex)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _finishCardDrag({
    required double primaryVelocity,
    required double stageWidth,
    required int total,
  }) {
    if (!_isDraggingCard) {
      return;
    }
    _isDraggingCard = false;
    _refreshUi();
    if (total <= 0) {
      return;
    }
    final base = _dragStartPos.round().clamp(0, total - 1);
    var tg = _deck.value.round();
    if (primaryVelocity < -400) {
      tg = math.max(tg, base + 1);
    } else if (primaryVelocity > 400) {
      tg = math.min(tg, base - 1);
    }
    tg = tg.clamp(0, total - 1);
    final cardVelocity = (-primaryVelocity / (stageWidth * 0.85)) * 0.6;
    unawaited(_settleDeckTo(tg, velocity: cardVelocity));
  }

  Widget _buildDeckCard({
    required BuildContext context,
    required int index,
    required double d,
    required Size stageSize,
    required bool editable,
  }) {
    final pose = poseFor(d, stageSize);
    final isFrontLive = d > -0.75 && d < 0.92;
    final showShadow = d > -1.0 && d < 2.2;
    final shadowOpacity = d <= 0.15 ? 1.0 : (1.0 - (d - 0.15) * 0.45).clamp(0.0, 1.0);
    final contentOpacity =
        d <= 0.12 ? 1.0 : (1.0 - ((d - 0.12) / 0.75)).clamp(0.0, 1.0);
    final data = _session.cardDataFor(index);
    // A rotated card can remain mounted after it leaves the screen.
    final isRestingHere =
        _session.isResting &&
        !_session.isRestOvertime &&
        _session.restTargetFlat == index &&
        (d >= 0 ||
            MatrixUtils.transformRect(
                  pose.transform,
                  Rect.fromCenter(
                    center: Offset.zero,
                    width: stageSize.width,
                    height: stageSize.height,
                  ),
                ).right >
                -MediaQuery.sizeOf(context).width / 2);

    final sheen = _sheenFlat == index ? _sheenTriggerId : 0;
    final empty = contentOpacity == 0 && sheen == 0;
    return YoursWorkoutDeckCardShell(
      key: empty ? ValueKey(data.status) : null,
      pose: pose,
      live: isFrontLive,
      interactive: d.abs() < 0.5,
      backInsets: empty
          ? (showShadow ? YoursGlassSurface.cardShadowInsets(context) : EdgeInsets.zero)
          : null,
      child: _LocalGymGlassSetCard(
        session: _session,
        data: data,
        editable: editable,
        isFrontLive: isFrontLive,
        showShadow: showShadow,
        shadowOpacity: shadowOpacity,
        contentOpacity: contentOpacity,
        isRestingHere: isRestingHere,
        sheenTriggerId: sheen,
        empty: empty,
        weightCtrl: _inputs.weightCtrl,
        repsCtrl: _inputs.repsCtrl,
        freeWeightCtrl: _inputs.freeWeightCtrl,
        freeDurationCtrl: _inputs.freeDurationCtrl,
        onReplaceCurrentExercise: _replaceCurrentExercise,
        onOpenNoteSheet: _openNoteSheet,
        onOpenCardMenu: _openCardMenu,
        onAdjustRest: _session.adjustRest,
        onSkipRest: () => unawaited(_skipRest()),
        onInputChanged: () => unawaited(_inputs.persist(_session)),
      ),
    );
  }

  Widget _buildActiveArea({
    required BuildContext context,
    required List<GymSetRef> sets,
    required int total,
    required bool keyboardOpen,
    required bool isTabletLandscape,
  }) {
    if (_session.isFinished) {
      return Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isTabletLandscape ? 460 : double.infinity),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: _LocalGymSummaryCard(
                session: _session,
                sessionNoteCtrl: _sessionNoteCtrl,
                mood: _sessionMood,
                onMoodChanged: _setSessionMood,
                onUndoCurrentSet: () => _undoSet(fromSummary: true),
                onFinishSession: _finishSession,
              ),
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  top: keyboardOpen ? 0 : 72,
                  child: _GymDeckStage(
                    keyboardOpen: keyboardOpen,
                    isTabletLandscape: isTabletLandscape,
                    total: total,
                    deck: _deck,
                    isDraggingCard: _isDraggingCard,
                    celebrationActive: _advanceTimer?.isActive == true,
                    sessionFlatIndex: _session.flatIndex,
                    onDragStart: () {
                      _advanceTimer?.cancel();
                      _sheenClearTimer?.cancel();
                      _sheenFlat = null;
                      _dragStartPos = _deck.value;
                      _rawDragPos = _deck.value;
                      _isDraggingCard = true;
                      _refreshUi();
                      FocusScope.of(context).unfocus();
                      unawaited(_inputs.persist(_session));
                    },
                    onDragUpdate: (deltaDx, stageWidth) {
                      if (!_isDraggingCard) {
                        return;
                      }
                      _rawDragPos -= deltaDx / (stageWidth * 0.85);
                      _deck.drag(_rawDragPos);
                    },
                    onDragEnd: (velocity, stageWidth) => _finishCardDrag(
                      primaryVelocity: velocity,
                      stageWidth: stageWidth,
                      total: total,
                    ),
                    onDragCancel: (stageWidth) => _finishCardDrag(
                      primaryVelocity: 0,
                      stageWidth: stageWidth,
                      total: total,
                    ),
                    cardBuilder: (context, index, d, stageSize, editable) => _buildDeckCard(
                      context: context,
                      index: index,
                      d: d,
                      stageSize: stageSize,
                      editable: editable,
                    ),
                  ),
                ),
                if (!keyboardOpen)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: ValueListenableBuilder<int>(
                      valueListenable: _visualNearest,
                      builder: (context, nearestVal, _) {
                        final nearest = total == 0 ? 0 : nearestVal.clamp(0, total - 1);
                        final nearestRef = total == 0 ? const GymSetRef(0, 1) : sets[nearest];
                        return _GymScrubberSection(
                          session: _session,
                          deck: _deck,
                          activeExerciseIndex: nearestRef.exerciseIndex,
                          totalSets: total,
                          statusColorFor: (st) => _statusColorFor(context, st),
                          onScrubDrag: (nextPos) {
                            _advanceTimer?.cancel();
                            _sheenClearTimer?.cancel();
                            _sheenFlat = null;
                            _deck.drag(nextPos);
                          },
                          onScrubCommit: (target) => unawaited(_settleDeckTo(target)),
                          onStepSemantic: (delta) =>
                              unawaited(_settleDeckTo((nearest + delta).clamp(0, total - 1))),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _visualNearest,
            builder: (context, nearestVal, _) {
              final nearest = total == 0 ? 0 : nearestVal.clamp(0, total - 1);
              return _GymBottomBar(
                session: _session,
                activeIndex: nearest,
                controlsEnabled:
                    !_isDraggingCard && !_session.isSaving && _advanceTimer?.isActive != true,
                pulseTriggerId: _readyPulseTriggerId,
                onPrimaryPressed: () => unawaited(_onPrimaryActionPressed(nearest)),
              );
            },
          ),
        ],
      ),
    );
  }
}
