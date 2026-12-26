library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:yours/redesign/data/harmony_sqlite.dart' show isHarmonyOS;
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Whether to cache static glass shadows and off-front snapshots as raster
/// textures on platforms without Core Animation offload.
bool get useYoursGlassRasterCache =>
    !kIsWeb && (isHarmonyOS || defaultTargetPlatform == TargetPlatform.android);

enum YoursGlassTier {
  full,
  lite,
  off
  ;

  static YoursGlassTier of(BuildContext context) {
    if (MediaQuery.highContrastOf(context)) {
      return YoursGlassTier.off;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return YoursGlassTier.full;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return ui.ImageFilter.isShaderFilterSupported ? YoursGlassTier.full : YoursGlassTier.lite;
    }
    return YoursGlassTier.lite;
  }
}

@immutable
class YoursGlass extends ThemeExtension<YoursGlass> {
  const YoursGlass({
    required this.fillTop,
    required this.fillMid,
    required this.fillBottom,
    required this.rim,
    required this.edge,
    required this.chip,
    required this.chipBorder,
    required this.cap,
    required this.frost,
    required this.frostSolid,
    required this.shadow,
    required this.shadowSpread,
    required this.solidFill,
    required this.bgNumberAlpha,
    required this.chromaticLeft,
    required this.chromaticRight,
    required this.dayCardTint,
    required this.dayCardSolid,
    required this.dayCardShadow,
    required this.dayCardSpread,
    required this.shareBg,
  });

  final Color fillTop;
  final Color fillMid;
  final Color fillBottom;
  final Color rim;
  final Color edge;
  final Color chip;
  final Color chipBorder;
  final Color cap;
  final Color frost;
  final Color frostSolid;
  final Color shadow;
  final double shadowSpread;
  final Color solidFill;
  final double bgNumberAlpha;
  final Color chromaticLeft;
  final Color chromaticRight;
  final Color dayCardTint;
  final Color dayCardSolid;
  final Color dayCardShadow;
  final double dayCardSpread;
  final Color shareBg;

  static final light = YoursGlass(
    fillTop: const Color(0xC2FFFFFF),
    fillMid: const Color(0x6BFFFFFF),
    fillBottom: const Color(0x99FFFFFF),
    rim: const Color(0xFFFFFFFF),
    edge: const Color(0x99FFFFFF),
    chip: const Color(0x8CFFFFFF),
    chipBorder: YoursPalette.light.border,
    cap: const Color(0xBDFFFFFF),
    frost: const Color(0x80FFFFFF),
    frostSolid: const Color(0xE8FFFFFF),
    shadow: const Color(0x5C1E1E24),
    shadowSpread: -26,
    solidFill: YoursPalette.light.elevated,
    bgNumberAlpha: 0.54,
    chromaticLeft: const Color(0x8CD86F32),
    chromaticRight: const Color(0x735A96FF),
    dayCardTint: const Color(0xA8FFFFFF),
    dayCardSolid: YoursPalette.light.surface,
    dayCardShadow: const Color(0x5C1E1E24),
    dayCardSpread: -28,
    shareBg: const Color(0xFFF5F5F6),
  );

  static final dark = YoursGlass(
    fillTop: const Color(0x29FFFFFF),
    fillMid: const Color(0x0DFFFFFF),
    fillBottom: const Color(0x17FFFFFF),
    rim: const Color(0x80FFFFFF),
    edge: const Color(0x24FFFFFF),
    chip: const Color(0x14FFFFFF),
    chipBorder: const Color(0x38FFFFFF),
    cap: const Color(0xBD2B2B39),
    frost: const Color(0x52242431),
    frostSolid: const Color(0xE6242431),
    shadow: const Color(0xBF000000),
    shadowSpread: -24,
    solidFill: YoursPalette.dark.elevated,
    bgNumberAlpha: 0.66,
    chromaticLeft: const Color(0x8CE8793A),
    chromaticRight: const Color(0x735A96FF),
    dayCardTint: const Color(0xCC242431),
    dayCardSolid: YoursPalette.dark.surface,
    dayCardShadow: const Color(0xB3000000),
    dayCardSpread: -24,
    shareBg: const Color(0xFF202028),
  );

