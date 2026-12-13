library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

ui.FragmentProgram? _rimRefractionProgram;
bool _rimRefractionAttempted = false;

bool get isYoursRimRefractionReady =>
    _rimRefractionProgram != null && ui.ImageFilter.isShaderFilterSupported;

Future<void> loadYoursRimRefraction() async {
  if (_rimRefractionAttempted || !ui.ImageFilter.isShaderFilterSupported) {
    return;
  }
  _rimRefractionAttempted = true;
  try {
    _rimRefractionProgram = await ui.FragmentProgram.fromAsset('shaders/rim_refraction.frag');
  } on Object {
    _rimRefractionProgram = null;
  }
}

ui.FragmentShader createYoursRimRefractionShader(
  Size cardSize,
  double dpr, {
  double radius = 28,
  double band = 22,
  double shift = 17,
}) {
  return _rimRefractionProgram!.fragmentShader()
    ..setFloat(0, cardSize.width * dpr)
    ..setFloat(1, cardSize.height * dpr)
    ..setFloat(2, radius * dpr)
    ..setFloat(3, band * dpr)
    ..setFloat(4, shift * dpr);
}

/// Light-frost translucent day card with optional Impeller edge refraction.
class YoursGlassDayCard extends StatefulWidget {
  const YoursGlassDayCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<YoursGlassDayCard> createState() => _YoursGlassDayCardState();
}

class _YoursGlassDayCardState extends State<YoursGlassDayCard> {
  ui.FragmentShader? _shader;
  Size? _shaderSize;
  double? _shaderDpr;

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  ui.ImageFilter _buildFilter(YoursGlassTier tier, Size size, double dpr) {
    final blur = ui.ImageFilter.blur(
      sigmaX: 12,
      sigmaY: 12,
      tileMode: ui.TileMode.clamp,
    );
    if (tier != YoursGlassTier.full || !isYoursRimRefractionReady || size.isEmpty) {
      return blur;
    }
    if (_shader == null || _shaderSize != size || _shaderDpr != dpr) {
      _shader?.dispose();
      _shader = createYoursRimRefractionShader(size, dpr);
      _shaderSize = size;
      _shaderDpr = dpr;
    }
    return ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(_shader!),
      inner: blur,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tier = YoursGlassTier.of(context);
    final g = context.yoursGlass;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(28);

    final paddedChild = Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: widget.child,
    );
    final cardContent = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: disableAnimations
            ? paddedChild
            : AnimatedSize(
                duration: const Duration(milliseconds: 360),
                curve: const Cubic(0.2, 0.8, 0.2, 1),
                alignment: Alignment.topCenter,
                child: paddedChild,
              ),
      ),
    );

    final filtered = tier == YoursGlassTier.off
        ? DecoratedBox(
            decoration: BoxDecoration(color: g.dayCardSolid),
            child: cardContent,
          )
        : Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return BackdropFilter(
                      filter: _buildFilter(tier, constraints.biggest, dpr),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: g.dayCardTint),
                      ),
                    );
                  },
                ),
              ),
              cardContent,
            ],
          );

    return CustomPaint(
      painter: YoursOuterShadowPainter(
        radius: 28,
        color: g.dayCardShadow,
        blur: 40,
        dy: 26,
        spread: g.dayCardSpread,
        opacity: tier == YoursGlassTier.off ? 0.0 : 1.0,
      ),
      foregroundPainter: YoursGlassRimStrokePainter(
        radius: 28,
        rim: g.rim,
        edge: g.edge,
      ),
      child: ClipRRect(borderRadius: radius, child: filtered),
    );
  }
}

class YoursGlassRimStrokePainter extends CustomPainter {
  const YoursGlassRimStrokePainter({
    required this.radius,
    required this.rim,
    required this.edge,
  });

  final double radius;
  final Color rim;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1),
      Paint()..color = rim.withValues(alpha: 0.78),
    );
    canvas.restore();
    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(YoursGlassRimStrokePainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.rim != rim ||
        oldDelegate.edge != edge;
  }
}

/// Content rendered inside [YoursGlassDayCard] with animated date switching.
class YoursHomeDayCardContent extends StatelessWidget {
  const YoursHomeDayCardContent({
    super.key,
    required this.date,
    required this.isFuture,
    required this.isInProgress,
    required this.hasRecord,
    required this.incomplete,
    required this.mood,
    required this.title,
    required this.volume,
    required this.setCount,
    required this.freeRecordCount,
    required this.minutes,
    required this.userNote,
  });

  final DateTime date;
  final bool isFuture;
  final bool isInProgress;
  final bool hasRecord;
  final bool incomplete;
  final WorkoutMood? mood;
  final String title;
  final num volume;
  final int setCount;
  final int freeRecordCount;
  final int minutes;
  final String userNote;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final l10n = context.l10n;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final weekdays = l10n.homeWeekdays.split(RegExp(r'[,、]'));
    final weekday = weekdays[(date.weekday - 1).clamp(0, weekdays.length - 1)].trim();
    final showMood = mood != null && (!isFuture || hasRecord);
    final datePrefix = l10n.homeDateMonthDayWeekday(date.month, date.day, weekday);
    final statusSuffix = isInProgress
        ? ' · ${l10n.homeInProgress}'
        : (incomplete ? ' · ${l10n.homeIncomplete}' : '');
    final activeOrRecorded = hasRecord || isInProgress;
    final showDetails = !isFuture || activeOrRecorded;
    final displayTitle = activeOrRecorded ? title : l10n.homeRest;
    final semanticMood = showMood ? '，${l10n.homeMoodSemantics(mood!.label(l10n))}' : '';
    final semanticLabel = !showDetails
        ? datePrefix
        : '$datePrefix$statusSuffix，$displayTitle$semanticMood';

    final body = Semantics(
      container: true,
      label: semanticLabel,
      child: SizedBox(
        key: ValueKey<String>('${date.year}-${date.month}-${date.day}'),
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                '$datePrefix$statusSuffix',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: palette.muted,
                ),
              ),
            ),
            if (showDetails) ...[
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: activeOrRecorded ? palette.fg : palette.muted,
                  ),
                ),
              ),
              if (activeOrRecorded) ...[
                const SizedBox(height: 14),
                _buildMetricsWrap(context, palette),
                if (userNote.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    height: 40,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: glass.chip,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: glass.edge),
                    ),
                    child: Text(
                      userNote.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.fg,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );

    return AnimatedSwitcher(
      duration: disableAnimations
          ? const Duration(milliseconds: 200)
          : const Duration(milliseconds: 150),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topLeft,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        );
      },
      child: body,
    );
  }

  Widget _buildMetricsWrap(BuildContext context, YoursPalette palette) {
    final l10n = context.l10n;
    final freeOnly = setCount == 0 && freeRecordCount > 0;
    return Wrap(
      spacing: 20,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        if (!freeOnly) ...[
          _metricBlock(_formatVolume(volume.round()), 'kg', palette),
          _metricBlock('$setCount', l10n.homeMetricSetsUnit, palette),
        ],
        if (freeRecordCount > 0)
          _metricBlock('$freeRecordCount', l10n.homeMetricItemsUnit, palette),
        _metricBlock('$minutes', l10n.homeMetricMinutesUnit, palette),
      ],
    );
  }

  Widget _metricBlock(String value, String unit, YoursPalette palette) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'RobotoCondensed',
            fontSize: 30,
            height: 1.0,
            fontVariations: const [FontVariation('wght', 800)],
            color: palette.fg,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          unit,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: palette.muted,
          ),
        ),
      ],
    );
  }

  String _formatVolume(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    if (value < 0) {
      buffer.write('-');
    }
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
