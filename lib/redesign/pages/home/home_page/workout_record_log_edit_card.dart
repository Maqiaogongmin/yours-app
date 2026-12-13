part of '../home_page.dart';

class _LogEditCard extends StatelessWidget {
  final _EditableLogDraft draft;
  final ValueChanged<_EditableLogDraft> onDurationChanged;

  const _LogEditCard({
    required this.draft,
    required this.onDurationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final isFree = draft.log.recordMode == localRecordModeFree;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(context.yoursRadius(YoursRadiusRole.input)),
        border: Border.all(color: palette.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _compactNumberField(
                context,
                controller: draft._setCtrl,
                prefixText: '#',
                width: 48,
              ),
              _compactNumberField(
                context,
                controller: draft._weightCtrl,
                decimal: true,
                suffixText: context.l10n.workoutUnitKg,
                hintText: context.l10n.workoutWeight,
                width: 78,
              ),
              if (!isFree) ...[
                Text('×', style: context.yoursText(YoursTextRole.label)),
                _compactNumberField(
                  context,
                  controller: draft._repsCtrl,
                  suffixText: context.l10n.planRepSuffix,
                  hintText: context.l10n.homeReps,
                  width: 64,
                ),
              ] else
                _SplitDurationFields(
                  keyPrefix: 'log-duration-${draft.log.id}',
                  hourController: draft._durationHourCtrl,
                  minuteController: draft._durationMinuteCtrl,
                  secondController: draft._durationSecondCtrl,
                  onChanged: () => onDurationChanged(draft),
                ),
              _compactNumberField(
                context,
                controller: draft._restCtrl,
                suffixText: context.l10n.workoutUnitSeconds,
                hintText: context.l10n.workoutRest,
                width: 68,
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: draft._noteCtrl,
            minLines: 1,
            maxLines: 3,
            style: context.yoursText(YoursTextRole.bodyMuted).copyWith(color: palette.fg),
            decoration: InputDecoration(
              hintText: context.l10n.workoutNote,
              hintStyle: context.yoursText(YoursTextRole.bodyMuted),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactNumberField(
    BuildContext context, {
    required TextEditingController controller,
    required double width,
    bool decimal = false,
    String? prefixText,
    String? suffixText,
    String? hintText,
  }) {
    final palette = context.yoursPalette;
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        textAlign: TextAlign.center,
        cursorColor: palette.accent,
        style: context.yoursText(YoursTextRole.body).copyWith(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          isDense: true,
          prefixText: prefixText,
          prefixStyle: context.yoursText(YoursTextRole.label),
          suffixText: suffixText,
          suffixStyle: context.yoursText(YoursTextRole.label),
          hintText: hintText,
          hintStyle: context.yoursText(YoursTextRole.bodyMuted),
          filled: true,
          fillColor: context.yoursSurface(YoursSurfaceRole.card),
          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.yoursRadius(YoursRadiusRole.compactInput)),
            borderSide: BorderSide(color: palette.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.yoursRadius(YoursRadiusRole.compactInput)),
            borderSide: BorderSide(color: palette.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.yoursRadius(YoursRadiusRole.compactInput)),
            borderSide: BorderSide(color: palette.accent),
          ),
        ),
      ),
    );
  }
}
