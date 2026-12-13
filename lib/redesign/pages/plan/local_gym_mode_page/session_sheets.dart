part of '../local_gym_mode_page.dart';

extension _LocalGymSheetsFlow on _LocalGymModePageState {
  Future<void> _finishSession({bool openPoster = false}) async {
    if (_session.isSaving) {
      return;
    }
    final shareDate = DateTime.now();
    final messenger = ScaffoldMessenger.of(context);
    await _session.finishSessionLocal(
      note: _sessionNoteCtrl.text.trim(),
      mood: _sessionMood,
    );
    RedesignDataRefresh.instance.notifyRestored();
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.workoutSavedLocal), behavior: SnackBarBehavior.floating),
    );
    unawaited(_showFinishBackupMessageWhenReady(messenger));
    if (openPoster) {
      final repository = LocalTrainingRepository(locator<LocalTrainingDatabase>());
      await openWorkoutSharePoster(
        context: context,
        repository: repository,
        date: shareDate,
      );
      if (!mounted) {
        return;
      }
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _confirmEarlyFinishSession() async {
    final result = await showDialog<({bool confirmed, WorkoutMood? mood})>(
      context: context,
      builder: (_) => _EarlyFinishDialog(
        hasCompletedSets: _session.hasCompletedSets,
        sessionNoteCtrl: _sessionNoteCtrl,
        initialMood: _sessionMood,
      ),
    );
    if (result == null || !result.confirmed || !mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await _inputs.persist(_session);
    await _session.finishSessionLocal(
      note: _sessionNoteCtrl.text.trim(),
      mood: result.mood,
    );
    RedesignDataRefresh.instance.notifyRestored();
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.workoutSavedLocal), behavior: SnackBarBehavior.floating),
    );
    unawaited(_showFinishBackupMessageWhenReady(messenger));
    Navigator.pop(context);
  }

  Future<void> _showFinishBackupMessageWhenReady(ScaffoldMessengerState messenger) async {
    final l10n = context.l10n;
    final result = await _session.createFinishBackup();
    final message = result.backupCreated
        ? l10n.workoutSavedBackup(result.backupFileName ?? '')
        : l10n.workoutSavedBackupFailed(
            result.backupError == null ? l10n.commonUnknownError : '${result.backupError}',
          );
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<bool> _undoSet({required bool fromSummary}) async {
    final undo = fromSummary
        ? await _session.undoLastCompletedSet()
        : await _session.undoCurrentSet();
    if (undo == null || !mounted) {
      return false;
    }
    _inputs.restore(undo);
    _deck.jumpTo(_session.flatIndex.toDouble());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.workoutSetUndone)),
    );
    return true;
  }

  Future<void> _skipRest() async {
    await _session.skipRest();
  }

  Future<void> _openNoteSheet() async {
    await _dismissKeyboardAndPersist();
    if (!mounted) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NoteEditorSheet(
        controller: _inputs.actionNoteCtrl,
        onChanged: () => unawaited(_inputs.persist(_session, markNoteEdited: true)),
      ),
    );
    if (mounted) {
      await _inputs.persist(_session, markNoteEdited: true);
      _refreshUi();
    }
  }

  Future<void> _openRestSheet() async {
    await _dismissKeyboardAndPersist();
    if (!mounted) {
      return;
    }
    final restCtrl = _session.isCurrentFreeRecord ? _inputs.freeRestCtrl : _inputs.restCtrl;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RestEditorSheet(
        controller: restCtrl,
        onChanged: () => unawaited(_inputs.persist(_session)),
      ),
    );
    if (mounted) {
      _refreshUi();
    }
  }

  Future<void> _openCardMenu() async {
    await _dismissKeyboardAndPersist();
    if (!mounted) {
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CardMenuSheet(
        title: localizedExerciseName(context, _session.currentExercise),
        canUndo: _session.canUndoCurrentSet,
        undoLabel: _session.isCurrentFreeRecord
            ? context.l10n.workoutUndoFreeRecord
            : context.l10n.workoutUndoSet,
      ),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case 'replace':
        await _replaceCurrentExercise();
      case 'rest':
        await _openRestSheet();
      case 'undo':
        await _undoSet(fromSummary: false);
    }
  }
}

class _NoteEditorSheet extends StatelessWidget {
  const _NoteEditorSheet({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return YoursSheetShell(
      title: context.l10n.workoutEditNote,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LocalGymActionNoteField(
            controller: controller,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: 16),
          YoursPrimaryAction(
            label: context.l10n.commonDone,
            onPressed: () {
              onChanged();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _RestEditorSheet extends StatelessWidget {
  const _RestEditorSheet({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return YoursSheetShell(
      title: context.l10n.workoutEditRest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LocalGymInput(
            label: context.l10n.workoutRestSeconds,
            controller: controller,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sec in const [0, 60, 90, 120, 180])
                ActionChip(
                  label: Text('$sec${context.l10n.workoutUnitSeconds}'),
                  onPressed: () {
                    controller.text = '$sec';
                    onChanged();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          YoursPrimaryAction(
            label: context.l10n.commonDone,
            onPressed: () {
              onChanged();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _CardMenuSheet extends StatelessWidget {
  const _CardMenuSheet({
    required this.title,
    required this.canUndo,
    required this.undoLabel,
  });

  final String title;
  final bool canUndo;
  final String undoLabel;

  @override
  Widget build(BuildContext context) {
    return YoursSheetShell(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.swap_horiz_rounded),
            title: Text(context.l10n.workoutReplaceExercise),
            onTap: () => Navigator.pop(context, 'replace'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.timer_outlined),
            title: Text(context.l10n.workoutEditRest),
            onTap: () => Navigator.pop(context, 'rest'),
          ),
          if (canUndo) ...[
            const SizedBox(height: 8),
            YoursDangerAction(
              label: undoLabel,
              onPressed: () => Navigator.pop(context, 'undo'),
            ),
          ],
        ],
      ),
    );
  }
}

class _EarlyFinishDialog extends StatefulWidget {
  const _EarlyFinishDialog({
    required this.hasCompletedSets,
    required this.sessionNoteCtrl,
    this.initialMood,
  });

  final bool hasCompletedSets;
  final TextEditingController sessionNoteCtrl;
  final WorkoutMood? initialMood;

  @override
  State<_EarlyFinishDialog> createState() => _EarlyFinishDialogState();
}

class _EarlyFinishDialogState extends State<_EarlyFinishDialog> {
  late WorkoutMood? _mood = widget.initialMood;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.workoutEndTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.hasCompletedSets
                ? context.l10n.workoutEndIncomplete
                : context.l10n.workoutEndEmpty,
          ),
          if (widget.hasCompletedSets) ...[
            const SizedBox(height: 14),
            YoursMoodPicker(
              value: _mood,
              onChanged: (next) => setState(() => _mood = next),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.sessionNoteCtrl,
              minLines: 2,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: context.l10n.workoutPostNote,
                hintText: context.l10n.workoutPostNoteHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, (confirmed: false, mood: null)),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, (confirmed: true, mood: _mood)),
          child: Text(
            context.l10n.workoutEnd,
            style: context
                .yoursText(YoursTextRole.body)
                .copyWith(color: context.yoursPalette.danger, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