  @override
  YoursGlass copyWith({
    Color? fillTop,
    Color? fillMid,
    Color? fillBottom,
    Color? rim,
    Color? edge,
    Color? chip,
    Color? chipBorder,
    Color? cap,
    Color? frost,
    Color? frostSolid,
    Color? shadow,
    double? shadowSpread,
    Color? solidFill,
    double? bgNumberAlpha,
    Color? chromaticLeft,
    Color? chromaticRight,
    Color? dayCardTint,
    Color? dayCardSolid,
    Color? dayCardShadow,
    double? dayCardSpread,
    Color? shareBg,
  }) {
    return YoursGlass(
      fillTop: fillTop ?? this.fillTop,
      fillMid: fillMid ?? this.fillMid,
      fillBottom: fillBottom ?? this.fillBottom,
      rim: rim ?? this.rim,
      edge: edge ?? this.edge,
      chip: chip ?? this.chip,
      chipBorder: chipBorder ?? this.chipBorder,
      cap: cap ?? this.cap,
      frost: frost ?? this.frost,
      frostSolid: frostSolid ?? this.frostSolid,
      shadow: shadow ?? this.shadow,
      shadowSpread: shadowSpread ?? this.shadowSpread,
      solidFill: solidFill ?? this.solidFill,
      bgNumberAlpha: bgNumberAlpha ?? this.bgNumberAlpha,
      chromaticLeft: chromaticLeft ?? this.chromaticLeft,
      chromaticRight: chromaticRight ?? this.chromaticRight,
      dayCardTint: dayCardTint ?? this.dayCardTint,
      dayCardSolid: dayCardSolid ?? this.dayCardSolid,
      dayCardShadow: dayCardShadow ?? this.dayCardShadow,
      dayCardSpread: dayCardSpread ?? this.dayCardSpread,
      shareBg: shareBg ?? this.shareBg,
    );
  }

