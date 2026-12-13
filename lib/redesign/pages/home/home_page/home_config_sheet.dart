part of '../home_page.dart';

class _ConfigSheet extends StatefulWidget {
  final bool showCalendar;
  final void Function(String, bool) onChanged;
  const _ConfigSheet({
    required this.showCalendar,
    required this.onChanged,
  });

  @override
  State<_ConfigSheet> createState() => _ConfigSheetState();
}

class _ConfigSheetState extends State<_ConfigSheet> {
  late bool _calendar;

  @override
  void initState() {
    super.initState();
    _calendar = widget.showCalendar;
  }

  @override
  Widget build(BuildContext context) {
    return YoursSheetShell(
      title: context.l10n.homeDashboardSettings,
      child: _ToggleRow(
        label: context.l10n.homeCalendar,
        value: _calendar,
        onChanged: (v) {
          setState(() => _calendar = v);
          widget.onChanged('calendar', v);
        },
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(16),
          color: palette.panel,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: context
                  .yoursText(YoursTextRole.body)
                  .copyWith(fontSize: 14, color: palette.fg),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 22,
              decoration: BoxDecoration(
                color: value ? palette.accent : palette.border,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: context.yoursCardShadow,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
