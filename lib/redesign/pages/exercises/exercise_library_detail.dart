part of 'exercise_library_page.dart';

@immutable
class ExercisePartGroup {
  const ExercisePartGroup({
    required this.partKey,
    required this.exercises,
  });

  final String partKey;
  final List<CustomExerciseModel> exercises;
}

List<ExercisePartGroup> groupExercisesByPart(
  List<CustomExerciseModel> exercises,
  String query, {
  String Function(String category)? localizeCategory,
  String Function(CustomExerciseModel exercise)? localizeName,
  String Function(CustomExerciseModel exercise)? localizeDescription,
}) {
  final q = query.trim().toLowerCase();
  final buckets = <String, List<CustomExerciseModel>>{};

  for (final exercise in exercises) {
    if (q.isNotEmpty) {
      final localizedPart = localizeCategory?.call(exercise.bodyPart.trim()) ?? '';
      final localizedEquip = localizeCategory?.call(exercise.equipment.trim()) ?? '';
      final localizedTitle = localizeName?.call(exercise) ?? '';
      final localizedDesc = localizeDescription?.call(exercise) ?? '';
      final haystack = [
        exercise.searchableText,
        localizedTitle,
        localizedPart,
        localizedEquip,
        localizedDesc,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) {
        continue;
      }
    }
    final key = exercise.bodyPart.trim();
    buckets.putIfAbsent(key, () => <CustomExerciseModel>[]).add(exercise);
  }

  final groups = <ExercisePartGroup>[];
  for (final preset in kExerciseBodyPartPresets) {
    final items = buckets.remove(preset);
    if (items != null && items.isNotEmpty) {
      groups.add(ExercisePartGroup(partKey: preset, exercises: items));
    }
  }

  final customKeys = buckets.keys.where((k) => k.isNotEmpty).toList()..sort();
  for (final customKey in customKeys) {
    final items = buckets.remove(customKey);
    if (items != null && items.isNotEmpty) {
      groups.add(ExercisePartGroup(partKey: customKey, exercises: items));
    }
  }

  final uncategorized = buckets.remove('');
  if (uncategorized != null && uncategorized.isNotEmpty) {
    groups.add(ExercisePartGroup(partKey: '', exercises: uncategorized));
  }

  return groups;
}

bool hasExactExerciseNameMatch(
  List<CustomExerciseModel> exercises,
  String query, {
  String Function(CustomExerciseModel exercise)? localizeName,
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) {
    return true;
  }
  for (final exercise in exercises) {
    if (exercise.chineseName.trim().toLowerCase() == q ||
        exercise.englishName.trim().toLowerCase() == q) {
      return true;
    }
    final localized = localizeName?.call(exercise).trim().toLowerCase();
    if (localized != null && localized == q) {
      return true;
    }
  }
  return false;
}

class _ExerciseSheet extends StatefulWidget {
  const _ExerciseSheet({
    required this.exercise,
    this.initialName,
    required this.onSave,
    required this.onDelete,
  });

  final CustomExerciseModel? exercise;
  final String? initialName;
  final Future<void> Function(CustomExerciseModel saved) onSave;
  final Future<void> Function(CustomExerciseModel exercise) onDelete;

  @override
  State<_ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends State<_ExerciseSheet> {
  late bool _editing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _editing = widget.exercise == null;
  }

  Future<void> _handleSave(CustomExerciseModel model) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(model);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete() async {
    final target = widget.exercise;
    if (target == null) {
      return;
    }
    Navigator.of(context).pop();
    await widget.onDelete(target);
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    return YoursMorphSheet(
      locked: _saving,
      child: _editing || exercise == null
          ? _ExerciseEditorContent(
              key: const ValueKey('exercise-sheet-edit'),
              exercise: exercise,
              initialName: widget.initialName,
              saving: _saving,
              onSave: _handleSave,
            )
          : _ExerciseViewContent(
              key: const ValueKey('exercise-sheet-view'),
              exercise: exercise,
              onEdit: () => setState(() => _editing = true),
              onDelete: _handleDelete,
            ),
    );
  }
}

class _ExerciseViewContent extends StatelessWidget {
  const _ExerciseViewContent({
    super.key,
    required this.exercise,
    required this.onEdit,
    required this.onDelete,
  });

  final CustomExerciseModel exercise;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final builtIn = localizedBuiltInExercise(context, exercise);
    final title = builtIn?.name ?? exercise.displayName;
    final showEnglishName =
        builtIn == null && exercise.englishName.trim().isNotEmpty;
    final categoryText = _exerciseCategoryText(context, exercise);
    final summary = _exerciseSummaryText(context, exercise);
    final imagePath = exercise.imagePaths.firstOrNull;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: context
              .yoursText(YoursTextRole.cardTitle)
              .copyWith(fontSize: 24, height: 1.2),
        ),
        if (showEnglishName) ...[
          const SizedBox(height: 4),
          Text(
            exercise.englishName,
            style: context.yoursText(YoursTextRole.bodyMuted),
          ),
        ],
        if (categoryText.isNotEmpty || imagePath != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              if (imagePath != null) ...[
                _ExerciseThumb(path: imagePath),
                const SizedBox(width: 12),
              ],
              if (categoryText.isNotEmpty)
                Flexible(child: _InfoPill(text: categoryText)),
            ],
          ),
        ],
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            summary,
            style: context
                .yoursText(YoursTextRole.body)
                .copyWith(fontSize: 15, height: 1.6),
          ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: YoursSheetActionButton(
                key: const ValueKey('exercise-detail-edit'),
                label: l10n.commonEdit,
                onPressed: onEdit,
              ),
            ),
            const SizedBox(width: 10),
            YoursHoldButton(
              key: const ValueKey('exercise-detail-delete'),
              label: l10n.commonDelete,
              holdHint: l10n.exerciseHoldToDelete,
              duration: const Duration(milliseconds: 900),
              danger: true,
              expand: false,
              confirmDialogTitle: l10n.exerciseDeleteDialogTitle,
              confirmDialogMessage: l10n.exerciseDeleteDialogMessage(title),
              confirmDialogActionLabel: l10n.commonDelete,
              onComplete: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context
                .yoursText(YoursTextRole.body, tone: YoursTone.accent)
                .copyWith(fontSize: 13, fontWeight: FontWeight.w800, height: 1.0),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