  @override
  YoursGlass lerp(ThemeExtension<YoursGlass>? other, double t) {
    if (other is! YoursGlass) {
      return this;
    }
    return YoursGlass(
      fillTop: Color.lerp(fillTop, other.fillTop, t)!,
      fillMid: Color.lerp(fillMid, other.fillMid, t)!,
      fillBottom: Color.lerp(fillBottom, other.fillBottom, t)!,
      rim: Color.lerp(rim, other.rim, t)!,
      edge: Color.lerp(edge, other.edge, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      chipBorder: Color.lerp(chipBorder, other.chipBorder, t)!,
      cap: Color.lerp(cap, other.cap, t)!,
      frost: Color.lerp(frost, other.frost, t)!,
      frostSolid: Color.lerp(frostSolid, other.frostSolid, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      shadowSpread: shadowSpread + (other.shadowSpread - shadowSpread) * t,
      solidFill: Color.lerp(solidFill, other.solidFill, t)!,
      bgNumberAlpha: bgNumberAlpha + (other.bgNumberAlpha - bgNumberAlpha) * t,
      chromaticLeft: Color.lerp(chromaticLeft, other.chromaticLeft, t)!,
      chromaticRight: Color.lerp(chromaticRight, other.chromaticRight, t)!,
      dayCardTint: Color.lerp(dayCardTint, other.dayCardTint, t)!,
      dayCardSolid: Color.lerp(dayCardSolid, other.dayCardSolid, t)!,
      dayCardShadow: Color.lerp(dayCardShadow, other.dayCardShadow, t)!,
      dayCardSpread: dayCardSpread + (other.dayCardSpread - dayCardSpread) * t,
      shareBg: Color.lerp(shareBg, other.shareBg, t)!,
    );
  }
}

extension YoursGlassContext on BuildContext {
  Color? get yoursGlassTopHighlight =>
      yoursPalette.brightness == Brightness.dark ? null : yoursGlass.rim;

  YoursGlass get yoursGlass =>
      Theme.of(this).extension<YoursGlass>() ??
      (Theme.of(this).brightness == Brightness.light ? YoursGlass.light : YoursGlass.dark);
}

List<double> _saturationMatrix(double s) {
  final invS = 1.0 - s;
  const rw = 0.2126;
  const gw = 0.7152;
  const bw = 0.0722;
  final r = invS * rw;
  final g = invS * gw;
  final b = invS * bw;
  return <double>[
    r + s,
    g,
    b,
    0,
    0,
    r,
    g + s,
    b,
    0,
    0,
    r,
    g,
    b + s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

/// Composes Gaussian backdrop blur with saturation boost matching CSS
/// `backdrop-filter: blur(...) saturate(...)`.
ui.ImageFilter yoursBackdropGlassFilter({
  required double sigma,
  double saturation = 1.0,
}) {
  final blur = ui.ImageFilter.blur(
    sigmaX: sigma,
    sigmaY: sigma,
    tileMode: ui.TileMode.clamp,
  );
  if ((saturation - 1.0).abs() < 0.01) {
    return blur;
  }
  return ui.ImageFilter.compose(
    outer: ui.ColorFilter.matrix(_saturationMatrix(saturation)),
    inner: blur,
  );
}

/// Translucent glass card surface with optional cutout drop shadow, grouped
/// backdrop blur, specular top sheen, and chromatic-tinted rim stroke.
class YoursGlassSurface extends StatelessWidget {
  static const _cardShadowBlur = 46.0;
  static const _cardShadowOffset = 30.0;

  static EdgeInsets cardShadowInsets(BuildContext context) => YoursOuterShadowPainter.insets(
    _cardShadowBlur,
    _cardShadowOffset,
    context.yoursGlass.shadowSpread,
  );

  const YoursGlassSurface({
    super.key,
    required this.child,
    this.radius = 30,
    this.tint,
    this.live = true,
    this.empty = false,
    this.useCapFill = false,
    this.showShadow = true,
    this.shadowOpacity = 1.0,
  });

  final Widget child;
  final double radius;
  final Color? tint;
  final bool live;
  final bool empty;
  final bool useCapFill;
  final bool showShadow;
  final double shadowOpacity;

  static ui.ImageFilter backdropFilter(
    YoursGlassTier tier,
    bool isDark, {
    bool useCapFill = false,
  }) {
    final full = tier == YoursGlassTier.full;
    return yoursBackdropGlassFilter(
      sigma: useCapFill ? (full ? 8 : 5) : (full ? 24 : 12),
      saturation: useCapFill ? (isDark ? 1.35 : 1.2) : (isDark ? 1.85 : 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = context.yoursGlass;
    final isDark = context.yoursPalette.brightness == Brightness.dark;
    final tier = YoursGlassTier.of(context);
    final borderRadius = BorderRadius.circular(radius);

    final List<Color> fillColors;
    if (tier == YoursGlassTier.off) {
      final solid = useCapFill ? g.frostSolid : g.solidFill;
      fillColors = [solid, solid, solid];
    } else if (useCapFill) {
      fillColors = [g.cap, g.cap, g.cap];
    } else if (!live) {
      final scale = isDark ? 0.45 : 1.0;
      fillColors = [
        g.fillTop.withValues(alpha: g.fillTop.a * 0.85 * scale),
        g.fillMid.withValues(alpha: g.fillMid.a * 0.68 * scale),
        g.fillBottom.withValues(alpha: g.fillBottom.a * 0.78 * scale),
      ];
    } else {
      fillColors = [g.fillTop, g.fillMid, g.fillBottom];
    }

    final decoration = BoxDecoration(
      borderRadius: borderRadius,
      gradient: LinearGradient(
        begin: const Alignment(-0.55, -1),
        end: const Alignment(0.55, 1),
        colors: fillColors,
        stops: const [0, 0.52, 1],
      ),
    );
    final rim = _RimPainter(
      radius: radius,
      rim: g.rim,
      edge: g.edge,
      tint: useCapFill ? null : tint,
      chromaticLeft: !useCapFill && tier != YoursGlassTier.off
          ? g.chromaticLeft
          : Colors.transparent,
      chromaticRight: !useCapFill && tier != YoursGlassTier.off
          ? g.chromaticRight
          : Colors.transparent,
    );
    final specular = !useCapFill && tier != YoursGlassTier.off
        ? _SpecularPainter(rim: g.rim)
        : null;
    final layers = context.findAncestorStateOfType<_WorkoutDeckLayersState>();
    final cached = layers != null && !useCapFill && !live && empty;
    Widget surface = cached
        ? CustomPaint(
            painter: _CardBack(layers, decoration, specular, rim),
            child: const SizedBox.expand(),
          )
        : DecoratedBox(
            decoration: decoration,
            child: CustomPaint(painter: specular, foregroundPainter: rim, child: child),
          );

    // Deck cards blur the scene before projection. The floating rest bar
    // still samples the live card immediately below it.
    if (live && (layers == null || useCapFill) && tier != YoursGlassTier.off) {
      surface = BackdropFilter(
        filter: backdropFilter(tier, isDark, useCapFill: useCapFill),
        child: surface,
      );
    }

    final clipped = cached ? surface : ClipRRect(borderRadius: borderRadius, child: surface);
    if (!showShadow || shadowOpacity <= 0.01 || tier == YoursGlassTier.off) {
      return clipped;
    }
    return CustomPaint(
      painter: YoursOuterShadowPainter(
        cache: layers?.cache,
        radius: radius,
        color: g.shadow,
        blur: useCapFill ? 24 : _cardShadowBlur,
        dy: useCapFill ? 12 : _cardShadowOffset,
        spread: useCapFill ? -12 : g.shadowSpread,
        opacity: shadowOpacity.clamp(0.0, 1.0),
      ),
      child: clipped,
    );
  }
}

// Equal-sized cards and stepper buttons share their untransformed shadows.
// Keep the images local to the deck, including its current pixel density.
class WorkoutDeckLayers extends StatefulWidget {
  const WorkoutDeckLayers({super.key, required this.child});

  static bool active(BuildContext context) =>
      context.findAncestorStateOfType<_WorkoutDeckLayersState>() != null;

  final Widget child;

  @override
  State<WorkoutDeckLayers> createState() => _WorkoutDeckLayersState();
}

class _WorkoutDeckLayersState extends State<WorkoutDeckLayers> {
  final cache = YoursGlassCache._deck();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cache.clear();
    // Window and keyboard changes can resize the deck.
    cache.scale = MediaQuery.of(context).devicePixelRatio;
    Theme.of(context);
  }

  @override
  void dispose() {
    cache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Standalone controls keep only their current image. The deck shares the
// same card backs and button shadows across all visible sets.
class YoursGlassCache {
  YoursGlassCache() : _shared = false;
  YoursGlassCache._deck() : _shared = true;

  final bool _shared;
  final _images = <Object, ui.Image>{};
  late double scale;

  void clear() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  void _draw(
    Canvas canvas,
    Rect bounds,
    Object style,
    void Function(Canvas) paint, {
    double opacity = 1,
  }) {
    final source = Offset.zero & (bounds.size * scale);
    final key = (bounds.size, scale, style);
    if (!_shared && !_images.containsKey(key)) {
      clear();
    }
    final image = _images.putIfAbsent(key, () {
      final recorder = ui.PictureRecorder();
      final local = Canvas(recorder)
        ..scale(scale)
        ..translate(-bounds.left, -bounds.top);
      paint(local);
      final picture = recorder.endRecording();
      final image = picture.toImageSync(source.width.ceil(), source.height.ceil());
      picture.dispose();
      return image;
    });
    canvas.drawImageRect(
      image,
      source,
      bounds,
      Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..filterQuality = FilterQuality.low,
    );
  }
}

class YoursOuterShadowPainter extends CustomPainter {
  YoursOuterShadowPainter({
    this.cache,
    required this.radius,
    required this.color,
    required this.blur,
    required this.dy,
    required this.spread,
    required this.opacity,
  });

  final YoursGlassCache? cache;
  final double radius;
  final Color color;
  final double blur;
  final double dy;
  final double spread;
  final double opacity;

  // Include three standard deviations of both shadow masks.
  static EdgeInsets insets(double blur, double dy, double spread) {
    final extent = (blur * 1.5 + spread).ceilToDouble();
    final side = math.max(extent, 12.0);
    return EdgeInsets.fromLTRB(side, math.max(extent - dy, 9.0), side, math.max(extent + dy, 15.0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final owner = cache;
    if (owner == null) {
      _draw(canvas, size, opacity);
      return;
    }
    final bounds = insets(blur, dy, spread).inflateRect(Offset.zero & size);
    owner._draw(
      canvas,
      bounds,
      (radius, color, blur, dy, spread),
      (local) => _draw(local, size, 1),
      opacity: opacity,
    );
  }

  void _draw(Canvas canvas, Size size, double opacity) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(blur * 2 + dy + 20))
        ..addRRect(rr),
    );
    canvas.drawRRect(
      rr.shift(Offset(0, dy)).inflate(spread),
      Paint()
        ..color = color.withValues(alpha: color.a * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
    );
    canvas.drawRRect(
      rr.shift(const Offset(0, 3)),
      Paint()
        ..color = color.withValues(alpha: color.a * 0.14 * opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(YoursOuterShadowPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.color != color ||
        oldDelegate.blur != blur ||
        oldDelegate.dy != dy ||
        oldDelegate.spread != spread ||
        (oldDelegate.opacity - opacity).abs() > 0.01;
  }
}

class _CardBack extends CustomPainter {
  _CardBack(this.layers, this.decoration, this.specular, this.rim);
  final _WorkoutDeckLayersState layers;
  final BoxDecoration decoration;
  final _SpecularPainter? specular;
  final _RimPainter rim;
  @override
  void paint(Canvas canvas, Size size) {
    layers.cache._draw(canvas, Offset.zero & size, (rim.radius, rim.tint), (local) {
      local.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(rim.radius)));
      final painter = decoration.createBoxPainter();
      painter.paint(local, Offset.zero, ImageConfiguration(size: size));
      painter.dispose();
      specular?.paint(local, size);
      rim.paint(local, size);
    });
  }

  @override
  bool shouldRepaint(_CardBack oldDelegate) =>
      rim.shouldRepaint(oldDelegate.rim) || decoration != oldDelegate.decoration;
}

class _SpecularPainter extends CustomPainter {
  _SpecularPainter({required this.rim});

  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rx = size.width * 0.90;
    final ry = size.height * 0.46;
    final cx = size.width * 0.30;
    final cy = -size.height * 0.06;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(1.0, ry / math.max(1.0, rx));
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        rx,
        [rim.withValues(alpha: 0.22), rim.withValues(alpha: 0.0)],
        const [0.0, 0.62],
      );
    canvas.drawCircle(Offset.zero, rx, paint);
    canvas.restore();
    if (size.isEmpty) {
      canvas.drawRect(rect, Paint()..color = Colors.transparent);
    }
  }

  @override
  bool shouldRepaint(_SpecularPainter oldDelegate) {
    return oldDelegate.rim != rim;
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter({
    required this.radius,
    required this.rim,
    required this.edge,
    required this.tint,
    required this.chromaticLeft,
    required this.chromaticRight,
  });

  final double radius;
  final Color rim;
  final Color edge;
  final Color? tint;
  final Color chromaticLeft;
  final Color chromaticRight;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = LinearGradient(
        begin: const Alignment(-0.7, -1),
        end: const Alignment(0.7, 1),
        colors: [
          rim,
          edge,
          edge.withValues(alpha: 0.0),
          (tint ?? edge).withValues(alpha: 0.75),
        ],
        stops: const [0.0, 0.30, 0.55, 1.0],
      ).createShader(Offset.zero & size);

    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1),
      Paint()..color = rim.withValues(alpha: 0.85),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 18, size.width, 18),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [rim.withValues(alpha: 0.0), rim.withValues(alpha: 0.22)],
        ).createShader(Rect.fromLTWH(0, size.height - 18, size.width, 18)),
    );
    if (chromaticLeft.a > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, 6, size.height),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [chromaticLeft.withValues(alpha: 0.22), chromaticLeft.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, 6, size.height)),
      );
    }
    if (chromaticRight.a > 0) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 6, 0, 6, size.height),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [chromaticRight.withValues(alpha: 0.18), chromaticRight.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(size.width - 6, 0, 6, size.height)),
      );
    }
    canvas.restore();
    canvas.drawRRect(rrect.deflate(0.75), strokePaint);
  }

  @override
  bool shouldRepaint(_RimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.rim != rim ||
        oldDelegate.edge != edge ||
        oldDelegate.tint != tint ||
        oldDelegate.chromaticLeft != chromaticLeft ||
        oldDelegate.chromaticRight != chromaticRight;
  }
}

