part of 'exercise_library_page.dart';

class _ExerciseEditorContent extends StatefulWidget {
  const _ExerciseEditorContent({
    super.key,
    required this.exercise,
    this.initialName,
    required this.saving,
    required this.onSave,
  });

  final CustomExerciseModel? exercise;
  final String? initialName;
  final bool saving;
  final ValueChanged<CustomExerciseModel> onSave;

  @override
  State<_ExerciseEditorContent> createState() => _ExerciseEditorContentState();
}

class _ExerciseEditorContentState extends State<_ExerciseEditorContent> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descriptionCtrl;
  late final FocusNode _nameFocus;
  String? _bodyPart;
  String? _equipment;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();
    final source = widget.exercise;
    _nameCtrl = TextEditingController(
      text: widget.initialName ?? source?.chineseName ?? '',
    );
    _descriptionCtrl = TextEditingController(
      text: source?.description ?? '',
    );
    _bodyPart = source?.bodyPart.trim();
    if (_bodyPart != null && _bodyPart!.isEmpty) {
      _bodyPart = null;
    }
    _equipment = source?.equipment.trim();
    if (_equipment != null && _equipment!.isEmpty) {
      _equipment = null;
    }
    if (source == null && (widget.initialName ?? '').trim().isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _nameFocus.requestFocus();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    final source = widget.exercise;
    if (source != null) {
      final builtIn = localizedBuiltInExercise(context, source);
      if (builtIn != null) {
        _nameCtrl.text = builtIn.name;
        _descriptionCtrl.text = builtIn.description;
      }
    }
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || widget.saving) {
      return;
    }
    final source = widget.exercise;
    widget.onSave(
      CustomExerciseModel(
        id: source?.id,
        syncId: source?.syncId,
        remoteId: source?.remoteId,
        chineseName: name,
        englishName: source?.englishName ?? '',
        bodyPart: (_bodyPart ?? '').trim(),
        equipment: (_equipment ?? '').trim(),
        primaryMuscles: source?.primaryMuscles ?? '',
        description: _descriptionCtrl.text.trim(),
        imagePaths: source?.imagePaths ?? const [],
        isCustom: true,
        syncStatus: source?.syncStatus ?? 'pending',
        deleted: false,
        createdAt: source?.createdAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final canSave = _nameCtrl.text.trim().isNotEmpty && !widget.saving;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('exercise-editor-name'),
          controller: _nameCtrl,
          focusNode: _nameFocus,
          onChanged: (_) => setState(() {}),
          cursorColor: palette.accent,
          style: context
              .yoursText(YoursTextRole.cardTitle)
              .copyWith(fontSize: 24, height: 1.2),
          decoration: InputDecoration(
            hintText: l10n.exerciseNamePlaceholder,
            hintStyle: context
                .yoursText(YoursTextRole.cardTitle)
                .copyWith(fontSize: 24, height: 1.2, color: palette.subtle),
            filled: false,
            isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: palette.border, width: 1.5),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: palette.border, width: 1.5),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: palette.accent, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _EditorLabel(label: l10n.exerciseBodyPartHint),
        const SizedBox(height: 8),
        YoursChoiceChips(
          key: const ValueKey('exercise-editor-part-chips'),
          presets: kExerciseBodyPartPresets,
          value: _bodyPart,
          labelBuilder: (raw) => localizedExerciseCategory(context, raw),
          customHint: l10n.exerciseBodyPartHint,
          addSemanticLabel: l10n.exerciseAddCustomChip,
          onChanged: (next) => setState(() => _bodyPart = next),
        ),
        const SizedBox(height: 18),
        _EditorLabel(label: l10n.exerciseEquipmentHint),
        const SizedBox(height: 8),
        YoursChoiceChips(
          key: const ValueKey('exercise-editor-equipment-chips'),
          presets: kExerciseEquipmentPresets,
          value: _equipment,
          labelBuilder: (raw) => localizedExerciseCategory(context, raw),
          customHint: l10n.exerciseEquipmentHint,
          addSemanticLabel: l10n.exerciseAddCustomChip,
          onChanged: (next) => setState(() => _equipment = next),
        ),
        const SizedBox(height: 18),
        _EditorLabel(
          label: l10n.exerciseDescription,
          optional: l10n.exerciseOptionalLabel,
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('exercise-editor-description'),
          controller: _descriptionCtrl,
          maxLines: 3,
          minLines: 3,
          cursorColor: palette.accent,
          style: context
              .yoursText(YoursTextRole.body)
              .copyWith(fontSize: 15, height: 1.5),
          decoration: InputDecoration(
            hintText: l10n.exerciseDescriptionPlaceholder,
            hintStyle: context
                .yoursText(YoursTextRole.bodyMuted)
                .copyWith(fontSize: 15, color: palette.subtle),
            filled: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: palette.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: palette.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: palette.accent, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 22),
        YoursSheetActionButton(
          key: const ValueKey('exercise-editor-save'),
          label: l10n.commonSave,
          primary: true,
          busy: widget.saving,
          enabled: canSave,
          onPressed: _save,
        ),
      ],
    );
  }
}

class _EditorLabel extends StatelessWidget {
  const _EditorLabel({
    required this.label,
    this.optional,
  });

  final String label;
  final String? optional;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Row(
      children: [
        Text(label, style: context.yoursText(YoursTextRole.label)),
        if (optional != null) ...[
          const SizedBox(width: 5),
          Text(
            optional!,
            style: context
                .yoursText(YoursTextRole.label)
                .copyWith(color: palette.subtle, fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }
}
