/// Profile page — fourth tab. Companion days, rolling volume summary, data
/// management, and settings.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/app_update_service.dart';
import 'package:yours/redesign/data/backup_service.dart';
import 'package:yours/redesign/data/backup_platform_bridge.dart';
import 'package:yours/redesign/data/harmony_sqlite.dart';
import 'package:yours/redesign/data/local_sync_queue_repository.dart';
import 'package:yours/redesign/data/local_training_database.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/data/local_training_repository.dart';
import 'package:yours/redesign/data/redesign_data_refresh.dart';
import 'package:yours/redesign/data/yours_vault_service.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/localized_error.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/navigation/main_shell.dart';
import 'package:yours/redesign/navigation/tab_item.dart';
import 'package:yours/redesign/pages/profile/profile_volume_prefs.dart';
import 'package:yours/redesign/pages/profile/settings_page.dart';
import 'package:yours/redesign/pages/profile/skills_page.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';
import 'package:url_launcher/url_launcher.dart';
part 'profile_page/profile_cards.dart';
part 'profile_page/data_management_page.dart';
part 'profile_page/about_sheet.dart';
part 'profile_page/restore_sheet.dart';
part 'profile_page/server_backup_settings_sheet.dart';
part 'profile_page/profile_actions.dart';
part 'profile_page/profile_actions_backup.dart';
part 'profile_page/profile_actions_server.dart';
part 'profile_page/profile_actions_settings.dart';
part 'profile_page/profile_actions_vault.dart';

const _officialWebsiteUrl = 'https://yours-app.uk';
const _privacyPolicyUrl = 'https://yours-app.uk/privacy-policy.html';
const _githubRepositoryUrl = 'https://github.com/Maqiaogongmin/yours-app';
const _harmonyFilesChannel = MethodChannel('yours/files');

Future<bool> _openExternalUrlOnHarmonyOS(String url) async {
  final launched = await _harmonyFilesChannel.invokeMethod<bool>(
    'openExternalUrl',
    {'url': url},
  );
  return launched ?? false;
}

Future<bool> _openExternalUrl(BuildContext context, String url) async {
  try {
    return isHarmonyOS
        ? await _openExternalUrlOnHarmonyOS(url)
        : await launchUrl(
            Uri.parse(url),
            mode: LaunchMode.externalApplication,
          );
  } on Object {
    return false;
  }
}

