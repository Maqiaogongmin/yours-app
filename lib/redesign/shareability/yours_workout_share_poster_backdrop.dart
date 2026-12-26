part of 'yours_workout_share_poster_page.dart';

class _PosterEmoSpec {
  const _PosterEmoSpec(this.x, this.y, this.size, this.ax, this.ay, this.period);

  final double x;
  final double y;
  final double size;
  final double ax;
  final double ay;
  final double period;
}

const List<_PosterEmoSpec> _kPosterEmoSpecs = <_PosterEmoSpec>[
  _PosterEmoSpec(14, 34, 118, 10, 8, 9),
  _PosterEmoSpec(238, 6, 92, 8, 10, 11),
  _PosterEmoSpec(132, 150, 150, 14, 9, 13),
  _PosterEmoSpec(-26, 214, 108, 9, 12, 10),
  _PosterEmoSpec(262, 196, 128, 12, 8, 12),
];

ImageProvider<Object> buildPosterPhotoProvider(
  String path, {
  required double devicePixelRatio,
}) {
  final effectiveRatio = math.max(
    devicePixelRatio * kPosterZoomScale,
    kPosterExportWidth / kPosterWidth,
  );
  return ResizeImage(
    FileImage(File(path)),
    width: (kPosterHeight * effectiveRatio * 4 / 3).ceil(),
    height: (kPosterWidth * effectiveRatio * 2.25).ceil(),
    policy: ResizeImagePolicy.fit,
  );
}

class _PosterBackground extends StatelessWidget {
  const _PosterBackground({
    required this.data,
    required this.kind,
    required this.photoPath,
    this.photoProvider,
  });

  final YoursWorkoutShareData data;
  final PosterKind kind;
  final String? photoPath;
  final ImageProvider<Object>? photoProvider;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final isDark = palette.brightness == Brightness.dark;

    if (kind == PosterKind.photo) {
      final path = photoPath?.trim();
      if (path != null && path.isNotEmpty) {
        final provider = photoProvider ??
            buildPosterPhotoProvider(
              path,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            );
        return Image(
          image: provider,
          fit: BoxFit.cover,
          errorBuilder: (context, _, _) => _photoPlaceholder(palette),
        );
      }
      return _photoPlaceholder(palette);
    }

    if (kind == PosterKind.mood) {
      final scope = _PosterWeatherScope.maybeOf(context);
      final weather = scope?.controller;
      final resources = scope?.resources;
      final moodAsset = data.mood?.asset;
      final emojiImage = moodAsset == null
          ? null
          : Image.asset(moodAsset, fit: BoxFit.contain, filterQuality: FilterQuality.medium);
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (weather != null && resources != null)
            PosterWeatherBackdrop(
              controller: weather,
              resources: resources,
              pixelRatio: scope!.exportPixelRatio,
            ),
          if (emojiImage != null)
            _PosterMoodEmojiOverlay(
              weather: weather,
              image: emojiImage,
            ),
        ],
      );
    }

    final glow = Positioned(
      left: kPosterWidth * 0.34 - 220,
      top: kPosterHeight * 0.40 - 220,
      width: 440,
      height: 440,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              palette.accent.withValues(alpha: 0.26),
              palette.accent.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        glow,
        Positioned(
          left: 2,
          top: 44,
          child: Text(
            '${data.date.day}',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: 'RobotoCondensed',
              fontSize: 272,
              height: 1.0,
              letterSpacing: -0.06 * 272,
              fontVariations: const <FontVariation>[FontVariation('wght', 800)],
              color: palette.accent.withValues(alpha: isDark ? 0.40 : 0.42),
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoPlaceholder(YoursPalette palette) {
    return ColoredBox(
      color: palette.bg,
      child: Align(
        alignment: const Alignment(0, -0.26),
        child: Icon(
          Icons.image_outlined,
          size: 44,
          color: palette.fg.withValues(alpha: 0.24),
        ),
      ),
    );
  }
}

class _PosterMoodEmojiOverlay extends StatelessWidget {
  const _PosterMoodEmojiOverlay({
    required this.weather,
    required this.image,
  });

  final PosterWeatherController? weather;
  final Widget image;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final listenable = weather;
    if (listenable == null) {
      return _buildCluster(0);
    }
    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final t = disableAnimations ? 0.0 : (listenable.scene?.age ?? 0.0);
        return _buildCluster(t);
      },
    );
  }

  Widget _buildCluster(double t) {
    const sc = kPosterWidth / 390.0;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        for (var i = 0; i < _kPosterEmoSpecs.length; i++)
          _place(_kPosterEmoSpecs[i], i, t, sc),
      ],
    );
  }

  Widget _place(_PosterEmoSpec spec, int i, double t, double sc) {
    final phase = i * 1.7;
    final w = 2 * math.pi / spec.period;
    final dx = (spec.x + spec.ax * math.sin(t * w + phase)) * sc;
    final dy = (spec.y + spec.ay * math.cos(0.8 * t * w + phase)) * sc * 1.24 + 14;
    final size = spec.size * sc;
    final angle = (6 * math.pi / 180) * math.sin(0.6 * t * w + phase);
    return Positioned(
      left: dx,
      top: dy,
      width: size,
      height: size,
      child: Transform.rotate(angle: angle, child: image),
    );
  }
}

