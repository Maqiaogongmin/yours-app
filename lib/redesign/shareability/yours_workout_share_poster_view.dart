part of 'yours_workout_share_poster_page.dart';

class _SharePosterView extends StatelessWidget {
  const _SharePosterView({
    required this.data,
    required this.kind,
    required this.snapshot,
    required this.posterIndex,
    required this.layout,
    required this.exportKey,
    required this.frontIndexListenable,
    required this.stackScaleListenable,
    required this.photoPath,
    required this.glintToken,
    required this.elementKeys,
    required this.recentlyRestored,
    required this.onRemoveElement,
    required this.onPickPhoto,
    required this.onToggleZoom,
    required this.onCardTouchChanged,
  });

  final YoursWorkoutShareData data;
  final PosterKind kind;
  final SnapshotController? snapshot;
  final int posterIndex;
  final PosterLayout layout;
  final GlobalKey exportKey;
  final ValueListenable<int> frontIndexListenable;
  final ValueListenable<double> stackScaleListenable;
  final String? photoPath;
  final int glintToken;
  final Map<PosterElement, GlobalKey> elementKeys;
  final PosterElement? recentlyRestored;
  final ValueChanged<PosterElement> onRemoveElement;
  final VoidCallback onPickPhoto;
  final VoidCallback onToggleZoom;
  final ValueChanged<bool> onCardTouchChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final tier = YoursGlassTier.of(context);
    final trimmedPhoto = photoPath?.trim();
    final hasPhoto =
        kind == PosterKind.photo && trimmedPhoto != null && trimmedPhoto.isNotEmpty;
    final photoProvider = hasPhoto
        ? context
              .findAncestorStateOfType<_YoursWorkoutSharePosterPageState>()
              ?._resolvePhotoProvider(
                trimmedPhoto,
                MediaQuery.devicePixelRatioOf(context),
              )
        : null;
    final background = _PosterBackground(
      data: data,
      kind: kind,
      photoPath: photoPath,
      photoProvider: photoProvider,
    );
    final solidBackground = DecoratedBox(
      decoration: BoxDecoration(color: palette.bg),
      child: background,
    );
    final radius = BorderRadius.circular(kPosterRadius);

    final posterArtwork = SizedBox(
      width: kPosterWidth,
      height: kPosterHeight,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          solidBackground,
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (frontIndexListenable.value != posterIndex) {
                  return;
                }
                if (kind == PosterKind.photo && !hasPhoto) {
                  onPickPhoto();
                } else {
                  onToggleZoom();
                }
              },
              child: const SizedBox.expand(),
            ),
          ),
          ListenableBuilder(
            listenable: layout.revision,
            builder: (context, _) {
              if (!layout.isVisible(PosterElement.brand)) {
                return const SizedBox.shrink();
              }
              return Positioned(
                left: kPosterInset,
                top: kPosterInset,
                child: _RemovableElementTap(
                  elementKey: elementKeys[PosterElement.brand]!,
                  justRestored: recentlyRestored == PosterElement.brand,
                  semanticLabel: l10n.sharePosterBrand,
                  hideHint: l10n.sharePosterHideElement,
                  onRemove: () {
                    if (frontIndexListenable.value == posterIndex) {
                      onRemoveElement(PosterElement.brand);
                    }
                  },
                  child: _PosterBrandIcon(
                    background: background,
                    tier: tier,
                  ),
                ),
              );
            },
          ),
          CustomSingleChildLayout(
            delegate: _CardAnchor(layout),
            child: _PosterGlassCard(
              data: data,
              layout: layout,
              background: solidBackground,
              posterIndex: posterIndex,
              frontIndexListenable: frontIndexListenable,
              stackScaleListenable: stackScaleListenable,
              tier: tier,
              elementKeys: elementKeys,
              recentlyRestored: recentlyRestored,
              onRemove: onRemoveElement,
              onTouchChanged: onCardTouchChanged,
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      key: ValueKey<String>('share-poster-${kind.name}'),
      width: kPosterWidth,
      height: kPosterHeight,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          RepaintBoundary(
            key: exportKey,
            child: ClipRRect(
              borderRadius: radius,
              child: snapshot == null
                  ? posterArtwork
                  : SnapshotWidget(controller: snapshot!, child: posterArtwork),
            ),
          ),
          Positioned.fill(
            child: YoursWorkoutSheenOverlay(
              triggerId: glintToken,
              radius: kPosterRadius,
              duration: const Duration(milliseconds: 900),
            ),
          ),
          if (hasPhoto)
            ValueListenableBuilder<int>(
              valueListenable: frontIndexListenable,
              builder: (context, front, _) {
                if (front != posterIndex) {
                  return const SizedBox.shrink();
                }
                return Positioned(
                  right: kPosterInset,
                  top: kPosterInset,
                  child: _RepickPhotoButton(onPressed: onPickPhoto),
                );
              },
            ),
        ],
      ),
    );
  }
}
const _slotShadowInset = 84.0;

