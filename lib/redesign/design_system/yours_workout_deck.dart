library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:yours/redesign/design_system/yours_glass.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

const double kYoursWorkoutCardRadius = 30;

/// Single continuous position driver (0.0 .. count - 1) shared across the
/// stacked workout deck, background parallax, and top Liquid Glass scrubber.
class DeckPosition {
  DeckPosition({
    required TickerProvider vsync,
    double initial = 0,
  }) : anim = AnimationController.unbounded(vsync: vsync, value: initial);

  final AnimationController anim;
  int count = 1;
  int _moveToken = 0;

  static const spring = SpringDescription(mass: 1, stiffness: 170, damping: 24);

  double get value => anim.value;
  int get nearest => count <= 1 ? 0 : value.round().clamp(0, count - 1);
  bool get isSettled => !anim.isAnimating && (value - value.roundToDouble()).abs() < 1e-3;

  void jumpTo(double raw) {
    _moveToken++;
    anim.stop();
    final max = math.max(0, count - 1).toDouble();
    anim.value = raw.clamp(0.0, max);
  }

  /// Directly sets position during horizontal drag with 0.3x rubber-band damping
  /// beyond either end.
  void drag(double raw) {
    _moveToken++;
    anim.stop();
    final max = math.max(0, count - 1).toDouble();
    if (raw < 0) {
      anim.value = raw * 0.3;
    } else if (raw > max) {
      anim.value = max + (raw - max) * 0.3;
    } else {
      anim.value = raw;
    }
  }

  /// Animates to [index] and returns true only if the animation completed
  /// without being interrupted by another drag or settle call.
  Future<bool> settleTo(
    int index, {
    double velocity = 0,
    bool reduceMotion = false,
  }) async {
    final token = ++_moveToken;
    final target = count <= 1 ? 0.0 : index.clamp(0, count - 1).toDouble();
    if ((value - target).abs() < 1e-3 && velocity.abs() < 0.05) {
      anim.value = target;
      return true;
    }
    if (reduceMotion) {
      await anim.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    } else {
      await anim.animateWith(
        SpringSimulation(spring, value, target, velocity, snapToEnd: true),
      );
    }
    return token == _moveToken;
  }

  void dispose() {
    _moveToken++;
    anim.dispose();
  }
}

@immutable
class CardPose {
  const CardPose(
    this.transform, {
    required this.opacity,
    required this.blurSigma,
    required this.dim,
  });

  final Matrix4 transform;
  final double opacity;
  final double blurSigma;
  final double dim;
}

const _maxDepthSigma = 2.7;

CardPose poseFor(double d, Size size) {
  if (d.abs() < 0.0005) {
    return CardPose(
      Matrix4.identity(),
      opacity: 1.0,
      blurSigma: 0.0,
      dim: 0.0,
    );
  }
  const deg = math.pi / 180;
  final m = Matrix4.identity()..setEntry(3, 2, 1 / 1200);
  if (d < 0) {
    final t = -d;
    m
      ..translateByDouble(-t * size.width * 1.15, t * 28, 0, 1)
      ..rotateZ(-t * 15 * deg)
      ..rotateY(t * 24 * deg);
    return CardPose(
      m,
      opacity: t > 1.0 ? (1 - (t - 1.0) * 1.2).clamp(0.0, 1.0) : 1.0,
      blurSigma: 0,
      dim: 0,
    );
  }
  final sRaw = 1 - d * 0.06;
  final pz = 1200.0 / (1200.0 + d * 30.0);
  final s = sRaw * pz;
  final ty = (-(d * 15) - (1 - sRaw) * size.height / 2) * pz;
  m
    ..translateByDouble(0, ty, 0, 1)
    ..rotateX(d * 3 * deg)
    ..scaleByDouble(s, s, 1, 1);
  return CardPose(
    m,
    opacity: d > 2.8 ? (3.8 - d).clamp(0.0, 1.0) : 1.0,
    blurSigma: math.min(d * 0.9, _maxDepthSigma),
    dim: math.min(d * 0.14, 0.42),
  );
}

/// Applies computed [pose] transform, quantized depth blur, warm surface veil,
/// edge fade opacity, repaint boundary, and pointer gating to a deck card.
class YoursWorkoutDeckCardShell extends StatelessWidget {
  const YoursWorkoutDeckCardShell({
    super.key,
    required this.live,
    required this.pose,
    required this.interactive,
    this.backInsets,
    required this.child,
  });

