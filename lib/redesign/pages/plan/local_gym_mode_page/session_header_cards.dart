part of '../local_gym_mode_page.dart';

class _LocalGymEmptyState extends StatelessWidget {
  const _LocalGymEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(kCardRadius),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.yoursText(YoursTextRole.body).copyWith(color: palette.muted, fontSize: 14),
      ),
    );
  }
}