String _localizedProfileDataError(BuildContext context, Object error) {
  return localizedErrorDetail(context, error);
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.repository});

  final LocalTrainingRepository? repository;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with WidgetsBindingObserver {
  final _backupService = BackupService();
  final _vaultService = YoursVaultService();
  final _appUpdateService = AppUpdateService.instance;
  final _dataManagementSnapshot = ValueNotifier<YoursDataManagementSnapshot>(
    const YoursDataManagementSnapshot(),
  );
  late final LocalTrainingRepository _repository =
      widget.repository ?? LocalTrainingRepository(locator<LocalTrainingDatabase>());
  LocalSyncQueueRepository get _syncQueue =>
      LocalSyncQueueRepository(locator<LocalTrainingDatabase>());
  File? _latestBackup;
  DateTime? _latestBackupUpdatedAt;
  DateTime? _latestICloudExportedAt;
  ServerBackupSettings _serverBackupSettings = const ServerBackupSettings(
    baseUrl: '',
    apiToken: '',
  );
  int? _pendingSyncCount;
  Directory? _latestVaultDirectory;
  DateTime? _latestVaultExportedAt;
  ICloudDriveStatus? _iCloudStatus;
  YoursDataManagementActivity? _iCloudActivity;
  ServerSyncStatus? _serverSyncStatus;
  YoursDataManagementError? _serverStatusError;
  DataActionOutcome? _backupOutcome;
  DataActionOutcome? _vaultOutcome;
  DataActionOutcome? _serverOutcome;
  int _outcomeCounter = 0;
  String _appVersion = '';
  bool _busy = false;
  late final _actions = _ProfilePageActions(this);

  ValueListenable<int>? _tabScope;
  late final Future<VolumeRange> _volumeRangePrefFuture;
  bool _initializedSummary = false;
  bool _prefsLoaded = false;
  bool _revealed = false;
  bool _summaryLoading = false;
  bool _reloadQueued = false;
  bool _summaryDirty = true;
  DateTime? _summaryDate;
  VolumeRange _range = VolumeRange.week;
  ProfileSummary _summary = ProfileSummary.empty;
  int _displayDays = 0;
  num _displayVolume = 0;

  bool get _isProfileTabSelected =>
      _tabScope == null || _tabScope!.value == TabItem.profile.index;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _volumeRangePrefFuture = loadProfileVolumeRange();
    unawaited(_preloadVolumeRangePref());
    _loadLatestBackup();
    _loadServerBackupSettings();
    _loadPendingSyncCount();
    _loadDefaultVaultDirectory();
    _loadICloudStatus();
    unawaited(_loadAppVersion());
    RedesignDataRefresh.instance.revision.addListener(_handleDataRevisionChanged);
    RedesignDataRefresh.instance.syncQueueRevision.addListener(_handleSyncQueueChanged);
  }

  Future<void> _preloadVolumeRangePref() async {
    try {
      final range = await _volumeRangePrefFuture;
      if (!mounted || _prefsLoaded) {
        return;
      }
      setState(() {
        _range = range;
        _prefsLoaded = true;
      });
    } on Object {
      if (!mounted || _prefsLoaded) {
        return;
      }
      setState(() {
        _prefsLoaded = true;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tab = ShellTabScope.maybeOf(context);
    if (tab != _tabScope) {
      _tabScope?.removeListener(_onTabChanged);
      _tabScope = tab?..addListener(_onTabChanged);
    }
    if (!_initializedSummary) {
      _initializedSummary = true;
      if (_isProfileTabSelected) {
        unawaited(_reloadSummary());
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _summaryDirty = true;
      if (_isProfileTabSelected) {
        unawaited(_reloadSummary());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabScope?.removeListener(_onTabChanged);
    RedesignDataRefresh.instance.revision.removeListener(_handleDataRevisionChanged);
    RedesignDataRefresh.instance.syncQueueRevision.removeListener(_handleSyncQueueChanged);
    _dataManagementSnapshot.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (mounted && _isProfileTabSelected && (_summaryDirty || _summaryDate != today)) {
      unawaited(_reloadSummary());
    }
  }

  void _handleDataRevisionChanged() {
    _summaryDirty = true;
    if (mounted && _isProfileTabSelected) {
      unawaited(_reloadSummary());
    }
  }

  Future<void> _reloadSummary() async {
    if (_summaryLoading) {
      _reloadQueued = true;
      return;
    }
    _summaryLoading = true;
    _summaryDirty = false;
    try {
      final range = _prefsLoaded ? _range : await _volumeRangePrefFuture;
      final now = DateTime.now();
      final summary = await _repository.getProfileSummary(
        now,
        firstWeekday: DateTime.monday,
      );
      if (!mounted) {
        return;
      }
      _summaryDate = DateTime(now.year, now.month, now.day);

      final disableAnimations = MediaQuery.disableAnimationsOf(context);
      if (!_revealed) {
        _revealed = true;
        if (disableAnimations) {
          setState(() {
            _prefsLoaded = true;
            _range = range;
            _summary = summary;
            _displayDays = summary.companionDays;
            _displayVolume = summary.volumeFor(range);
          });
        } else {
          setState(() {
            _prefsLoaded = true;
            _range = range;
            _summary = summary;
            _displayDays = 0;
            _displayVolume = 0;
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            setState(() {
              _displayDays = _summary.companionDays;
              _displayVolume = _summary.volumeFor(_range);
            });
          });
        }
      } else {
        final nextVol = summary.volumeFor(_range);
        if (_prefsLoaded &&
            summary.companionDays == _summary.companionDays &&
            summary.firstDay == _summary.firstDay &&
            nextVol == _displayVolume) {
          return;
        }
        setState(() {
          _prefsLoaded = true;
          _summary = summary;
          _displayDays = summary.companionDays;
          _displayVolume = nextVol;
        });
      }
    } on Object {
      // 静默降级，保留上一次显示值并确保卡片可见。
      _summaryDirty = true;
      if (mounted && !_prefsLoaded) {
        setState(() {
          _prefsLoaded = true;
          _revealed = true;
        });
      }
    } finally {
      _summaryLoading = false;
      if (_reloadQueued && mounted) {
        _reloadQueued = false;
        unawaited(_reloadSummary());
      }
    }
  }

  void _onVolumeRangeChanged(VolumeRange range) {
    setState(() {
      _prefsLoaded = true;
      _range = range;
      if (_revealed) {
        _displayVolume = _summary.volumeFor(range);
      }
    });
    unawaited(saveProfileVolumeRange(range));
  }

  String? _sinceText(BuildContext context) {
    final first = _summary.firstDay;
    if (first == null || _summary.companionDays <= 0) {
      return null;
    }
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'zh' || lang == 'ja') {
      final mm = first.month.toString().padLeft(2, '0');
      final dd = first.day.toString().padLeft(2, '0');
      return context.l10n.profileSinceDate('${first.year}.$mm.$dd');
    }
    const enMonths = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return context.l10n.profileSinceDate(
      '${enMonths[first.month - 1]} ${first.day}, ${first.year}',
    );
  }

  void _handleSyncQueueChanged() {
    _summaryDirty = true;
    if (!mounted) {
      return;
    }
    unawaited(_loadPendingSyncCount());
  }

  YoursDataManagementSnapshot _currentDataManagementSnapshot() {
    return YoursDataManagementSnapshot(
      latestBackupName: _latestBackup == null ? null : _actions.fileName(_latestBackup!.path),
      latestBackupUpdatedAt: _latestBackupUpdatedAt,
      latestICloudExportedAt: _latestICloudExportedAt,
      latestVaultPath: _latestVaultDirectory?.path,
      latestVaultExportedAt: _latestVaultExportedAt,
      serverConfigured: _serverBackupSettings.isConfigured,
      iCloudStatus: _iCloudStatus,
      iCloudActivity: _iCloudActivity,
      serverSyncStatus: _serverSyncStatus,
      serverStatusError: _serverStatusError,
      pendingSyncCount: _pendingSyncCount,
      backupOutcome: _backupOutcome,
      vaultOutcome: _vaultOutcome,
      serverOutcome: _serverOutcome,
      busy: _busy,
    );
  }

  DataActionOutcome _nextOutcome(
    String message, {
    YoursOutcomeTone tone = YoursOutcomeTone.success,
  }) {
    return DataActionOutcome(message, tone: tone, id: ++_outcomeCounter);
  }

  String? _shortBackupTrailing(BuildContext context) {
    final dt = _latestBackupUpdatedAt;
    if (dt == null) {
      return null;
    }
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final formatted = sameDay
        ? _dataManagementHmText(dt)
        : '${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    return context.l10n.profileBackedUpAt(formatted);
  }

  void _publishDataManagementSnapshot() {
    _dataManagementSnapshot.value = _currentDataManagementSnapshot();
  }

  void _updateActionState(VoidCallback fn) => setState(fn);

  Future<void> _loadLatestBackup() async {
    try {
      final latest = await _backupService.latestBackup();
      final updatedAt = latest?.lastModifiedSync();
      if (!mounted) {
        return;
      }
      setState(() {
        _latestBackup = latest;
        _latestBackupUpdatedAt = updatedAt;
      });
      _publishDataManagementSnapshot();
    } on Object {
      // 静默降级 —— 容器未就绪时 latestBackup() 可能失败。
    }
  }

  Future<void> _loadServerBackupSettings() async {
    try {
      final settings = await _backupService.loadServerBackupSettings();
      if (!mounted) {
        return;
      }
      setState(() => _serverBackupSettings = settings);
      _publishDataManagementSnapshot();
    } on Object {
      // 静默降级。
    }
  }

  Future<void> _loadPendingSyncCount() async {
    try {
      final count = await _syncQueue.pendingCount();
      if (!mounted) {
        return;
      }
      setState(() => _pendingSyncCount = count);
      _publishDataManagementSnapshot();
    } on Object {
      // 静默降级。
    }
  }

  Future<void> _loadDefaultVaultDirectory() async {
    try {
      final directory = await _vaultService.defaultVaultDirectory();
      final exportedAt = await _latestVaultExportedAtFrom(directory);
      if (!mounted) {
        return;
      }
      setState(() {
        _latestVaultDirectory = directory;
        _latestVaultExportedAt = exportedAt;
      });
      _publishDataManagementSnapshot();
    } on Object {
      // 容器可能尚未就绪（首次安装/更新后），静默降级。
      // 用户点击「导出 Vault」时 exportDefaultVault() 会重新获取路径。
    }
  }

  Future<DateTime?> _latestVaultExportedAtFrom(Directory directory) async {
    final manifest = File('${directory.path}/manifest.json');
    if (!manifest.existsSync()) {
      return null;
    }
    try {
      final decoded = jsonDecode(manifest.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        final exportedAt = decoded['exportedAt'] as String?;
        if (exportedAt != null) {
          return DateTime.tryParse(exportedAt);
        }
      }
      return manifest.lastModifiedSync();
    } on Object {
      return null;
    }
  }

  Future<void> _loadICloudStatus() async {
    if (!Platform.isIOS) {
      return;
    }
    final status = await _backupService.getICloudStatus();
    if (!mounted) {
      return;
    }
    setState(() => _iCloudStatus = status);
    _publishDataManagementSnapshot();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) {
        return;
      }
      final version = info.version.trim();
      if (version.isNotEmpty) {
        setState(() => _appVersion = version);
      }
    } on Object {
      // 静默降级 —— 测试环境或未接入原生插件时可能无平台实现。
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        kGutter,
        12,
        kGutter,
        YoursFloatingTabBar.contentBottomPadding(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section Title ─────────────────────────────────────────
          _SectionHeader(title: context.l10n.profileTitle),

          YoursProfileCompanionCard(
            days: _displayDays,
            sinceText: _sinceText(context),
          ),
          const SizedBox(height: 14),

          if (_prefsLoaded)
            YoursProfileVolumeCard(
              volume: _displayVolume,
              range: _range,
              onRangeChanged: _onVolumeRangeChanged,
            )
          else
            const SizedBox(height: 172),
          const SizedBox(height: 14),

          YoursListGroup(
            children: [
              YoursProfileRow(
                key: const ValueKey('profile-data-entry'),
                icon: Icons.storage_rounded,
                title: context.l10n.dataManagement,
                trailingValue: _busy ? null : _shortBackupTrailing(context),
                onTap: _actions.openDataManagement,
              ),
              YoursProfileRow(
                key: const ValueKey('profile-skills-entry'),
                icon: Icons.create_new_folder_outlined,
                title: context.l10n.profileSkillsTitle,
                onTap: _actions.openSkills,
              ),
              YoursProfileRow(
                key: const ValueKey('profile-about-entry'),
                icon: Icons.info_outline_rounded,
                title: context.l10n.aboutYours,
                trailingValue: _appVersion.isEmpty ? null : _appVersion,
                trailingNumeric: true,
                onTap: _actions.showAboutYoursSheet,
              ),
            ],
          ),
          const SizedBox(height: 14),

          YoursListGroup(
            children: [
              YoursProfileRow(
                key: const ValueKey('profile-settings-entry'),
                icon: Icons.settings_outlined,
                title: context.l10n.settingsTitle,
                onTap: _actions.openSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