  final bool live;
  final CardPose pose;
  final bool interactive;
  // Null for live content, including a sheen travelling across a rear card.
  final EdgeInsets? backInsets;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (pose.opacity <= 0.001) {
      return const SizedBox.shrink();
    }
    final tier = YoursGlassTier.of(context);
    final palette = context.yoursPalette;
    final isDark = palette.brightness == Brightness.dark;
    final hasDepthBlur = tier == YoursGlassTier.full && pose.blurSigma >= 0.35;
    final useBackSnapshot =
        hasDepthBlur &&
        !live &&
        backInsets != null &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android) &&
        !kIsWeb;
    final rawDimAlpha = isDark ? pose.dim * 0.50 : pose.dim;
    // Quantize back-card dim in lockstep with depth blur steps so dragging or
    // spring-settling the deck doesn't invalidate and re-rasterize 3x full-card
    // GPU textures on every 120Hz frame.
    final dimAlpha = useBackSnapshot ? (rawDimAlpha * 20).round() / 20 : rawDimAlpha;
    Widget inner = child;
    if (dimAlpha > 0.005) {
      inner = Stack(
        fit: StackFit.expand,
        children: [
          child,
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.bg.withValues(alpha: dimAlpha),
                borderRadius: BorderRadius.circular(kYoursWorkoutCardRadius),
              ),
            ),
          ),
        ],
      );
    }

    Widget content = useBackSnapshot ? inner : RepaintBoundary(child: inner);
    if (hasDepthBlur) {
      final qSigma = (pose.blurSigma * 4).round() / 4;
      content = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: qSigma, sigmaY: qSigma),
        child: content,
      );
      if (useBackSnapshot) {
        // A fixed margin avoids reallocating the texture as the blur changes.
        final margin = (3 * _maxDepthSigma).ceilToDouble();
        content = _CardBackSnapshot(
          key: ValueKey((context.yoursGlass, palette, MediaQuery.devicePixelRatioOf(context))),
          insets: backInsets! + EdgeInsets.all(margin),
          sigma: qSigma,
          dim: dimAlpha,
          child: content,
        );
      }
    }
    if (pose.opacity < 0.999) {
      content = Opacity(opacity: pose.opacity, child: content);
    }
    if (!interactive) {
      content = IgnorePointer(child: content);
    }
    if (!WorkoutDeckLayers.active(context)) {
      return Transform(
        alignment: Alignment.center,
        transform: pose.transform,
        child: content,
      );
    }
    // Filtering a transform rasterizes the card before applying perspective.
    // Blur the scene underneath first, outside that isolated layer.
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (live && tier != YoursGlassTier.off)
          IgnorePointer(
            child: ClipPath(
              clipper: _CardClip(pose.transform),
              child: BackdropFilter(
                filter: YoursGlassSurface.backdropFilter(tier, isDark),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        Transform(
          alignment: Alignment.center,
          transform: pose.transform,
          filterQuality: live || pose.dim == 0 ? FilterQuality.low : null,
          child: content,
        ),
      ],
    );
  }
}

// Keep the blur at the card's physical resolution. Projecting the live
// blur instead allocates differently sized intermediate textures every frame.
class _CardBackSnapshot extends StatefulWidget {
  const _CardBackSnapshot({
    super.key,
    required this.insets,
    required this.sigma,
    required this.dim,
    required this.child,
  });

  final double sigma;
  final double dim;

  final EdgeInsets insets;
  final Widget child;

  @override
  State<_CardBackSnapshot> createState() => _CardBackSnapshotState();
}

class _CardBackSnapshotState extends State<_CardBackSnapshot> {
  final _snapshot = SnapshotController(allowSnapshotting: true);

  @override
  void didUpdateWidget(_CardBackSnapshot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sigma != oldWidget.sigma ||
        widget.dim != oldWidget.dim ||
        widget.insets != oldWidget.insets) {
      _snapshot.clear();
    }
  }

  @override
  void dispose() {
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Include the shadow and blur without shifting the card in the deck.
    final padding = widget.insets;
    return LayoutBuilder(
      builder: (context, box) {
        final size = padding.inflateSize(box.biggest);
        return OverflowBox(
          alignment: Alignment(0, (padding.top - padding.bottom) / padding.vertical),
          minWidth: size.width,
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
          child: SnapshotWidget(
            controller: _snapshot,
            autoresize: true,
            child: Padding(padding: padding, child: widget.child),
          ),
        );
      },
    );
  }
}

