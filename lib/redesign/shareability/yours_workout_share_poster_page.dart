import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:yours/l10n/app_localizations.dart';
import 'package:yours/redesign/data/harmony_sqlite.dart' show isHarmonyOS;
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/shareability/yours_share_models.dart';
import 'package:yours/redesign/shareability/yours_share_platform.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

part 'yours_workout_share_poster_backdrop.dart';
part 'yours_workout_share_poster_card.dart';
part 'yours_workout_share_poster_card_elements.dart';
part 'yours_workout_share_poster_controls.dart';
part 'yours_workout_share_poster_fly.dart';
part 'yours_workout_share_poster_route.dart';
part 'yours_workout_share_poster_stack.dart';
part 'yours_workout_share_poster_temp_files.dart';
part 'yours_workout_share_poster_tray.dart';
part 'yours_workout_share_poster_view.dart';

class YoursWorkoutSharePosterPage extends StatefulWidget {
  const YoursWorkoutSharePosterPage({
    super.key,
    required this.data,
    this.platform,
    this.exportPosterBytes,
    this.fromRect,
  });

  final YoursWorkoutShareData data;
  final YoursSharePlatform? platform;
  final Future<Uint8List> Function(GlobalKey posterKey, BuildContext context)?
      exportPosterBytes;
  final Rect? fromRect;

  @override
  State<YoursWorkoutSharePosterPage> createState() =>
      _YoursWorkoutSharePosterPageState();
}

