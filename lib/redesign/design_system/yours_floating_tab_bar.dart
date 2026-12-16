library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/design_system/yours_glass_tabs.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Floating Liquid Glass bottom navigation bar backed by [GlassTabs].
class YoursFloatingTabBar extends StatelessWidget {
  const YoursFloatingTabBar({
    super.key,
    required this.count,
    required this.selectedIndex,
    required this.onChanged,
    required this.itemBuilder,
    required this.semanticLabels,
    required this.semanticGroupLabel,
    this.showScrim = true,
  });

  final int count;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final GlassTabItemBuilder itemBuilder;
  final List<String> semanticLabels;
  final String semanticGroupLabel;
  final bool showScrim;

  static const double barHeight = 62;
  static const double barRadius = barHeight / 2;

  static ({double side, double bottomGap}) _insets(MediaQueryData mq) {
    final side = math.max(
      14.0,
      math.max(mq.systemGestureInsets.left, mq.systemGestureInsets.right),
    );
    final bottomGap = math.max(12.0, mq.viewPadding.bottom - 12);
    return (side: side, bottomGap: bottomGap);
  }

  /// Screen-space geometry of the floating pill in [MainShell]'s viewport.
  static Rect barRect(Size viewportSize, MediaQueryData mq) {
    final insets = _insets(mq);
    final top = viewportSize.height - insets.bottomGap - barHeight;
    return Rect.fromLTWH(
      insets.side,
      top,
      math.max(0.0, viewportSize.width - insets.side * 2),
      barHeight,
    );
  }

  static double contentBottomPadding(BuildContext context) =>
      context.shellBottomInset + 20;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final insets = _insets(MediaQuery.of(context));
    const scrimTop = 14.0;

    return SizedBox(
      height: barHeight + insets.bottomGap + scrimTop,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (showScrim)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.55, 1.0],
                      colors: [
                        palette.bg.withValues(alpha: 0.0),
                        palette.bg.withValues(alpha: 0.88),
                        palette.bg,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(insets.side, scrimTop, insets.side, insets.bottomGap),
            child: _GlassBarSurface(
              child: GlassTabs(
                count: count,
                selected: selectedIndex,
                onChanged: onChanged,
                height: barHeight,
                padding: 4,
                lensShrink: 4,
                style: GlassTabsStyle.bar(palette, glass),
                semanticLabels: semanticLabels,
                semanticGroupLabel: semanticGroupLabel,
                itemBuilder: itemBuilder,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon + single-line label content inside a [YoursFloatingTabBar] item.
class YoursFloatingTabItem extends StatelessWidget {
  const YoursFloatingTabItem({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.insideLens = false,
  });

  final Widget icon;
  final String label;
  final Color color;
  final bool insideLens;

  @override
  Widget build(BuildContext context) {
    final iconWidget = SizedBox(
      height: 26,
      child: Center(child: icon),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _GlassBarSurface extends StatelessWidget {
  const _GlassBarSurface({required this.child});

  final Widget child;

  static const double _radius = YoursFloatingTabBar.barRadius;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    final tier = YoursGlassTier.of(context);
    final isDark = palette.brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(_radius);

    if (tier == YoursGlassTier.off) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: borderRadius,
          border: Border.all(color: palette.border, width: 0.5),
        ),
        child: ClipRRect(borderRadius: borderRadius, child: child),
      );
    }

    if (tier == YoursGlassTier.lite) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: 0.92),
          borderRadius: borderRadius,
          border: Border.all(color: glass.edge),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.10),
              blurRadius: 18,
              offset: const Offset(0, 8),
              spreadRadius: -6,
            ),
          ],
        ),
        child: ClipRRect(borderRadius: borderRadius, child: child),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: 8,
                      sigmaY: 8,
                      tileMode: ui.TileMode.clamp,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.surface.withValues(alpha: 0.78),
                      ),
                      child: CustomPaint(
                        foregroundPainter: YoursGlassRimStrokePainter(
                          radius: _radius,
                          rim: context.yoursGlassTopHighlight,
                          edge: glass.edge,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ClipRRect(borderRadius: borderRadius, child: child),
        ],
      ),
    );
  }
}