class _CardClip extends CustomClipper<Path> {
  _CardClip(this.transform);
  final Matrix4 transform;
  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final m = Matrix4.translationValues(center.dx, center.dy, 0)
      ..multiply(transform)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(kYoursWorkoutCardRadius),
    );
    return (Path()..addRRect(card)).transform(m.storage);
  }

  @override
  bool shouldReclip(_CardClip old) => old.transform != transform;
}

const _amplitude = 4.5;
const _wavelength = 90.0;
const _period = 2.6;

class YoursWorkoutScene extends SingleChildRenderObjectWidget {
  const YoursWorkoutScene({super.key, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _WorkoutScene();
}

class _WorkoutScene extends RenderRepaintBoundary {
  Future<ui.Image> crop(Rect bounds) => (layer! as OffsetLayer).toImage(bounds);
}

class YoursRestLayers extends SingleChildRenderObjectWidget {
  const YoursRestLayers({super.key, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RestLayers();
}

class _RestLayers extends RenderRepaintBoundary {
  @override
  OffsetLayer updateCompositedLayer({required OffsetLayer? oldLayer}) => oldLayer ?? _RestLayer();

  Future<ui.Image> capture(_WorkoutScene scene, ui.ImageFilter filter, Color tint) {
    final rest = layer! as _RestLayer;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(Offset.zero & size, Paint()..color = tint);
    final picture = recorder.endRecording();
    // Build an offscreen scene with full frost and no countdown controls.
    // toImage builds the layer tree synchronously before rasterizing it.
    rest.replaceWith((filter, picture));
    try {
      return scene.crop(localToGlobal(Offset.zero, ancestor: scene) & size);
    } finally {
      rest.replaceWith(null);
      picture.dispose();
    }
  }
}

class _RestLayer extends OffsetLayer {
  (ui.ImageFilter, ui.Picture)? frost;

  void replaceWith((ui.ImageFilter, ui.Picture)? value) {
    frost = value;
    markNeedsAddToScene();
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (frost != null) {
      final (filter, picture) = frost!;
      builder.pushBackdropFilter(filter);
      builder.addPicture(offset, picture);
      builder.pop();
    } else {
      super.addToScene(builder);
    }
  }
}

class YoursWorkoutRestFrostOverlay extends StatefulWidget {
  const YoursWorkoutRestFrostOverlay({
    super.key,
    required this.active,
    required this.isFront,
    required this.remainingFraction,
    this.durationSeconds = 0,
    this.opacity = 1.0,
    this.clockTick,
  });

  final bool active;
  final bool isFront;
  final double Function() remainingFraction;
  final int durationSeconds;
  final double opacity;
  final Listenable? clockTick;

  @override
  State<YoursWorkoutRestFrostOverlay> createState() => _YoursWorkoutRestFrostOverlayState();
}

class _YoursWorkoutRestFrostOverlayState extends State<YoursWorkoutRestFrostOverlay>
    with TickerProviderStateMixin {
  UiKitView? _wave;
  bool _ready = false;
  bool _touching = false;
  Object? _captureKey;
  late final Ticker _waveTicker;
  late final AnimationController _drainOutCtrl;
  final ValueNotifier<int> _repaintTick = ValueNotifier<int>(0);
  final _elapsed = Stopwatch()..start();
  double get _phase => (_elapsed.elapsedMicroseconds / 1e6 / _period) % 1;
  double _drainStartLevel = 0;
  bool _exiting = false;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _waveTicker = createTicker((_) => _repaintTick.value++);
    _drainOutCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 550),
        )..addListener(() {
          _repaintTick.value++;
          if (_drainOutCtrl.isCompleted && _exiting && mounted) {
            setState(() => _exiting = false);
            _waveTicker.stop();
          }
        });
    widget.clockTick?.addListener(_onClockTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(YoursWorkoutRestFrostOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clockTick != widget.clockTick) {
      oldWidget.clockTick?.removeListener(_onClockTick);
      widget.clockTick?.addListener(_onClockTick);
    }
    if (widget.active && !oldWidget.active) {
      _exiting = false;
      _drainOutCtrl.stop();
    } else if (!widget.active && oldWidget.active) {
      _drainStartLevel = widget.remainingFraction().clamp(0.0, 1.0);
      if (_drainStartLevel <= 0.02 || _disableAnimations) {
        _exiting = false;
      } else {
        _exiting = true;
        _drainOutCtrl.forward(from: 0);
      }
    }
  }

  void _onClockTick() {
    if (_disableAnimations && (widget.active || _exiting)) {
      _repaintTick.value++;
    }
  }

  // Keep rendering live while the deck, tint or inputs are changing.
  // Once settled, hand only the frosted card to Core Animation.
  Future<void> _capture(Object key) async {
    await Future<void>.delayed(YoursGlassBackdrop.transitionDuration);
    if (!mounted || _captureKey != key) {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _captureKey != key) {
      return;
    }
    final scene = context.findAncestorRenderObjectOfType<_WorkoutScene>()!;
    final rest = context.findAncestorRenderObjectOfType<_RestLayers>()!;
    final size = rest.size;
    final image = await rest.capture(scene, _filter(context, 1), context.yoursGlass.frost);
    final ByteData? rawBytes;
    try {
      rawBytes = await image.toByteData();
    } finally {
      image.dispose();
    }
    final bytes = rawBytes;
    if (!mounted || _captureKey != key || bytes == null) {
      return;
    }
    final duration = widget.durationSeconds.toDouble();
    setState(() {
      _wave = UiKitView(
        viewType: 'yours/workout-animation',
        creationParamsCodec: const StandardMessageCodec(),
        creationParams: {
          'pixels': bytes.buffer.asUint8List(),
          'w': size.width,
          'h': size.height,
          'period': _period,
          'length': _wavelength,
          'amplitude': _amplitude,
          'phase': _phase,
          'duration': duration,
          'end':
              DateTime.now().millisecondsSinceEpoch / 1000 + widget.remainingFraction() * duration,
        },
        onPlatformViewCreated: (_) {
          if (mounted && _captureKey == key) {
            setState(() => _ready = true);
          }
        },
      );
    });
  }

  void _endTouch(PointerEvent event) {
    if (mounted) {
      setState(() => _touching = false);
    }
  }

  @override
  void dispose() {
    widget.clockTick?.removeListener(_onClockTick);
    _captureKey = null;
    _wave = null;
    _waveTicker.dispose();
    _drainOutCtrl.dispose();
    _repaintTick.dispose();
    super.dispose();
  }

  ui.ImageFilter _filter(BuildContext context, double alpha) {
    final isDark = context.yoursPalette.brightness == Brightness.dark;
    return yoursBackdropGlassFilter(
      sigma: (YoursGlassTier.of(context) == YoursGlassTier.full ? 9.0 : 5.0) * alpha,
      saturation: 1.0 + (isDark ? 0.35 : 0.2) * alpha,
    );
  }

  double _currentLevel() {
    if (widget.active) {
      return widget.remainingFraction().clamp(0.0, 1.0);
    }
    if (_exiting) {
      final t = const Cubic(0.5, 0, 0.2, 1).transform(_drainOutCtrl.value);
      return (_drainStartLevel * (1.0 - t)).clamp(0.0, 1.0);
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final alpha = widget.opacity.clamp(0.0, 1.0);
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    final tier = YoursGlassTier.of(context);
    final palette = context.yoursPalette;
    final g = context.yoursGlass;
    final native =
        tickerEnabled &&
        widget.active &&
        widget.durationSeconds > 0 &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        !_disableAnimations &&
        !_touching &&
        tier != YoursGlassTier.off &&
        MediaQuery.viewInsetsOf(context).bottom == 0 &&
        ModalRoute.isCurrentOf(context) == true;
    final key = native
        ? (
            MediaQuery.sizeOf(context),
            MediaQuery.devicePixelRatioOf(context),
            palette,
            g,
            Localizations.localeOf(context),
            widget.durationSeconds,
          )
        : null;
    if (_captureKey != key) {
      _captureKey = key;
      _wave = null;
      _ready = false;
      if (key != null) {
        unawaited(_capture(key));
      }
    }
    final animate =
        tickerEnabled &&
        (widget.active || _exiting) &&
        !_disableAnimations &&
        !_ready &&
        alpha > 0.01;
    if (animate && !_waveTicker.isActive) {
      _waveTicker.start();
    } else if (!animate && _waveTicker.isActive) {
      _waveTicker.stop();
    }
    if ((!widget.active && !_exiting) || alpha <= 0.01) {
      return const SizedBox.shrink();
    }
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final useBlur = widget.isFront && tier != YoursGlassTier.off;
    final baseColor = useBlur ? g.frost : g.frostSolid;

    Widget frost = ColoredBox(
      color: baseColor.withValues(alpha: baseColor.a * alpha),
      child: const SizedBox.expand(),
    );
    if (useBlur) {
      frost = BackdropFilter(filter: _filter(context, alpha), child: frost);
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => setState(() => _touching = true),
      onPointerUp: _endTouch,
      onPointerCancel: _endTouch,
      child: IgnorePointer(
        // YoursGlassSurface already clips the entire card to its corners.
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!_ready)
              ClipPath(
                clipper: _WaveFrostClipper(
                  level: _currentLevel,
                  phase: () => _phase,
                  flat: disableAnimations,
                  repaint: _repaintTick,
                ),
                child: frost,
              ),
            if (_wave != null) KeyedSubtree(key: const ValueKey('wave'), child: _wave!),
          ],
        ),
      ),
    );
  }
}

