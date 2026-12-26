library;

import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Opens a floating rounded bottom sheet designed to host a [YoursMorphSheet].
Future<T?> showYoursMorphSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.34),
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    builder: builder,
  );
}

/// Floating elevated bottom sheet shell that smoothly morphs height and
/// content in place across child state transitions.
class YoursMorphSheet extends StatelessWidget {
  const YoursMorphSheet({
    super.key,
    required this.child,
    this.locked = false,
    this.maxHeightFactor = 0.84,
  });

  final Widget child;
  final bool locked;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final availableHeight = screenHeight - viewInsets.bottom - 24;
    final cappedMax = screenHeight * maxHeightFactor;
    final maxHeight = availableHeight < 240
        ? 240.0
        : (availableHeight < cappedMax ? availableHeight : cappedMax);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: !locked,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: locked ? (_) {} : null,
        onVerticalDragUpdate: locked ? (_) {} : null,
        child: AnimatedPadding(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: RepaintBoundary(
              child: Container(
                margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                constraints: BoxConstraints(maxHeight: maxHeight),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                decoration: BoxDecoration(
                  color: context.yoursSurface(YoursSurfaceRole.elevated),
                  borderRadius: BorderRadius.circular(
                    context.yoursRadius(YoursRadiusRole.sheet),
                  ),
                  border: Border.all(color: palette.border),
                  boxShadow: context.yoursSheetShadow,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 5,
                          decoration: BoxDecoration(
                            color: palette.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.zero,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: AnimatedSize(
                            duration: disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 360),
                            curve: const Cubic(0.2, 0.9, 0.25, 1),
                            alignment: Alignment.bottomCenter,
                            child: AnimatedSwitcher(
                              duration: disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                );
                              },
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