class _YoursWorkoutSharePosterPageState extends State<YoursWorkoutSharePosterPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final YoursSharePlatform _platform;
  late final List<PosterKind> _kinds;
  late int _frontIndex;
  late final Map<PosterKind, PosterLayout> _layouts;
  late final Map<PosterKind, GlobalKey> _exportKeys;
  late final Map<PosterKind, Map<PosterElement, GlobalKey>> _elementKeys;
  late final Map<PosterKind, Map<PosterElement, GlobalKey>> _chipKeys;
  final Map<PosterKind, PosterElement?> _recentlyRestored = {};
  late final Map<PosterKind, int> _glintTokens;

  final GlobalKey _stackAreaKey = GlobalKey();
  final _cardShadow = useYoursGlassRasterCache ? YoursGlassCache() : null;
  final _brandShadow = useYoursGlassRasterCache ? YoursGlassCache() : null;
  PosterWeatherController? _posterWeather;
  WeatherRenderResources? _posterWeatherResources;

  String? _photoPath;
  final Set<ImageProvider<Object>> _photoProviders = <ImageProvider<Object>>{};
  bool _isZoomed = false;
  bool _saving = false;
  bool _savedDone = false;
  int _savePulseToken = 0;
  PosterElement? _pendingFlyElement;
  PosterElement? _justLandedElement;
  Timer? _doneTimer;
  Timer? _restoreClearTimer;
  OverlayEntry? _flyOverlay;
  late final AnimationController _flyCtrl;

  PosterKind get _frontKind => _kinds[_frontIndex];

  @override
  void initState() {
    super.initState();
    _platform = widget.platform ?? YoursSharePlatform();
    _kinds = widget.data.posterKinds;
    _frontIndex = widget.data.initialFrontIndex.clamp(0, _kinds.length - 1);
    _layouts = {for (final k in _kinds) k: PosterLayout()};
    _exportKeys = {for (final k in _kinds) k: GlobalKey()};
    _elementKeys = {
      for (final k in _kinds) k: {for (final e in PosterElement.values) e: GlobalKey()},
    };
    _chipKeys = {
      for (final k in _kinds) k: {for (final e in PosterElement.values) e: GlobalKey()},
    };
    _flyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    );
    _glintTokens = {for (final k in _kinds) k: 0};
    _posterWeather = _initPosterWeather(
      vsync: this,
      data: widget.data,
      layout: _layouts[PosterKind.mood],
    );
    if (_posterWeather != null) {
      _posterWeatherResources = WeatherRenderResources();
      WidgetsBinding.instance.addObserver(this);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        _syncPosterWeatherEnv();
        _posterWeather?.prewarmIfNeeded();
      });
    }
    loadYoursRimRefraction().then((_) {
      if (mounted) {
        setState(() {});
      }
    });
    sweepOrphanedPosterTempPhotos();
  }

  void _setFrontIndex(int next) {
    setState(() => _frontIndex = next);
    _syncPosterWeatherEnv();
  }

  void _setZoomed(bool next) {
    setState(() => _isZoomed = next);
    _syncPosterWeatherEnv();
  }

  void _syncPosterWeatherEnv({bool? appResumed}) {
    final weather = _posterWeather;
    if (weather == null || !mounted) {
      return;
    }
    final moodIdx = _kinds.indexOf(PosterKind.mood);
    final visible = moodIdx >= 0 && moodIdx == _frontIndex;
    weather.syncEnvironment(
      visible: visible,
      appResumed: appResumed,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
      tier: YoursGlassTier.of(context),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPosterWeatherEnv();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncPosterWeatherEnv(appResumed: state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    if (_posterWeather != null) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _cardShadow?.clear();
    _brandShadow?.clear();
    _releasePhotoResources(_photoPath);
    _posterWeather?.dispose();
    _posterWeatherResources?.dispose();
    _doneTimer?.cancel();
    _restoreClearTimer?.cancel();
    _dismissFlyOverlay();
    _flyCtrl.dispose();
    for (final layout in _layouts.values) {
      layout.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final path = await _platform.pickPosterBackground();
      if (!mounted || path == null || path.trim().isEmpty) {
        return;
      }
      final trimmed = path.trim();
      _replacePhotoTempFile(trimmed);
      final photoIdx = _kinds.indexOf(PosterKind.photo);
      setState(() {
        _photoPath = trimmed;
        if (photoIdx >= 0) {
          _frontIndex = photoIdx;
        }
      });
      _syncPosterWeatherEnv();
    } on PlatformException catch (error) {
      if (!mounted) {
        return;
      }
      _showError(context.l10n.sharePosterPhotoFailed(error.message ?? error.code));
    }
  }

  Future<void> _savePoster() async {
    final saveDisabled = _frontKind == PosterKind.photo &&
        (_photoPath == null || _photoPath!.trim().isEmpty);
    if (_saving || _savedDone || saveDisabled) {
      return;
    }
    final renderFailed = context.l10n.sharePosterRenderFailed;
    setState(() {
      _saving = true;
      _savePulseToken++;
      _glintTokens[_frontKind] = (_glintTokens[_frontKind] ?? 0) + 1;
    });
    _posterWeather?.pauseForExport();
    try {
      final exporter = widget.exportPosterBytes ?? _defaultExportPosterBytes;
      final bytes = await exporter(_exportKeys[_frontKind]!, context);
      if (bytes.isEmpty) {
        throw StateError(renderFailed);
      }
      await _platform.savePosterToPhotos(bytes);
      if (!mounted) {
        return;
      }
      HapticFeedback.lightImpact();
      setState(() {
        _saving = false;
        _savedDone = true;
      });
      _doneTimer?.cancel();
      _doneTimer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) {
          setState(() => _savedDone = false);
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      _showError(context.l10n.sharePosterSaveFailed('$error'));
    } finally {
      _posterWeather?.resumeAfterExport();
    }
  }

  void _removeElement(PosterKind kind, PosterElement element) {
    if (kind != _frontKind) {
      return;
    }
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final dropOnly = disableAnimations || element == PosterElement.brand;
    final sourceRect = dropOnly ? null : _globalRectOf(_elementKeys[kind]?[element]);
    setState(() {
      _pendingFlyElement = sourceRect == null ? null : element;
      _justLandedElement = sourceRect == null ? element : null;
      _layouts[kind]!.hide(element);
    });
    if (sourceRect == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final targetRect = _globalRectOf(_chipKeys[kind]?[element]);
      final overlay = Overlay.maybeOf(context);
      if (targetRect == null || overlay == null) {
        setState(() {
          _pendingFlyElement = null;
          _justLandedElement = element;
        });
        return;
      }
      _dismissFlyOverlay();
      final entry = _buildFlyOverlayEntry(
        controller: _flyCtrl,
        label: _elementLabel(context.l10n, element),
        textColor: context.yoursPalette.fg,
        sourceRect: sourceRect,
        targetRect: targetRect,
      );
      _flyOverlay = entry;
      overlay.insert(entry);
      _flyCtrl.forward(from: 0).whenCompleteOrCancel(() {
        if (_flyOverlay != entry) {
          return;
        }
        _flyOverlay = null;
        entry.remove();
        if (mounted) {
          setState(() {
            _pendingFlyElement = null;
            _justLandedElement = element;
          });
        }
      });
    });
  }

  void _restoreElement(PosterElement element) {
    final kind = _frontKind;
    _layouts[kind]!.restore(element);
    setState(() {
      _recentlyRestored[kind] = element;
      if (_justLandedElement == element) {
        _justLandedElement = null;
      }
    });
    _restoreClearTimer?.cancel();
    _restoreClearTimer = Timer(const Duration(milliseconds: 420), () {
      if (mounted) {
        setState(() => _recentlyRestored[kind] = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final exportPixelRatio =
        math.max(MediaQuery.devicePixelRatioOf(context), kPosterExportWidth / kPosterWidth);
    _cardShadow?.scale = exportPixelRatio;
    _brandShadow?.scale = exportPixelRatio;
    final scope = SharePosterTransitionScope.maybeOf(context);
    final routeAnim = scope?.animation ?? const AlwaysStoppedAnimation<double>(1);
    final fromRect = scope?.fromRect ?? widget.fromRect;
    final saveDisabled = _frontKind == PosterKind.photo &&
        (_photoPath == null || _photoPath!.trim().isEmpty);

    return _PosterWeatherScope(
      controller: _posterWeather,
      resources: _posterWeatherResources,
      exportPixelRatio: exportPixelRatio,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _handleClose,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _cycleFront(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _cycleFront(1),
        },
        child: Focus(
          autofocus: true,
          child: PopScope(
            canPop: !_isZoomed,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && _isZoomed) {
                _setZoomed(false);
              }
            },
            child: _PosterPageBody(
              routeAnim: routeAnim,
              fromRect: fromRect,
              disableAnimations: disableAnimations,
              isZoomed: _isZoomed,
              saveDisabled: saveDisabled,
              saving: _saving,
              savedDone: _savedDone,
              stackAreaKey: _stackAreaKey,
              data: widget.data,
              kinds: _kinds,
              frontIndex: _frontIndex,
              layouts: _layouts,
              exportKeys: _exportKeys,
              elementKeys: _elementKeys,
              chipKeys: _chipKeys,
              recentlyRestored: _recentlyRestored,
              photoPath: _photoPath,
              glintTokens: _glintTokens,
              savePulseToken: _savePulseToken,
              pendingFlyElement: _pendingFlyElement,
              justLandedElement: _justLandedElement,
              onClose: _handleClose,
              onSave: _savePoster,
              onFrontIndexChanged: _setFrontIndex,
              onRemoveElement: _removeElement,
              onRestoreElement: _restoreElement,
              onPickPhoto: _pickPhoto,
              onToggleZoom: () => _setZoomed(!_isZoomed),
            ),
          ),
        ),
      ),
    );
  }
}