class _WaveFrostClipper extends CustomClipper<Path> {
  _WaveFrostClipper({
    required this.level,
    required this.phase,
    required this.flat,
    required Listenable repaint,
  }) : super(reclip: repaint);

  final double Function() level;
  final double Function() phase;
  final bool flat;

  @override
  Path getClip(Size s) {
    final lvl = level().clamp(0.0, 1.0);
    if (lvl <= 0.001) {
      return Path();
    }
    if (lvl >= 0.999) {
      return Path()..addRect(Offset.zero & s);
    }
    final top = s.height * (1.0 - lvl) - 2 * _amplitude;
    if (flat) {
      return Path()..addRect(Rect.fromLTWH(0, top, s.width, s.height - top));
    }
    const amp = _amplitude;
    const wave = _wavelength;
    final p = phase();
    final path = Path()
      ..moveTo(0, s.height)
      ..lineTo(0, top);
    for (double x = 0; x < s.width; x += 3) {
      final y = top + amp * math.sin((x / wave + p) * 2 * math.pi);
      path.lineTo(x, y);
    }
    final endY = top + amp * math.sin((s.width / wave + p) * 2 * math.pi);
    path
      ..lineTo(s.width, endY)
      ..lineTo(s.width, s.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_WaveFrostClipper oldClipper) => oldClipper.flat != flat;
}

/// Floating frosted glass bar inside the resting set card with countdown,
/// -15 / +15 adjusters, and high-contrast skip button.
class YoursWorkoutRestControlBar extends StatelessWidget {
  const YoursWorkoutRestControlBar({
    super.key,
    required this.isFront,
    required this.clockTick,
    required this.countdownText,
    required this.skipLabel,
    required this.minusLabel,
    required this.plusLabel,
    required this.onAdjust,
    required this.onSkip,
    this.opacity = 1.0,
  });

