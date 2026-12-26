part of 'yours_workout_share_poster_page.dart';

class _PosterWeatherScope extends InheritedWidget {
  const _PosterWeatherScope({
    required this.controller,
    required this.resources,
    required this.exportPixelRatio,
    required super.child,
  });

  final PosterWeatherController? controller;
  final WeatherRenderResources? resources;
  final double exportPixelRatio;

  static _PosterWeatherScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_PosterWeatherScope>();
  }

  @override
  bool updateShouldNotify(_PosterWeatherScope oldWidget) {
    return oldWidget.controller != controller ||
        oldWidget.resources != resources ||
        (oldWidget.exportPixelRatio - exportPixelRatio).abs() > 0.05;
  }
}

WeatherLedge? _computePosterWeatherLedge(
  PosterLayout? layout,
  YoursWorkoutShareData data,
) {
  if (layout == null || layout.isCardEmpty(data)) {
    return null;
  }
  final size = layout.cardSize;
  if (size.width < 40 || size.height < 30) {
    return null;
  }
  final topLeft = layout.resolvedTopLeft(size);
  return WeatherLedge(
    id: 'card',
    left: topLeft.dx,
    right: topLeft.dx + size.width,
    top: topLeft.dy,
    radius: math.min(kPosterRadius, size.height / 2),
  );
}

PosterWeatherController? _initPosterWeather({
  required TickerProvider vsync,
  required YoursWorkoutShareData data,
  required PosterLayout? layout,
}) {
  final mood = data.mood;
  if (mood == null) {
    return null;
  }
  return PosterWeatherController(
    vsync: vsync,
    mood: mood,
    date: data.date,
    posterSize: const Size(kPosterWidth, kPosterHeight),
    ledgeBuilder: () => _computePosterWeatherLedge(layout, data),
    layoutRevision: layout?.revision,
  );
}

class SharePosterTransitionScope extends InheritedWidget {
  const SharePosterTransitionScope({
    super.key,
    required this.animation,
    required this.fromRect,
    required super.child,
  });

  final Animation<double> animation;
  final Rect? fromRect;

  static SharePosterTransitionScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SharePosterTransitionScope>();
  }

  @override
  bool updateShouldNotify(SharePosterTransitionScope oldWidget) {
    return oldWidget.animation != animation || oldWidget.fromRect != fromRect;
  }
}

/// Full-screen route that expands the share poster stack from [fromRect].
class SharePosterRoute extends PageRoute<void> {
  SharePosterRoute({
    required this.builder,
    this.fromRect,
    this.reduceMotion = false,
  });

  final WidgetBuilder builder;
  final Rect? fromRect;
  final bool reduceMotion;

  // Once the backdrop covers the screen, skip painting the previous page
  // while the deck is still expanding. The reverse animation reveals it again.
  static const backdropEnd = 0.43;

  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    if (fromRect == null || reduceMotion) {
      return null;
    }
    return (context, animation, secondary, allowSnapshotting, child) =>
        Opacity(opacity: secondary.value >= backdropEnd ? 0 : 1, child: child);
  }

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration =>
      reduceMotion ? const Duration(milliseconds: 200) : const Duration(milliseconds: 560);

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? const Duration(milliseconds: 200) : const Duration(milliseconds: 360);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return SharePosterTransitionScope(
      animation: animation,
      fromRect: fromRect,
      child: builder(context),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

Future<void> openWorkoutSharePoster({
  required BuildContext context,
  required LocalTrainingRepository repository,
  required DateTime date,
  LocalTrainingDailyRecord? record,
  Future<List<LocalWorkoutSessionEditModel>>? sessionsFuture,
  Rect? fromRect,
}) async {
  final dayKey = DateTime(date.year, date.month, date.day);
  final dailyRecord = record ?? await repository.getDailyRecord(dayKey);
  if (!context.mounted || dailyRecord == null) {
    return;
  }
  final sessions = await (sessionsFuture ?? repository.getWorkoutSessionsForDate(dayKey));
  if (!context.mounted) {
    return;
  }
  final data = YoursWorkoutShareData.fromRecord(
    record: dailyRecord,
    sessions: sessions,
    fallbackName: context.l10n.homeDefaultRecordName,
  );
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  await Navigator.of(context).push<void>(
    SharePosterRoute(
      fromRect: fromRect,
      reduceMotion: reduceMotion,
      builder: (_) => YoursWorkoutSharePosterPage(
        data: data,
        fromRect: fromRect,
      ),
    ),
  );
}

Future<Uint8List> _defaultExportPosterBytes(
  GlobalKey posterKey,
  BuildContext context,
) async {
  final boundary = posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  final renderFailed = context.l10n.sharePosterRenderFailed;
  if (boundary == null || boundary.size.isEmpty) {
    throw StateError(renderFailed);
  }
  final image =
      await boundary.toImage(pixelRatio: kPosterExportWidth / boundary.size.width);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError(renderFailed);
    }
    return byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
  } finally {
    image.dispose();
  }
}
