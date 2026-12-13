part of 'yours_glass_tabs.dart';

enum _LensMode { rest, moving, held }

class _LensMotion extends ChangeNotifier {
  double x = 0;
  double v = 0;
  double target = 0;
  double scale = 1;
  double glass = 0;
  _LensMode mode = _LensMode.rest;
  bool held = false;

  void snapTo(double center) {
    x = center;
    target = center;
    v = 0;
    scale = 1;
    glass = 0;
    mode = _LensMode.rest;
    held = false;
    notifyListeners();
  }

  /// Advances one frame of the spring simulation. Returns `true` while more
  /// animation frames are needed.
  bool step(
    double dt, {
    required double heldScale,
    required double movingScale,
    required bool stretchEnabled,
  }) {
    final k = held ? 900.0 : 360.0;
    final c = 2 * math.sqrt(k) * (held ? 1.0 : 0.62);
    v += (k * (target - x) - c * v) * dt;
    x += v * dt;

    final targetScale = switch (mode) {
      _LensMode.held => heldScale,
      _LensMode.moving => movingScale,
      _LensMode.rest => 1.0,
    };
    scale += (targetScale - scale) * math.min(1.0, dt * 16.0);

    if (!held && mode == _LensMode.moving && (target - x).abs() < 0.5 && v.abs() < 10.0) {
      x = target;
      v = 0;
      mode = _LensMode.rest;
    }

    final targetGlass = (mode != _LensMode.rest && stretchEnabled) ? 1.0 : 0.0;
    final glassStep = dt / 0.22;
    if ((targetGlass - glass).abs() <= glassStep) {
      glass = targetGlass;
    } else {
      glass += targetGlass > glass ? glassStep : -glassStep;
    }

    final settled = mode == _LensMode.rest && (scale - 1.0).abs() < 0.003 && glass < 0.003;
    if (settled) {
      scale = 1.0;
      glass = 0.0;
    }
    notifyListeners();
    return !settled;
  }

  double stretch({required bool enabled}) =>
      enabled ? math.min(0.24, v.abs() / 4200.0) : 0.0;

  double scaleX({required bool enabled}) => scale * (1.0 + stretch(enabled: enabled));

  double scaleY({required bool enabled}) => scale * (1.0 - stretch(enabled: enabled) * 0.55);
}

class _OutsideLensClipper extends CustomClipper<Path> {
  _OutsideLensClipper({
    required this.motion,
    required this.lensWidth,
    required this.lensHeight,
    required this.padding,
    required this.stretchEnabled,
  }) : super(reclip: motion);

  final _LensMotion motion;
  final double lensWidth;
  final double lensHeight;
  final double padding;
  final bool stretchEnabled;

  @override
  Path getClip(Size size) {
    final sx = motion.scaleX(enabled: stretchEnabled);
    final cutLeft = (motion.x - (lensWidth * sx) / 2).clamp(0.0, size.width);
    final cutRight = (motion.x + (lensWidth * sx) / 2).clamp(0.0, size.width);
    final path = Path();
    if (cutLeft > 0) {
      path.addRect(Rect.fromLTRB(0, 0, cutLeft, size.height));
    }
    if (cutRight < size.width) {
      path.addRect(Rect.fromLTRB(cutRight, 0, size.width, size.height));
    }
    return path;
  }

  @override
  bool shouldReclip(_OutsideLensClipper oldClipper) {
    return oldClipper.lensWidth != lensWidth ||
        oldClipper.lensHeight != lensHeight ||
        oldClipper.padding != padding ||
        oldClipper.stretchEnabled != stretchEnabled;
  }
}

class _GlassLensRimPainter extends CustomPainter {
  const _GlassLensRimPainter({
    required this.radius,
    required this.opacity,
    required this.rimColor,
    required this.edgeColor,
    required this.chromaticLeft,
    required this.chromaticRight,
  });

  final double radius;
  final double opacity;
  final Color rimColor;
  final Color edgeColor;
  final Color chromaticLeft;
  final Color chromaticRight;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.01 || size.isEmpty) {
      return;
    }
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);

    // Top specular rim
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1),
      Paint()..color = rimColor.withValues(alpha: rimColor.a * opacity),
    );
    // Subtle bottom shade
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.08 * opacity),
    );
    // Warm left chromatic edge
    canvas.drawRect(
      Rect.fromLTWH(0, 0, 6, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            chromaticLeft.withValues(alpha: 0.55 * opacity),
            chromaticLeft.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, 6, size.height)),
    );
    // Cool right chromatic edge
    canvas.drawRect(
      Rect.fromLTWH(size.width - 6, 0, 6, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            chromaticRight.withValues(alpha: 0.45 * opacity),
            chromaticRight.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(size.width - 6, 0, 6, size.height)),
    );
    canvas.restore();

    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = edgeColor.withValues(alpha: edgeColor.a * opacity),
    );
  }

  @override
  bool shouldRepaint(_GlassLensRimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        (oldDelegate.opacity - opacity).abs() > 0.005 ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.edgeColor != edgeColor ||
        oldDelegate.chromaticLeft != chromaticLeft ||
        oldDelegate.chromaticRight != chromaticRight;
  }
}
