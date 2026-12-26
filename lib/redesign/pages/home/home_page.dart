/// Home page — local-first dashboard with glass day card, parallax backdrop,
/// and swipeable monthly calendar.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/custom_exercise_models.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/redesign_data_refresh.dart';
import 'package:yours/redesign/data/workout_mood.dart';
import 'package:yours/redesign/data/yours_exception.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/built_in_exercise_localizations.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/localization/localized_error.dart';
import 'package:yours/redesign/pages/plan/exercise_picker_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_session_controller.dart';
import 'package:yours/redesign/shareability/yours_workout_share_poster_page.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

part 'home_page/workout_record_detail_page.dart';
part 'home_page/workout_record_sections.dart';
part 'home_page/workout_record_drafts.dart';
part 'home_page/workout_record_editors.dart';
part 'home_page/workout_record_log_edit_card.dart';
part 'home_page/workout_record_empty_session_editor.dart';
part 'home_page/workout_record_editable_session_draft.dart';
part 'home_page/workout_record_split_duration_fields.dart';
part 'home_page/home_config_sheet.dart';

// ─── HomePage ─────────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.repository});

  final LocalTrainingRepository? repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

const String _homeCalendarPrefKey = 'home.widgets.calendar';

class _HomePageState extends State<HomePage> {
  final GlobalKey _dayCardKey = GlobalKey();
  final GlobalKey _calendarCardKey = GlobalKey();
  late final LocalTrainingRepository _repository;
  final ScrollController _scrollController = ScrollController();
  final Map<DateTime, Map<DateTime, LocalTrainingDailyRecord>> _months = {};
  final Set<DateTime> _loadingMonths = {};