/// Giant parallax set numeral + ambient status glow sitting behind the glass
/// deck (below the top bar and scrubber) so `BackdropFilter` refracts live color.
class YoursGlassBackdrop extends StatelessWidget {
  const YoursGlassBackdrop({
    super.key,
    required this.setNumber,
    required this.statusColor,
    required this.positionListenable,
    required this.positionValue,
    required this.nearestIndex,
  });

  static const transitionDuration = Duration(milliseconds: 450);
  final int setNumber;
  final Color statusColor;
  final Listenable positionListenable;
  final double Function() positionValue;
  final int nearestIndex;

  @override
  Widget build(BuildContext context) {
    final g = context.yoursGlass;
    final isDark = context.yoursPalette.brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final tier = YoursGlassTier.of(context);
    final numberAlpha = tier == YoursGlassTier.off ? g.bgNumberAlpha * 0.55 : g.bgNumberAlpha;
    final topPad = MediaQuery.paddingOf(context).top;

    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: statusColor),
          duration: disableAnimations ? Duration.zero : transitionDuration,
          curve: Curves.easeOut,
          builder: (context, animatedColor, _) {
            final color = animatedColor ?? statusColor;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: topPad + 96,
                  height: 540,
                  child: OverflowBox(
                    minWidth: 0,
                    maxWidth: 540,
                    minHeight: 0,
                    maxHeight: 540,
                    child: Container(
                      width: 540,
                      height: 540,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: isDark ? const Alignment(0.22, -0.04) : Alignment.center,
                          colors: isDark
                              ? [
                                  color.withValues(alpha: 0.56),
                                  color.withValues(alpha: 0.28),
                                  color.withValues(alpha: 0.0),
                                ]
                              : [
                                  color.withValues(alpha: 0.38),
                                  color.withValues(alpha: 0.16),
                                  color.withValues(alpha: 0.0),
                                ],
                          stops: isDark ? const [0.0, 0.52, 1.0] : const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  top: topPad + 108,
                  child: ClipRect(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: setNumber == 1 ? -4 : -26,
                          top: -4,
                          child: AnimatedBuilder(
                            animation: positionListenable,
                            builder: (context, child) {
                              final dx = (nearestIndex - positionValue()) * 70;
                              // Reuse the same large glyphs as the number slides across the deck.
                              final dpr = MediaQuery.devicePixelRatioOf(context);
                              final x = (dx * dpr).round() / dpr;
                              return Transform.translate(offset: Offset(x, 0), child: child);
                            },
                            child: RepaintBoundary(
                              child: AnimatedSwitcher(
                                duration: disableAnimations
                                    ? const Duration(milliseconds: 120)
                                    : transitionDuration,
                                switchInCurve: Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                transitionBuilder: (child, animation) {
                                  final fade = FadeTransition(opacity: animation, child: child);
                                  if (disableAnimations || tier != YoursGlassTier.full) {
                                    return fade;
                                  }
                                  return AnimatedBuilder(
                                    animation: animation,
                                    builder: (context, inner) {
                                      final sigma = (1.0 - animation.value) * 10.0;
                                      if (sigma <= 0.15) {
                                        return inner!;
                                      }
                                      return ImageFiltered(
                                        imageFilter: ui.ImageFilter.blur(
                                          sigmaX: sigma,
                                          sigmaY: sigma,
                                        ),
                                        child: inner,
                                      );
                                    },
                                    child: fade,
                                  );
                                },
                                child: Text(
                                  '$setNumber',
                                  key: ValueKey<int>(setNumber),
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    fontFamily: 'RobotoCondensed',
                                    fontSize: 480,
                                    height: 1.0,
                                    letterSpacing: setNumber >= 10 ? -24.0 : 0.0,
                                    fontVariations: const [FontVariation('wght', 800)],
                                    color: color.withValues(alpha: numberAlpha),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Tactile square +/- glass chip button for workout value steppers & rest bar.
class YoursGlassChipButton extends StatefulWidget {
  const YoursGlassChipButton({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.child,
    this.width = 46,
    this.height = 46,
    this.radius = 16,
    this.filledDark = false,
    this.showShadow = true,
  });

  final VoidCallback? onTap;
  final String semanticLabel;
  final Widget child;
  final double width;
  final double height;
  final double radius;
  final bool filledDark;
  final bool showShadow;

  @override
  State<YoursGlassChipButton> createState() => _YoursGlassChipButtonState();
}

class _YoursGlassChipButtonState extends State<YoursGlassChipButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final g = context.yoursGlass;
    final palette = context.yoursPalette;
    final activePress = _pressed && widget.onTap != null;

    Widget buttonBody = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, activePress ? 2 : 0, 0),
      width: widget.width,
      height: widget.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.filledDark ? palette.fg : g.chip,
        borderRadius: BorderRadius.circular(widget.radius),
        border: widget.filledDark ? null : Border.all(color: g.chipBorder),
        gradient: widget.filledDark
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(
                    g.chip,
                    g.rim,
                    palette.brightness == Brightness.dark ? 0.08 : 0.25,
                  )!,
                  g.chip,
                ],
              ),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: widget.filledDark ? palette.bg : palette.fg,
          fontWeight: FontWeight.w800,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: widget.filledDark ? palette.bg : palette.fg),
          child: widget.child,
        ),
      ),
    );
    if (!widget.filledDark && widget.showShadow) {
      buttonBody = CustomPaint(
        painter: YoursOuterShadowPainter(
          cache: context.findAncestorStateOfType<_WorkoutDeckLayersState>()?.cache,
          radius: widget.radius,
          color: Colors.black.withValues(alpha: activePress ? 0.08 : 0.20),
          blur: activePress ? 6 : 14,
          dy: activePress ? 2 : 8,
          spread: activePress ? -3 : -8,
          opacity: 1.0,
        ),
        child: buttonBody,
      );
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: activePress ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (_pressed != v) {
                setState(() => _pressed = v);
              }
            },
            borderRadius: BorderRadius.circular(widget.radius),
            child: buttonBody,
          ),
        ),
      ),
    );
  }
}