ui.Image _paintSlotShadow(YoursPalette palette) {
  // All slots use the same shadow, even as they rotate and fan out.
  const scale = 2.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  final painter = BoxDecoration(
    borderRadius: BorderRadius.circular(kPosterRadius),
    boxShadow: _posterSlotShadows(palette),
  ).createBoxPainter();
  const size = Size(kPosterWidth, kPosterHeight);
  painter.paint(
    canvas,
    const Offset(_slotShadowInset, _slotShadowInset),
    const ImageConfiguration(size: size),
  );
  painter.dispose();
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    ((size.width + 2 * _slotShadowInset) * scale).ceil(),
    ((size.height + 2 * _slotShadowInset) * scale).ceil(),
  );
  picture.dispose();
  return image;
}


List<BoxShadow> _posterSlotShadows(YoursPalette palette) {
  return <BoxShadow>[
    BoxShadow(
      color: palette.fg.withValues(alpha: 0.08),
      blurRadius: 1,
      spreadRadius: 0.5,
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.24),
      blurRadius: 44,
      offset: const Offset(0, 26),
      spreadRadius: -24,
    ),
  ];
}

class _TransformedPosterSlot extends StatelessWidget {
  const _TransformedPosterSlot({
    required this.slot,
    required this.isFront,
    required this.baseScale,
    required this.zoomE,
    required this.zoomCtrlValue,
    required this.zoomingIn,
    required this.zoomAnimating,
    required this.snapScale,
    required this.spread,
    required this.child,
  });

  final StackSlot slot;
  final bool isFront;
  final double baseScale;
  final double zoomE;
  final double zoomCtrlValue;
  final bool zoomingIn;
  final bool zoomAnimating;
  final double snapScale;
  final double spread;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = isFront ? 1.0 : spread;
    final dx = slot.dx * s * (1 - 0.7 * zoomE) * baseScale;
    final dy = slot.dy * s * (1 - 0.5 * zoomE) * baseScale;
    final rotRad = slot.rotDeg * s * (1 - 0.6 * zoomE) * math.pi / 180;
    final zoomScale = isFront ? ui.lerpDouble(1.0, kPosterZoomScale, zoomE)! : 1.0;
    final totalScale = baseScale * zoomScale * (isFront ? snapScale : 1.0);

    final settleFactor = zoomingIn ? (1 - zoomE) : (1 - zoomCtrlValue);
    final tiltX = !isFront || !zoomAnimating
        ? 0.0
        : (zoomingIn ? 9.0 : -5.0) * settleFactor * math.pi / 180;
    final tiltY = !isFront || !zoomAnimating || !zoomingIn
        ? 0.0
        : -4.0 * settleFactor * math.pi / 180;

    final matrix = Matrix4.identity()..translateByDouble(dx, dy, 0.0, 1.0);
    if (tiltX != 0 || tiltY != 0) {
      matrix
        ..setEntry(3, 2, 1 / 1100)
        ..rotateX(tiltX)
        ..rotateY(tiltY);
    }
    if (rotRad != 0) {
      matrix.rotateZ(rotRad);
    }
    if (totalScale != 1.0) {
      matrix.scaleByDouble(totalScale, totalScale, 1.0, 1.0);
    }

    final slotOpacity =
        (isFront ? slot.opacity : slot.opacity * spread).clamp(0.0, 1.0);
    return Positioned.fill(
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        // Rasterize before rotation so the glass and shadows stay in poster coordinates.
        filterQuality: isHarmonyOS && (rotRad != 0 || tiltX != 0 || tiltY != 0) ? FilterQuality.low : null,
        child: Center(
          child: Opacity(opacity: slotOpacity, child: child),
        ),
      ),
    );
  }
}