  late DateTime _today;
  late DateTime _selectedDate;
  late DateTime _visibleMonth;
  bool _showCalendar = true;
  bool _prefsLoaded = false;
  bool _seeded = false;
  bool _tickerEnabled = true;
  WorkoutMood? _latestMood;
  int _lastLiveMinutes = -1;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? LocalTrainingRepository(locator<LocalTrainingDatabase>());
    _today = _dateOnly(DateTime.now());
    _selectedDate = _today;
    _visibleMonth = DateTime(_today.year, _today.month);
    _scrollController.addListener(_handleScroll);
    LocalGymSessionController.instance.addListener(_refreshAfterWorkoutChange);
    LocalGymSessionController.instance.clockTick.addListener(_handleClockTick);
    RedesignDataRefresh.instance.revision.addListener(_reloadVisibleMonths);
    unawaited(_initRimShader());
    unawaited(_loadHomeWidgets());
    unawaited(_loadInitial());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _syncWeather();
  }

  Future<void> _loadHomeWidgets() async {
    bool showCalendar = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      showCalendar = prefs.getBool(_homeCalendarPrefKey) ?? true;
    } on Object {
      showCalendar = true;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _showCalendar = showCalendar;
      _prefsLoaded = true;
    });
    _syncWeather();
  }

  Future<void> _refreshLatestMood() async {
    final mood = await _repository.latestMood(DateTime.now());
    if (!mounted) {
      return;
    }
    _latestMood = mood;
    _syncWeather();
  }

  void _handleScroll() {
    HomeWeatherScope.read(context)?.controller.refreshStaticLedge();
  }

  Future<void> _initRimShader() async {
    final wasReady = isYoursRimRefractionReady;
    await loadYoursRimRefraction();
    if (mounted && !wasReady && isYoursRimRefractionReady) {
      setState(() {});
    }
  }

  Future<void> _loadInitial() async {
    await _repository.ensureSeedData();
    _seeded = true;
    final prevMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    await Future.wait([
      _ensureMonth(_visibleMonth),
      _ensureMonth(prevMonth),
      _refreshLatestMood(),
    ]);
  }

  Future<void> _ensureMonth(DateTime month) async {
    final key = DateTime(month.year, month.month);
    if (_months.containsKey(key) || _loadingMonths.contains(key)) {
      return;
    }
    _loadingMonths.add(key);
    try {
      if (!_seeded) {
        await _repository.ensureSeedData();
        _seeded = true;
      }
      final data = await _repository.getDailyRecordsForMonth(key);
      if (mounted) {
        setState(() {
          _months[key] = data;
        });
        _syncWeather();
      }
    } finally {
      _loadingMonths.remove(key);
    }
  }

  LocalTrainingDailyRecord? _recordOf(DateTime date) {
    return _months[DateTime(date.year, date.month)]?[_dateOnly(date)];
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    LocalGymSessionController.instance.removeListener(_refreshAfterWorkoutChange);
    LocalGymSessionController.instance.clockTick.removeListener(_handleClockTick);
    RedesignDataRefresh.instance.revision.removeListener(_reloadVisibleMonths);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleClockTick() {
    if (!mounted || !_tickerEnabled) {
      return;
    }
    final session = LocalGymSessionController.instance;
    final nextMinutes =
        (_selectedDate == _today && session.isActive) ? session.elapsed.inMinutes : -1;
    if (nextMinutes != _lastLiveMinutes) {
      _lastLiveMinutes = nextMinutes;
      setState(() {});
    }
  }

  void _refreshAfterWorkoutChange() {
    if (LocalGymSessionController.instance.isActive) {
      return;
    }
    _reloadVisibleMonths();
  }

  void _reloadVisibleMonths() {
    if (!mounted) {
      return;
    }
    final prevMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    final nextMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    final selectedMonth = DateTime(_selectedDate.year, _selectedDate.month);
    setState(() {
      _months.clear();
    });
    unawaited(_ensureMonth(_visibleMonth));
    unawaited(_ensureMonth(prevMonth));
    unawaited(_ensureMonth(nextMonth));
    unawaited(_ensureMonth(selectedMonth));
    unawaited(_refreshLatestMood());
  }

  void _syncWeather() {
    if (!mounted || !_prefsLoaded) {
      return;
    }
    final scope = HomeWeatherScope.read(context);
    if (scope == null) {
      return;
    }
    final baseRecord = _recordOf(_selectedDate);
    final isFuture = _selectedDate.isAfter(_today);
    final hasRecord = baseRecord != null &&
        (baseRecord.sessionCount > 0 ||
            baseRecord.setCount > 0 ||
            baseRecord.freeRecordCount > 0);
    final selectedMood = (!isFuture || hasRecord) ? baseRecord?.mood : null;
    if (_showCalendar) {
      scope.controller.setLedgeSource(_cardLedge);
      scope.controller.setOccludersSource(_occluders);
      scope.controller.setMood(selectedMood);
    } else {
      scope.controller.setLedgeSource(null);
      scope.controller.setOccludersSource(null);
      scope.controller.setMood(selectedMood ?? _latestMood);
    }
  }

  Offset? _boxOffsetInLayer(RenderBox box, RenderBox layer) {
    if (!layer.hasSize) {
      return null;
    }
    RenderObject? node = box;
    while (node != null && node != layer) {
      if (node is RenderBox && !node.hasSize) {
        return null;
      }
      node = node.parent;
    }
    if (node != layer) {
      return null;
    }
    return box.localToGlobal(Offset.zero, ancestor: layer);
  }

  WeatherLedge? _cardLedge() {
    if (!mounted || !_showCalendar) {
      return null;
    }
    final card = _dayCardKey.currentContext?.findRenderObject();
    final layer = HomeWeatherScope.read(context)?.layerBox;
    if (card is! RenderBox || layer == null || !card.attached || !card.hasSize) {
      return null;
    }
    final topLeft = _boxOffsetInLayer(card, layer);
    if (topLeft == null) {
      return null;
    }
    final rect = topLeft & card.size;
    if (rect.top < MediaQuery.paddingOf(context).top + 8 ||
        rect.top > layer.size.height - 20) {
      return null;
    }
    return WeatherLedge(
      id: 'card',
      left: rect.left,
      right: rect.right,
      top: rect.top,
      radius: kYoursHomeDayCardRadius,
    );
  }

  List<RRect> _occluders() {
    if (!mounted || !_showCalendar) {
      return const <RRect>[];
    }
    final layer = HomeWeatherScope.read(context)?.layerBox;
    if (layer == null) {
      return const <RRect>[];
    }
    final result = <RRect>[];
    void addBox(GlobalKey key, double radius) {
      final ro = key.currentContext?.findRenderObject();
      if (ro is! RenderBox || !ro.attached || !ro.hasSize) {
        return;
      }
      final topLeft = _boxOffsetInLayer(ro, layer);
      if (topLeft == null) {
        return;
      }
      final rect = topLeft & ro.size;
      if (rect.width > 0 && rect.height > 0) {
        result.add(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
      }
    }
    addBox(_dayCardKey, kYoursHomeDayCardRadius);
    addBox(_calendarCardKey, kYoursHomeCalendarCardRadius);
    return result;
  }

  void _onConfigChanged(String key, bool value) {
    if (key != 'calendar') {
      return;
    }
    setState(() => _showCalendar = value);
    unawaited(
      SharedPreferences.getInstance()
          .then((prefs) => prefs.setBool(_homeCalendarPrefKey, value))
          .catchError((Object _) => false),
    );
    _syncWeather();
  }

  void _showConfigSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConfigSheet(
        showCalendar: _showCalendar,
        onChanged: _onConfigChanged,
      ),
    );
  }

  void _onMonthChanged(DateTime month) {
    final key = DateTime(month.year, month.month);
    setState(() {
      _visibleMonth = key;
    });
    unawaited(_ensureMonth(key));
    unawaited(_ensureMonth(DateTime(key.year, key.month - 1)));
    unawaited(_ensureMonth(DateTime(key.year, key.month + 1)));
  }

  void _onDaySelected(DateTime date) {
    final normalized = _dateOnly(date);
    if (normalized == _selectedDate) {
      return;
    }
    setState(() {
      _selectedDate = normalized;
    });
    unawaited(_ensureMonth(DateTime(normalized.year, normalized.month)));
    _syncWeather();
  }

  void _onJumpToday() {
    final today = _dateOnly(DateTime.now());
    final todayMonth = DateTime(today.year, today.month);
    setState(() {
      _today = today;
      _selectedDate = today;
      _visibleMonth = todayMonth;
    });
    unawaited(_ensureMonth(todayMonth));
    unawaited(_ensureMonth(DateTime(todayMonth.year, todayMonth.month - 1)));
    unawaited(_ensureMonth(DateTime(todayMonth.year, todayMonth.month + 1)));
    _syncWeather();
  }

  Future<void> _openRecordDetail(DateTime date) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WorkoutRecordDetailPage(
          date: date,
          repository: _repository,
        ),
      ),
    );
  }

  Future<void> _openSharePoster(DateTime date, LocalTrainingDailyRecord record) async {
    unawaited(HapticFeedback.mediumImpact());
    Rect? fromRect;
    final box = _dayCardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      fromRect = box.localToGlobal(Offset.zero) & box.size;
    }
    await openWorkoutSharePoster(
      context: context,
      repository: _repository,
      date: date,
      record: record,
      fromRect: fromRect,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final session = LocalGymSessionController.instance;
    final isTodaySelected = _selectedDate == _today;
    final isFuture = _selectedDate.isAfter(_today);
    final baseRecord = _recordOf(_selectedDate);

    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: YoursFloatingTabBar.contentBottomPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: const ValueKey('home-display-settings'),
                  tooltip: context.l10n.settingsTitle,
                  onPressed: _showConfigSheet,
                  style: IconButton.styleFrom(
                    foregroundColor: palette.muted,
                    minimumSize: const Size.square(44),
                  ),
                  icon: const Icon(Icons.settings_outlined, size: 22),
                ),
              ],
            ),
          ),
          if (_prefsLoaded && _showCalendar)
            NotificationListener<SizeChangedLayoutNotification>(
              onNotification: (_) {
                HomeWeatherScope.read(context)?.controller.refreshStaticLedge();
                return false;
              },
              child: SizeChangedLayoutNotifier(
                child: HomeDayWidget(
              hero: ListenableBuilder(
                listenable: session,
                builder: (context, _) {
                  final liveActive = isTodaySelected && session.isActive;
                  _lastLiveMinutes = liveActive ? session.elapsed.inMinutes : -1;
                  final hasRecord = baseRecord != null &&
                      (baseRecord.sessionCount > 0 ||
                          baseRecord.setCount > 0 ||
                          baseRecord.freeRecordCount > 0);
                  final dayNames = <String>[...?baseRecord?.dayNames];
                  if (liveActive) {
                    final liveDay = session.day?.name.trim() ?? '';
                    final livePlan = session.plan?.name.trim() ?? '';
                    final liveName = liveDay.isNotEmpty ? liveDay : livePlan;
                    if (liveName.isNotEmpty && !dayNames.contains(liveName)) {
                      dayNames.add(liveName);
                    }
                  }
                  final title = dayNames.isNotEmpty
                      ? dayNames.join(' + ')
                      : (baseRecord?.incomplete == true
                            ? context.l10n.homeDefaultIncompleteRecordName
                            : context.l10n.homeDefaultRecordName);
                  final volume = (baseRecord?.totalVolume ?? 0) +
                      (liveActive ? session.completedVolume : 0);
                  final setCount = (baseRecord?.setCount ?? 0) +
                      (liveActive ? session.completedStandardSetCount : 0);
                  final freeCount = (baseRecord?.freeRecordCount ?? 0) +
                      (liveActive ? session.completedFreeRecordCount : 0);
                  final minutes = (baseRecord?.duration.inMinutes ?? 0) +
                      (liveActive ? session.elapsed.inMinutes : 0);
                  final mood = baseRecord?.mood;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: -34,
                        height: 360,
                        child: YoursHomeHeroBackdrop(
                          day: _selectedDate.day,
                          trained: (!isFuture && liveActive) || hasRecord,
                          mood: (!isFuture || hasRecord) ? mood : null,
                          scroll: _scrollController,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(kGutter, 104, kGutter, 0),
                        child: KeyedSubtree(
                          key: _dayCardKey,
                          child: YoursGlassDayCard(
                            key: const ValueKey('home-record-card'),
                            onTap: (hasRecord || liveActive)
                                ? () => _openRecordDetail(_selectedDate)
                                : null,
                            onLongPress: baseRecord != null && hasRecord
                                ? () => _openSharePoster(_selectedDate, baseRecord)
                                : null,
                            child: YoursHomeDayCardContent(
                              date: _selectedDate,
                              isFuture: isFuture,
                              isInProgress: liveActive,
                              hasRecord: hasRecord,
                              incomplete: baseRecord?.incomplete ?? false,
                              mood: (!isFuture || hasRecord) ? mood : null,
                              title: title,
                              volume: volume,
                              setCount: setCount,
                              freeRecordCount: freeCount,
                              minutes: minutes,
                              userNote: baseRecord?.userNote ?? '',
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              calendar: Padding(
                padding: const EdgeInsets.symmetric(horizontal: kGutter),
                child: RepaintBoundary(
                  key: _calendarCardKey,
                  child: YoursHomeCalendarCard(
                    visibleMonth: _visibleMonth,
                    selectedDate: _selectedDate,
                    today: _today,
                    recordsForMonth: (month) => _months[DateTime(month.year, month.month)],
                    onMonthChanged: _onMonthChanged,
                    onDaySelected: _onDaySelected,
                    onJumpToday: _onJumpToday,
                  ),
                ),
              ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Combined Day Card + Calendar dashboard widget toggled as one unit.
class HomeDayWidget extends StatelessWidget {
  const HomeDayWidget({
    super.key,
    required this.hero,
    required this.calendar,
  });

  final Widget hero;
  final Widget calendar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hero,
        const SizedBox(height: 16),
        calendar,
      ],
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