/// Rest countdown capsule in workout top bar when viewing another set.
class YoursGlassRestPill extends StatelessWidget {
  const YoursGlassRestPill({
    super.key,
    required this.text,
    required this.onTap,
  });

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 14,
              color: palette.accent,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'RobotoCondensed',
                fontSize: 14,
                fontVariations: const [FontVariation('wght', 800)],
                color: palette.accent,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

ui.FragmentProgram? _rimRefractionProgram;
Future<void>? _rimRefractionFuture;
final ValueNotifier<bool> yoursRimRefractionReady = ValueNotifier<bool>(false);

bool get isYoursRimRefractionReady =>
    _rimRefractionProgram != null && ui.ImageFilter.isShaderFilterSupported;

Future<void> loadYoursRimRefraction() {
  if (!ui.ImageFilter.isShaderFilterSupported) {
    return Future<void>.value();
  }
  return _rimRefractionFuture ??= () async {
    try {
      _rimRefractionProgram = await ui.FragmentProgram.fromAsset('shaders/rim_refraction.frag');
      yoursRimRefractionReady.value = _rimRefractionProgram != null;
    } on Object {
      _rimRefractionProgram = null;
      yoursRimRefractionReady.value = false;
    }
  }();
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

class YoursGlassRimStrokePainter extends CustomPainter {
  const YoursGlassRimStrokePainter({
    required this.radius,
    this.rim,
    required this.edge,
  });

  final double radius;
  final Color? rim;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    if (rim case final highlight?) {
      canvas.save();
      canvas.clipRRect(rr);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, 1),
        Paint()..color = highlight.withValues(alpha: 0.78),
      );
      canvas.restore();
    }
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
    return oldDelegate.radius != radius || oldDelegate.rim != rim || oldDelegate.edge != edge;
  }
}
