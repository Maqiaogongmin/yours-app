/// Main shell — pure 4-tab bottom nav. No top bar. No floating gear.
///
/// Page content fills the screen. Gear icon is managed by each page individually.
/// Only the home page shows a gear (embedded in "今日状态" header).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yours/redesign/data/app_update_service.dart';
import 'package:yours/redesign/data/backup_service.dart';
import 'package:yours/redesign/data/redesign_data_refresh.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/navigation/tab_item.dart';
import 'package:yours/redesign/pages/exercises/exercise_library_page.dart';
import 'package:yours/redesign/pages/home/home_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_mode_page.dart';
import 'package:yours/redesign/pages/plan/local_gym_session_controller.dart';
import 'package:yours/redesign/pages/plan/plan_page.dart';
import 'package:yours/redesign/pages/profile/profile_page.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with WidgetsBindingObserver, TickerProviderStateMixin, RouteAware {
  static const int _screenshotInitialTab = int.fromEnvironment(
    'YOURS_SCREENSHOT_TAB',
    defaultValue: 0,
  );
  final BackupService _backupService = BackupService();
  final AppUpdateService _appUpdateService = AppUpdateService.instance;
  final GlobalKey _weatherLayerKey = GlobalKey();
  late final HomeWeatherController _weather = HomeWeatherController(vsync: this);
  ModalRoute<void>? _subscribedRoute;
  int _selectedIndex = _screenshotInitialTab.clamp(0, TabItem.values.length - 1);
  late final ValueNotifier<int> _selectedTab = ValueNotifier<int>(_selectedIndex);
  int _dataRevision = 0;
  late List<Widget> _tabPages = _buildTabPages();
  bool _autoBackupRunning = false;
  bool _autoServerSyncRunning = false;
  DateTime? _lastAutoServerSyncAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    RedesignDataRefresh.instance.revision.addListener(_handleDataRefresh);
    unawaited(loadYoursRimRefraction());
    _createDailyBackupIfNeeded();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_runAutomaticServerSync(reason: 'app_open'));
    });
    unawaited(_appUpdateService.checkForUpdates(silent: true));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        yoursRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      yoursRouteObserver.subscribe(this, route);
    }
    _syncWeatherEnvironment();
  }

  void _syncWeatherEnvironment() {
    final mq = MediaQuery.of(context);
    final useTabletShell = _shouldUseTabletShell(mq.size);
    final barRect = useTabletShell ? null : YoursFloatingTabBar.barRect(mq.size, mq);
    final barLedge =
        barRect == null || barRect.top < 58 || barRect.top > mq.size.height - 20
            ? null
            : WeatherLedge(
                id: 'bar',
                left: barRect.left,
                right: barRect.right,
                top: barRect.top,
                radius: YoursFloatingTabBar.barRadius,
              );
    _weather.setFallbackBarLedge(barLedge);
    _weather.syncEnvironment(
      homeTabSelected: _selectedIndex == TabItem.home.index,
      reduceMotion: mq.disableAnimations,
      tier: YoursGlassTier.of(context),
    );
  }

  @override
  void didPushNext() {
    _weather.syncEnvironment(covered: true);
  }

  @override
  void didPopNext() {
    _weather.syncEnvironment(covered: false);
  }

  @override
  void dispose() {
    if (_subscribedRoute != null) {
      yoursRouteObserver.unsubscribe(this);
    }
    WidgetsBinding.instance.removeObserver(this);
    RedesignDataRefresh.instance.revision.removeListener(_handleDataRefresh);
    _weather.dispose();
    _selectedTab.dispose();
    super.dispose();
  }

  void _handleDataRefresh() {
    if (!mounted) {
      return;
    }
    setState(() {
      _dataRevision = RedesignDataRefresh.instance.revision.value;
      _tabPages = _buildTabPages();
    });
  }

  List<Widget> _buildTabPages() => [
        const HomePage(),
        PlanPage(key: ValueKey('plan-$_dataRevision')),
        ExerciseLibraryPage(key: ValueKey('exercise-$_dataRevision')),
        const ProfilePage(),
      ];

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _weather.syncEnvironment(appResumed: state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _createBackgroundBackupIfNeeded();
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_runAutomaticServerSync(reason: 'app_resumed'));
    }
  }

  void _onTabTapped(int index) {
    if (_selectedIndex == index) {
      return;
    }
    setState(() => _selectedIndex = index);
    _selectedTab.value = index;
    _weather.syncEnvironment(homeTabSelected: index == TabItem.home.index);
  }

  Future<void> _createDailyBackupIfNeeded() async {
    await _createAutomaticBackupIfNeeded(reason: 'daily_open', daily: true);
  }

  Future<void> _createBackgroundBackupIfNeeded() async {
    await _createAutomaticBackupIfNeeded(reason: 'app_background', daily: true);
  }

  Future<void> _createAutomaticBackupIfNeeded({
    required String reason,
    required bool daily,
  }) async {
    if (_autoBackupRunning) {
      return;
    }
    _autoBackupRunning = true;
    try {
      await _backupService.createAutomaticBackupIfNeeded(reason: reason, daily: daily);
      await _runAutomaticServerSync(reason: 'after_$reason');
    } on Object {
      // 自动备份不能打断正常使用；失败信息仍可在手动备份/恢复时暴露。
    } finally {
      _autoBackupRunning = false;
    }
  }

  Future<void> _runAutomaticServerSync({required String reason}) async {
    if (_autoServerSyncRunning) {
      return;
    }
    final now = DateTime.now();
    final last = _lastAutoServerSyncAt;
    if (last != null && now.difference(last) < const Duration(minutes: 5)) {
      return;
    }
    _autoServerSyncRunning = true;
    try {
      final settings = await _backupService.loadServerBackupSettings();
      if (!settings.isConfigured) {
        return;
      }
      _lastAutoServerSyncAt = now;
      final result = await _backupService.syncNowWithServer();
      final sync = result.sync;
      if (result.state == ServerSmartSyncState.synced &&
          sync != null &&
          sync.appliedEventCount > 0) {
        RedesignDataRefresh.instance.notifyRestored();
      }
    } on Object {
      // 自动同步不能打断正常使用；手动“立即同步”会显示具体错误。
    } finally {
      _autoServerSyncRunning = false;
    }
  }

  void _openActiveWorkout() {
    final session = LocalGymSessionController.instance;
    final plan = session.plan;
    if (plan == null || !session.isActive) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LocalGymModePage(plan: plan, day: session.day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final useTabletShell = _shouldUseTabletShell(size);
    final palette = context.yoursPalette;
    final pages = IndexedStack(
      index: _selectedIndex,
      children: [
        for (var i = 0; i < _tabPages.length; i++)
          if (i == TabItem.home.index)
            TickerMode(
              enabled: _selectedIndex == TabItem.home.index,
              child: _tabPages[i],
            )
          else
            _tabPages[i],
      ],
    );

    return Scaffold(
      backgroundColor: palette.bg,
      extendBody: !useTabletShell,
      body: HomeWeatherScope(
        controller: _weather,
        layerKey: _weatherLayerKey,
        child: Stack(
          children: [
            Positioned.fill(
              child: HomeWeatherLayer(
                controller: _weather,
                layerKey: _weatherLayerKey,
                enabled: _selectedIndex == TabItem.home.index,
              ),
            ),
            SafeArea(
              bottom: useTabletShell,
              child: Stack(
                children: [
                  ShellTabScope(
                    selected: _selectedTab,
                    child: useTabletShell
                        ? Row(
                            children: [
                              _SideNavRail(selectedIndex: _selectedIndex, onTap: _onTabTapped),
                              Expanded(child: pages),
                            ],
                          )
                        : _TabEntrance(index: _selectedIndex, child: pages),
                  ),
                  _ActiveWorkoutBubble(onTap: _openActiveWorkout),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: useTabletShell
          ? null
          : ValueListenableBuilder<bool>(
              valueListenable: _weather.hasWeatherVisual,
              builder: (context, hasWeather, _) {
                return YoursFloatingTabBar(
                  count: TabItem.values.length,
                  selectedIndex: _selectedIndex,
                  onChanged: _onTabTapped,
                  showScrim: !(_selectedIndex == 0 && hasWeather),
                  semanticGroupLabel: context.l10n.navMainTabsLabel,
                  semanticLabels: [
                    for (final item in TabItem.values) item.label(context.l10n),
                  ],
                  itemBuilder: (context, index, color, insideLens) {
                    final item = TabItem.values[index];
                    return YoursFloatingTabItem(
                      icon: YoursTabIcon(
                        asset: item.iconAsset,
                        color: color,
                        size: 23,
                      ),
                      label: item.label(context.l10n),
                      color: color,
                      insideLens: insideLens,
                    );
                  },
                );
              },
            ),
    );
  }
}

bool _shouldUseTabletShell(Size size) {
  return size.shortestSide >= 700 && size.width > size.height;
}

class _SideNavRail extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;

  const _SideNavRail({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final surface = palette.surface;
    final border = palette.border;
    final fg = palette.fg;
    final muted = palette.muted;
    const items = TabItem.values;

    return Container(
      width: 104,
      decoration: BoxDecoration(
        color: surface,
        border: Border(right: BorderSide(color: border, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      child: Column(
        children: [
          Tooltip(
            message: context.l10n.appName,
            child: const YoursBrandMark(),
          ),
          const SizedBox(height: 24),
          for (final entry in items.asMap().entries) ...[
            _SideNavItem(
              item: entry.value,
              selected: entry.key == selectedIndex,
              fg: fg,
              muted: muted,
              palette: palette,
              onTap: () => onTap(entry.key),
            ),
            const SizedBox(height: 8),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final TabItem item;
  final bool selected;
  final Color fg;
  final Color muted;
  final YoursPalette palette;
  final VoidCallback onTap;

  const _SideNavItem({
    required this.item,
    required this.selected,
    required this.fg,
    required this.muted,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: item.label(context.l10n),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? palette.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: selected
                ? Border.all(color: palette.accent.withValues(alpha: 0.18))
                : Border.all(color: Colors.transparent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              YoursTabIcon(
                asset: item.iconAsset,
                color: selected ? palette.accent : muted,
                size: 25,
              ),
              const SizedBox(height: 6),
              Text(
                item.label(context.l10n),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context
                    .yoursText(YoursTextRole.body)
                    .copyWith(
                      color: selected ? fg : muted,
                      fontSize: 12,
                      height: 1.15,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveWorkoutBubble extends StatelessWidget {
  final VoidCallback onTap;

  const _ActiveWorkoutBubble({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final session = LocalGymSessionController.instance;
    final palette = context.yoursPalette;
    return AnimatedBuilder(
      animation: Listenable.merge([session, session.clockTick]),
      builder: (context, _) {
        if (!session.isActive || session.plan == null) {
          return const SizedBox.shrink();
        }
        final isResting = session.isResting && !session.isFinished;
        final isOvertime = isResting && session.isRestOvertime;
        final label = isOvertime
            ? context.l10n.workoutRestBubbleOver
            : (isResting
                ? context.l10n.workoutRestBubble(_shortRestText(session.restRemainingSeconds))
                : _elapsedText(session.elapsed));
        return Positioned(
          right: 18,
          bottom: 18,
          child: SafeArea(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isOvertime ? palette.success : palette.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOvertime ? Icons.bolt_rounded : Icons.timer_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      label,
                      style: context
                          .yoursText(YoursTextRole.body)
                          .copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _shortRestText(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safe ~/ 60;
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _elapsedText(Duration elapsed) {
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = elapsed.inHours;
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }
}

class ShellTabScope extends InheritedNotifier<ValueNotifier<int>> {
  const ShellTabScope({
    super.key,
    required ValueNotifier<int> selected,
    required super.child,
  }) : super(notifier: selected);

  /// Returns the selected tab listenable without subscribing to rebuilds;
  /// listeners attach cleanly in `didChangeDependencies`.
  static ValueListenable<int>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellTabScope>()?.notifier;
}

class _TabEntrance extends StatefulWidget {
  const _TabEntrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1.0,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: const Cubic(0.2, 0.8, 0.2, 1.0),
  );
  int _direction = 1;

  @override
  void didUpdateWidget(_TabEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _direction = widget.index > oldWidget.index ? 1 : -1;
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final dx = _controller.isCompleted
            ? 0.0
            : _direction * 18.0 * (1.0 - _curve.value);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: RepaintBoundary(child: widget.child),
    );
  }
}

class YoursTabIcon extends StatelessWidget {
  final String asset;
  final Color color;
  final double size;

  const YoursTabIcon({
    super.key,
    required this.asset,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
