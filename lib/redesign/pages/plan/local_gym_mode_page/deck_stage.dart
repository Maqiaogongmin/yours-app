part of '../local_gym_mode_page.dart';

class _GymDeckStage extends StatelessWidget {
  const _GymDeckStage({
    required this.keyboardOpen,
    required this.isTabletLandscape,
    required this.total,
    required this.deck,
    required this.isDraggingCard,
    required this.celebrationActive,
    required this.sessionFlatIndex,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDragCancel,
    required this.cardBuilder,
  });

  final bool keyboardOpen;
  final bool isTabletLandscape;
  final int total;
  final DeckPosition deck;
  final bool isDraggingCard;
  final bool celebrationActive;
  final int sessionFlatIndex;
  final VoidCallback onDragStart;
  final void Function(double deltaDx, double stageWidth) onDragUpdate;
  final void Function(double velocity, double stageWidth) onDragEnd;
  final ValueChanged<double> onDragCancel;
  final Widget Function(BuildContext context, int index, double d, Size stageSize, bool editable)
      cardBuilder;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isTabletLandscape ? 440 : double.infinity,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topPad = keyboardOpen ? 8.0 : 32.0;
            final cardHeight = keyboardOpen
                ? constraints.maxHeight.clamp(240.0, 420.0)
                : (constraints.maxHeight - topPad - 12).clamp(360.0, 420.0);
            final stageWidth = math.max(1.0, constraints.maxWidth - 44);
            final stageSize = Size(stageWidth, cardHeight);

            final stage = GestureDetector(
              key: const ValueKey('gym-card-stage'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) => onDragStart(),
              onHorizontalDragUpdate: (d) => onDragUpdate(d.delta.dx, stageWidth),
              onHorizontalDragEnd: (d) => onDragEnd(d.primaryVelocity ?? 0, stageWidth),
              onHorizontalDragCancel: () => onDragCancel(stageWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, topPad, 22, keyboardOpen ? 8 : 0),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    height: cardHeight,
                    width: stageWidth,
                    child: AnimatedBuilder(
                      animation: deck.anim,
                      builder: (context, _) {
                        final pos = deck.value;
                        final nearest = deck.nearest;
                        final visible = <int>[
                          for (var i = 0; i < total; i++)
                            if (i - pos > -1.35 && i - pos < 3.6) i,
                        ]..sort((a, b) => b.compareTo(a));
                        final settledFront =
                            !isDraggingCard &&
                            deck.isSettled &&
                            !celebrationActive &&
                            nearest == sessionFlatIndex;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (final i in visible)
                              Positioned.fill(
                                key: ValueKey<int>(i),
                                child: cardBuilder(
                                  context,
                                  i,
                                  i - pos,
                                  stageSize,
                                  settledFront && i == nearest,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
            return isHarmonyOS ? WorkoutDeckLayers(child: stage) : stage;
          },
        ),
      ),
    );
  }
}