  final bool isFront;
  final Listenable clockTick;
  final String Function() countdownText;
  final String skipLabel;
  final String minusLabel;
  final String plusLabel;
  final ValueChanged<int> onAdjust;
  final VoidCallback onSkip;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final alpha = opacity.clamp(0.0, 1.0);
    if (alpha <= 0.01) {
      return const SizedBox.shrink();
    }
    final palette = context.yoursPalette;
    final isFullOpacity = alpha >= 0.999;
    final bar = YoursGlassSurface(
      radius: 22,
      useCapFill: true,
      live: isFront && isFullOpacity,
      showShadow: isFront && isFullOpacity,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
        child: Row(
          children: [
            Expanded(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: clockTick,
                  builder: (context, _) {
                    return Text(
                      countdownText(),
                      textScaler: TextScaler.noScaling,
                      style: context.yoursTextStyles.timerNumber.copyWith(
                        color: palette.fg,
                        fontSize: 34,
                        height: 1.05,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 6),
            YoursGlassChipButton(
              key: const ValueKey('gym-rest-minus-15'),
              width: 44,
              height: 38,
              radius: 13,
              showShadow: false,
              semanticLabel: minusLabel,
              onTap: () => onAdjust(-15),
              child: Text(
                '−15',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'RobotoCondensed',
                  fontSize: 13,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: palette.fg,
                ),
              ),
            ),
            const SizedBox(width: 6),
            YoursGlassChipButton(
              key: const ValueKey('gym-rest-plus-15'),
              width: 44,
              height: 38,
              radius: 13,
              showShadow: false,
              semanticLabel: plusLabel,
              onTap: () => onAdjust(15),
              child: Text(
                '+15',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'RobotoCondensed',
                  fontSize: 13,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: palette.fg,
                ),
              ),
            ),
            const SizedBox(width: 6),
            YoursGlassChipButton(
              key: const ValueKey('gym-rest-skip'),
              width: 54,
              height: 38,
              radius: 13,
              filledDark: true,
              semanticLabel: skipLabel,
              onTap: onSkip,
              child: Text(
                skipLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: palette.bg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Opacity(opacity: alpha, child: bar);
  }
}

/// Diagonal specular light sweep played once when rest finishes.
class YoursWorkoutSheenOverlay extends StatefulWidget {
  const YoursWorkoutSheenOverlay({
    super.key,
    required this.triggerId,
    required this.radius,
    this.duration = const Duration(milliseconds: 1000),
  });

  final int triggerId;
  final double radius;
  final Duration duration;

  @override
  State<YoursWorkoutSheenOverlay> createState() => _YoursWorkoutSheenOverlayState();
}

class _YoursWorkoutSheenOverlayState extends State<YoursWorkoutSheenOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _lastPlayedTriggerId = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    if (widget.triggerId > _lastPlayedTriggerId) {
      _lastPlayedTriggerId = widget.triggerId;
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(YoursWorkoutSheenOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerId > _lastPlayedTriggerId) {
      _lastPlayedTriggerId = widget.triggerId;
      _play();
    }
  }

  void _play() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isAnimating) {
            return const SizedBox.shrink();
          }
          return RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: CustomPaint(
                painter: _SheenPainter(progress: Curves.easeOut.transform(_controller.value)),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SheenPainter extends CustomPainter {
  _SheenPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final sweepX = ui.lerpDouble(-size.width * 0.70, size.width * 1.30, progress)!;
    final bandWidth = size.width * 0.45;
    canvas.save();
    canvas.translate(sweepX + bandWidth * 0.5, size.height * 0.5);
    canvas.skew(-0.3249, 0);
    final rect = Rect.fromLTWH(
      -bandWidth * 0.5,
      -size.height * 0.60,
      bandWidth,
      size.height * 1.20,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.65),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SheenPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Interactive numeric stepper + direct keyboard-editable number field styled
/// identically to its read-only card snapshot counterpart so deck settling never
/// visually jumps.
class YoursWorkoutStepperField extends StatelessWidget {
  const YoursWorkoutStepperField({
    super.key,
    required this.label,
    required this.unit,
    required this.editable,
    required this.readOnlyText,
    required this.step,
    required this.decimal,
    this.controller,
    this.fieldKey,
    this.minusKey,
    this.plusKey,
    this.onChanged,
  });

  final String label;
  final String unit;
  final bool editable;
  final String readOnlyText;
  final double step;
  final bool decimal;
  final TextEditingController? controller;
  final Key? fieldKey;
  final Key? minusKey;
  final Key? plusKey;
  final VoidCallback? onChanged;

  void _stepBy(double delta) {
    final ctrl = controller;
    if (!editable || ctrl == null) {
      return;
    }
    final current = double.tryParse(ctrl.text.trim()) ?? 0;
    final next = math.max(0.0, ((current + delta) * 10).roundToDouble() / 10);
    ctrl.text = decimal
        ? next.toStringAsFixed(next.truncateToDouble() == next ? 0 : 1)
        : next.round().toString();
    ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final numStyle = context.yoursTextStyles.workoutNumber.copyWith(
      fontSize: 40,
      height: 1.0,
      color: palette.fg,
    );
    final displayText = editable ? (controller?.text ?? readOnlyText) : readOnlyText;

    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: palette.muted,
            ),
          ),
        ),
        const SizedBox(width: 10),
        YoursGlassChipButton(
          key: minusKey,
          width: 46,
          height: 46,
          radius: 16,
          semanticLabel: '$label −',
          onTap: editable ? () => _stepBy(-step) : null,
          child: const Text('−', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 84,
          height: 46,
          child: Center(
            child: editable && controller != null
                ? TextField(
                    key: fieldKey,
                    controller: controller,
                    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(decimal ? r'[0-9.]' : r'[0-9]'),
                      ),
                    ],
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (_) => onChanged?.call(),
                    cursorColor: palette.accent,
                    style: numStyle,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: '—',
                      hintStyle: numStyle.copyWith(color: palette.subtle),
                    ),
                  )
                : Text(
                    displayText.isEmpty ? '—' : displayText,
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: displayText.isEmpty
                        ? numStyle.copyWith(color: palette.subtle)
                        : numStyle,
                  ),
          ),
        ),
        const SizedBox(width: 8),
        YoursGlassChipButton(
          key: plusKey,
          width: 46,
          height: 46,
          radius: 16,
          semanticLabel: '$label +',
          onTap: editable ? () => _stepBy(step) : null,
          child: const Text('+', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 26,
          child: Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact clickable note preview strip inside the glass workout card.
class YoursWorkoutNoteStrip extends StatelessWidget {
  const YoursWorkoutNoteStrip({
    super.key,
    required this.noteText,
    required this.emptyLabel,
    this.onTap,
  });

  final String noteText;
  final String emptyLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final g = context.yoursGlass;
    final hasNote = noteText.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: g.chip.withValues(alpha: g.chip.a * (hasNote ? 1.0 : 0.65)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: g.edge),
          ),
          child: Row(
            children: [
              Icon(
                hasNote ? Icons.sticky_note_2_outlined : Icons.edit_note_rounded,
                size: 15,
                color: hasNote ? palette.accent : palette.muted,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  hasNote ? noteText.trim() : emptyLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: hasNote ? FontWeight.w600 : FontWeight.w500,
                    color: hasNote ? palette.fg : palette.muted,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 16, color: palette.subtle),
            ],
          ),
        ),
      ),
    );
  }
}

enum YoursWorkoutPrimaryButtonTone { accent, edit }

/// Bottom tactile primary action button with rest-ready glow pulse.
class YoursWorkoutPrimaryButton extends StatefulWidget {
  const YoursWorkoutPrimaryButton({
    super.key,
    required this.label,
    required this.tone,
    required this.enabled,
    required this.pulseTriggerId,
    required this.onPressed,
  });

