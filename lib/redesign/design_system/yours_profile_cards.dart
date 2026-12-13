library;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/design_system/yours_components.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/design_system/yours_glass_tabs.dart';
import 'package:yours/redesign/design_system/yours_rolling_number.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Companion days summary card on ProfilePage.
class YoursProfileCompanionCard extends StatelessWidget {
  const YoursProfileCompanionCard({
    super.key,
    required this.days,
    this.sinceText,
  });

  final int days;
  final String? sinceText;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final numberStyle = TextStyle(
      fontFamily: 'RobotoCondensed',
      fontSize: 34,
      height: 1.0,
      fontVariations: const [FontVariation('wght', 800)],
      color: palette.fg,
    );

    return YoursSurfaceCard(
      key: const ValueKey('profile-companion-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    l10n.profileCompanionPrefix,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  YoursRollingNumber(
                    value: days,
                    style: numberStyle,
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      l10n.profileDaysUnit,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (days > 0 && sinceText != null && sinceText!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              sinceText!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.subtle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Training volume summary card with day/week/month/year [GlassTabs] switcher.
class YoursProfileVolumeCard extends StatelessWidget {
  const YoursProfileVolumeCard({
    super.key,
    required this.volume,
    required this.range,
    required this.onRangeChanged,
  });

  final num volume;
  final VolumeRange range;
  final ValueChanged<VolumeRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final l10n = context.l10n;
    final labels = [
      for (final r in VolumeRange.values)
        switch (r) {
          VolumeRange.day => l10n.profileRangeDay,
          VolumeRange.week => l10n.profileRangeWeek,
          VolumeRange.month => l10n.profileRangeMonth,
          VolumeRange.year => l10n.profileRangeYear,
        },
    ];
    final numberStyle = TextStyle(
      fontFamily: 'RobotoCondensed',
      fontSize: 58,
      height: 1.0,
      letterSpacing: -0.58,
      fontVariations: const [FontVariation('wght', 800)],
      color: palette.fg,
    );

    return YoursSurfaceCard(
      key: const ValueKey('profile-volume-card'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        children: [
          Text(
            l10n.profileVolumeTitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.48,
              color: palette.muted,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                YoursRollingNumber(
                  value: volume,
                  style: numberStyle,
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.workoutUnitKg,
                    style: TextStyle(
                      fontFamily: 'RobotoCondensed',
                      fontSize: 20,
                      height: 1.0,
                      fontVariations: const [FontVariation('wght', 800)],
                      color: palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassTabs(
            key: const ValueKey('profile-volume-tabs'),
            count: VolumeRange.values.length,
            selected: range.index,
            onChanged: (i) => onRangeChanged(VolumeRange.values[i]),
            height: 38,
            segmentWidth: 58,
            padding: 3,
            lensShrink: 0,
            style: GlassTabsStyle.segmented(palette, glass),
            semanticLabels: labels,
            semanticGroupLabel: l10n.profileVolumeRangeLabel,
            itemBuilder: (context, index, color, _) => Center(
              child: Text(
                labels[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