class _RepickPhotoButton extends StatelessWidget {
  const _RepickPhotoButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final glass = context.yoursGlass;
    return Semantics(
      button: true,
      label: context.l10n.sharePosterChangePhoto,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.brightness == Brightness.light
                  ? Colors.white.withValues(alpha: 0.65)
                  : palette.surface.withValues(alpha: 0.72),
              border: Border.all(color: glass.edge),
            ),
            child: Icon(Icons.refresh_rounded, size: 17, color: palette.fg),
          ),
        ),
      ),
    );
  }
}

/// Frosted-glass Yours app icon badge placed on the poster top-left corner.
class _PosterBrandIcon extends StatelessWidget {
  const _PosterBrandIcon({
    required this.background,
    required this.tier,
  });

  final Widget background;
  final YoursGlassTier tier;

  @override
  Widget build(BuildContext context) {
    const size = 36.0;
    const radius = 10.0;
    final rr = BorderRadius.circular(radius);

    return SizedBox(
      key: const ValueKey<String>('share-poster-brand'),
      width: size,
      height: size,
      child: CustomPaint(
        painter: YoursOuterShadowPainter(
          cache: context.findAncestorStateOfType<_YoursWorkoutSharePosterPageState>()?._brandShadow,
          radius: radius,
          color: const Color(0x73000000),
          blur: 16,
          dy: 8,
          spread: -6,
          opacity: tier == YoursGlassTier.off ? 0.0 : 1.0,
        ),
        child: ClipRRect(
          borderRadius: rr,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (tier == YoursGlassTier.off)
                const ColoredBox(color: Color(0xFF111114))
              else ...<Widget>[
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: 6,
                    sigmaY: 6,
                    tileMode: ui.TileMode.clamp,
                  ),
                  child: ClipRect(
                    child: OverflowBox(
                      minWidth: kPosterWidth,
                      maxWidth: kPosterWidth,
                      minHeight: kPosterHeight,
                      maxHeight: kPosterHeight,
                      alignment: Alignment.topLeft,
                      child: Transform.translate(
                        offset: const Offset(-kPosterInset, -kPosterInset),
                        child: SizedBox(
                          width: kPosterWidth,
                          height: kPosterHeight,
                          child: background,
                        ),
                      ),
                    ),
                  ),
                ),
                const ColoredBox(color: Color(0xBD121216)),
              ],
              const Padding(
                padding: EdgeInsets.all(4),
                child: CustomPaint(painter: _YoursIconGlyphPainter()),
              ),
              const IgnorePointer(
                child: CustomPaint(
                  painter: YoursGlassRimStrokePainter(
                    radius: radius,
                    rim: Color(0x59FFFFFF),
                    edge: Color(0x29FFFFFF),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YoursIconGlyphPainter extends CustomPainter {
  const _YoursIconGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final s = size.shortestSide / 1024.0;
    final shader = const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: <Color>[Color(0xFFC44A20), Color(0xFFE8793A)],
    ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(310 * s, 760 * s)
      ..lineTo(310 * s, 535 * s)
      ..lineTo(512 * s, 295 * s)
      ..lineTo(714 * s, 535 * s)
      ..lineTo(714 * s, 760 * s);

    canvas.drawPath(
      path,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 96 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      Offset(512 * s, 248 * s),
      52 * s,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_YoursIconGlyphPainter oldDelegate) => false;
}