  final String label;
  final YoursWorkoutPrimaryButtonTone tone;
  final bool enabled;
  final int pulseTriggerId;
  final VoidCallback? onPressed;

  @override
  State<YoursWorkoutPrimaryButton> createState() => _YoursWorkoutPrimaryButtonState();
}

class _YoursWorkoutPrimaryButtonState extends State<YoursWorkoutPrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  int _pulsesLeft = 0;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1000),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _pulsesLeft -= 1;
            if (_pulsesLeft > 0 && mounted) {
              _pulseCtrl.forward(from: 0);
            }
          }
        });
  }

  @override
  void didUpdateWidget(YoursWorkoutPrimaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!disableAnimations && widget.pulseTriggerId > oldWidget.pulseTriggerId) {
      _pulsesLeft = 3;
      _pulseCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final Color bg;
    final Color fg;
    final Color lip;
    final Border? border;
    switch (widget.tone) {
      case YoursWorkoutPrimaryButtonTone.accent:
        bg = palette.accent;
        fg = Colors.white;
        lip = palette.accentPressed;
        border = null;
      case YoursWorkoutPrimaryButtonTone.edit:
        bg = palette.surface;
        fg = palette.fg;
        lip = palette.border;
        border = Border.all(color: palette.border);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.enabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, child) {
          final pulseT = _pulseCtrl.isAnimating ? Curves.easeOut.transform(_pulseCtrl.value) : 0.0;
          final ringSpread = _pulseCtrl.isAnimating ? 18.0 * pulseT : 0.0;
          final ringAlpha = _pulseCtrl.isAnimating ? (1.0 - pulseT) * 0.55 : 0.0;

          return Transform.translate(
            offset: Offset(0, _pressed && widget.enabled ? 2 : -2),
            child: Opacity(
              opacity: widget.enabled ? 1 : 0.65,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(18),
                  border: border,
                  boxShadow: [
                    BoxShadow(
                      color: lip,
                      offset: Offset(0, _pressed && widget.enabled ? 1 : 5),
                      blurRadius: 0,
                    ),
                    if (_pulseCtrl.isAnimating)
                      BoxShadow(
                        color: palette.accent.withValues(alpha: ringAlpha),
                        blurRadius: 0,
                        spreadRadius: ringSpread,
                      ),
                  ],
                ),
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: fg,
                        height: 1.15,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
