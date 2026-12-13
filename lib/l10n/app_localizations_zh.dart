// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => '有思';

  @override
  String get tabHome => '首页';

  @override
  String get tabPlan => '训练计划';

  @override
  String get tabExercises => '动作库';

  @override
  String get tabProfile => '我的';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '删除';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonSave => '保存';

  @override
  String get commonAdd => '添加';

  @override
  String get commonClose => '关闭';

  @override
  String get commonRestore => '恢复';

  @override
  String get commonSettings => '设置';

  @override
  String get commonTest => '测试';

  @override
  String get commonSyncNow => '立即同步';

  @override
  String get commonPendingSync => '待同步';

  @override
  String get commonSynced => '已同步';

  @override
  String get commonUnknownError => '未知错误';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get aboutYours => '关于有思（Yours）';

  @override
  String get officialWebsite => '官网';

  @override
  String get githubRepository => 'GitHub 仓库';

  @override
  String get planTitle => '训练计划';

  @override
  String get planCreate => '新建';

  @override
  String get planNewName => '新训练计划';

  @override
  String get planActive => '使用中';

  @override
  String get planArchived => '已归档';

  @override
  String get planArchive => '归档';

  @override
  String get planRestoreActive => '恢复使用';

  @override
  String get planNoActive => '还没有训练计划。';

  @override
  String get planNoArchived => '还没有已归档的训练计划。';

  @override
  String get planNone => '暂无训练计划';

  @override
  String planCount(int count) {
    return '共 $count 个计划 · 本地优先';
  }

  @override
  String get planSwipeHint => '左滑计划可以进行编辑或删除';

  @override
  String get planScheduleReady => '已完成编排';

  @override
  String get planScheduleIncomplete => '编排未完成';

  @override
  String get planDeleteTitle => '删除训练计划';

  @override
  String planDeleteMessage(String name) {
    return '确定要删除「$name」吗？此操作会先在本地生效，并进入待同步队列。';
  }

  @override
  String planLocalSaveFailed(String error) {
    return '本地训练计划保存失败：$error';
  }

  @override
  String get planDaySelection => '训练日选择';

  @override
  String planSummary(int weeks, int days) {
    return '$weeks 周 · 每周 $days 天';
  }

  @override
  String planScheduledDays(String summary, int count) {
    return '$summary · 已编排 $count 个训练日';
  }

  @override
  String planWeek(int week) {
    return '第 $week 周';
  }

  @override
  String get planMarkWeekComplete => '标记为已完成';

  @override
  String get planUnmarkWeekComplete => '取消完成标记';

  @override
  String get planNoActions => '当天未安排动作，点击添加';

  @override
  String get planRestoreArchivedTitle => '恢复使用这份计划？';

  @override
  String get planRestoreArchivedMessage => '已归档计划需要先恢复为使用中，才能开始训练。';

  @override
  String planDatabaseInitFailed(String error) {
    return '本地训练数据库初始化失败：$error';
  }

  @override
  String get planEditTitle => '编辑训练计划';

  @override
  String get planName => '计划名称';

  @override
  String get planCycle => '训练周期';

  @override
  String get planWeeksSuffix => ' 周  (1–12)';

  @override
  String get planDaysPerWeek => '每周训练日';

  @override
  String get planDaysSuffix => ' 天  (1–7)';

  @override
  String get planArrangement => '动作安排';

  @override
  String planDayTitle(int week, int day) {
    return '第 $week 周 · D$day';
  }

  @override
  String get planDayName => '训练日名称';

  @override
  String get planAddExercise => '添加动作';

  @override
  String planActionList(int count) {
    return '动作列表 ($count)';
  }

  @override
  String get planNoExerciseHint => '还没有动作。点击「添加动作」从动作库选择。';

  @override
  String get planRemove => '移除';

  @override
  String get planSetSuffix => '组';

  @override
  String get planRepSuffix => '次';

  @override
  String get planRest => '休息';

  @override
  String get planDuration => '持续时间';

  @override
  String get planWeight => '重量';

  @override
  String get planNoteHint => '备注：例如 RIR 2；次数范围 6-8；动作节奏慢下放';

  @override
  String get planAddFromLibrary => '从动作库添加';

  @override
  String planSelectedCount(int count) {
    return '已选 $count';
  }

  @override
  String get planSearchLibrary => '搜索本地动作库';

  @override
  String get planNoMatchingExercise => '没有找到匹配动作。可以先到动作库页面添加。';

  @override
  String get planAdded => '已添加';

  @override
  String get workoutEndTitle => '结束训练？';

  @override
  String get workoutEndIncomplete => '已记录的训练数据会保留。你可以补充本次训练备注。';

  @override
  String get workoutEndEmpty => '当前训练还没有保存任何组记录。确认后会直接关闭训练模式。';

  @override
  String get workoutPostNote => '练后备注';

  @override
  String get workoutPostNoteHint => '例如：肩部不适，放弃侧平举';

  @override
  String get workoutEnd => '结束训练';

  @override
  String get workoutTimer => '训练计时';

  @override
  String get workoutSummary => '训练总结';

  @override
  String get workoutDefaultDay => '默认训练日';

  @override
  String get workoutElapsed => '用时';

  @override
  String get workoutExercise => '动作';

  @override
  String get workoutCurrentExercise => '当前动作';

  @override
  String get workoutRestSeconds => '休息时间 s';

  @override
  String get workoutRest => '休息时间';

  @override
  String get workoutWeight => '重量';

  @override
  String get workoutUnitKg => 'kg';

  @override
  String get workoutUnitSeconds => 's';

  @override
  String get workoutSaveSet => '保存本组并继续';

  @override
  String get workoutUndoSet => '撤销当前组记录';

  @override
  String get workoutRestBetween => '组间休息';

  @override
  String get workoutNextSet => '进入下一组';

  @override
  String get workoutSkipRest => '跳过休息，进入下一组';

  @override
  String get workoutComplete => '训练完成';

  @override
  String get workoutFinishSave => '结束并保存训练';

  @override
  String get workoutOptional => '可空';

  @override
  String get workoutNote => '备注';

  @override
  String get workoutActionNote => '动作备注';

  @override
  String get workoutSpontaneousNote => '即兴备注';

  @override
  String get workoutSpontaneousNoteHint => '记录这一组的即时感受；留空则不写入训练记录';

  @override
  String get workoutTrainingNote => '训练备注';

  @override
  String workoutSavedBackup(String name) {
    return '训练已保存，并已自动备份：$name';
  }

  @override
  String workoutSavedBackupFailed(String error) {
    return '训练已保存，但自动备份失败：$error';
  }

  @override
  String get workoutSetUndone => '已撤销当前组记录';

  @override
  String get workoutFirstSet => '已经是第一组了';

  @override
  String get workoutLastSet => '已经是最后一组了';

  @override
  String workoutTimerStartFailed(String error) {
    return '训练计时启动失败：$error';
  }

  @override
  String get workoutNoActions => '这个训练计划还没有可执行动作。请先编辑计划并补充动作。';

  @override
  String get workoutNextSummary => '下一步：训练总结';

  @override
  String workoutNextSetLabel(String exercise, int set) {
    return '下一组：$exercise · 第 $set 组';
  }

  @override
  String get workoutUndoReturnLog => '撤销当前组，返回记录页';

  @override
  String workoutCompletedSummary(int exercises, int sets) {
    return '完成 $exercises 个动作 · $sets 组';
  }

  @override
  String get workoutUndoLastReturnLog => '撤销最后一组，返回记录页';

  @override
  String get workoutNoteHint => '例如：RIR 2；休息 120s；次数范围 6-8';

  @override
  String get homeTodayStatus => '今日状态';

  @override
  String homeMonthTitle(int year, int month) {
    return '$year年$month月';
  }

  @override
  String get homeWeekdays => '一,二,三,四,五,六,日';

  @override
  String homeDateTitle(int month, int day, String name) {
    return '$month月$day日 · $name';
  }

  @override
  String get homeNoWorkout => '暂无训练';

  @override
  String get homeNoWorkoutRecord => '当天还没有训练记录';

  @override
  String get homeRecorded => '已记录';

  @override
  String get homeIncomplete => '未完成';

  @override
  String get homeTotalVolume => '总训练量 kg';

  @override
  String get homeEffectiveSets => '有效组';

  @override
  String get homeMinutes => '分钟';

  @override
  String get homeEmptyRecordMessage => '当天还没有记录。完成训练后，这里会自动显示训练量、组数、时长和备注。';

  @override
  String get homeDefaultRecordName => '训练记录';

  @override
  String get homeDefaultIncompleteRecordName => '未完成训练';

  @override
  String get homeDefaultSavedNote => '当天训练已保存到本地数据库。';

  @override
  String get homeIncompleteWorkoutMarker => '未完成训练计划';

  @override
  String get moodGreat => '状态好';

  @override
  String get moodGood => '正好';

  @override
  String get moodMeh => '一般';

  @override
  String get moodTired => '累';

  @override
  String get moodSore => '不舒服';

  @override
  String get homeToday => '今天';

  @override
  String get homeRest => '休息';

  @override
  String get homeInProgress => '进行中';

  @override
  String get homeMetricSetsUnit => '组';

  @override
  String get homeMetricItemsUnit => '项';

  @override
  String get homeMetricMinutesUnit => '分钟';

  @override
  String homeDateMonthWeekday(int month, String weekday) {
    return '$month月 周$weekday';
  }

  @override
  String homeDateMonthDayWeekday(int month, int day, String weekday) {
    return '$month月$day日 周$weekday';
  }

  @override
  String homeMoodSemantics(String mood) {
    return '感受：$mood';
  }

  @override
  String get homeTrainedSemantics => '已训练';

  @override
  String get homeSelectedSemantics => '已选中';

  @override
  String get homeRecordUpdated => '训练记录已更新';

  @override
  String homeSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get homeDeleteSessionTitle => '删除本次训练记录？';

  @override
  String homeDeleteSessionMessage(String time, int count) {
    return '将删除 $time 的训练记录及其 $count 组数据。这个操作会进入服务器同步队列。';
  }

  @override
  String get homeSessionDeleted => '本次训练记录已删除';

  @override
  String homeDeleteFailed(String error) {
    return '删除失败：$error';
  }

  @override
  String homeWorkoutRecordTitle(int month, int day) {
    return '$month月$day日训练记录';
  }

  @override
  String get homeSaving => '保存中...';

  @override
  String get homeNoSetRecords => '当天还没有可查看的训练组记录。';

  @override
  String homeSetCount(int count) {
    return '$count 组';
  }

  @override
  String homeRecordCount(int count) {
    return '$count 组记录';
  }

  @override
  String homeStartedAt(String time) {
    return '$time 开始';
  }

  @override
  String get homeSets => '组数';

  @override
  String get homeReps => '次数';

  @override
  String get homeWeightKg => '重量 kg';

  @override
  String homeSetNote(String exercise, int setIndex, String note) {
    return '$exercise · 第 $setIndex 组\n$note';
  }

  @override
  String get homeDashboardSettings => '仪表盘设置';

  @override
  String get homeCalendar => '日历';

  @override
  String get commonDone => '完成';

  @override
  String get sharePosterCreate => '生成海报';

  @override
  String get sharePosterTitle => '生成海报';

  @override
  String get sharePosterSaveToPhotos => '保存到照片';

  @override
  String get sharePosterSaving => '正在保存';

  @override
  String get sharePosterSavedToPhotos => '已保存到照片';

  @override
  String sharePosterSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get sharePosterRenderFailed => '无法生成训练海报图片。';

  @override
  String sharePosterPhotoFailed(String error) {
    return '选择照片失败：$error';
  }

  @override
  String get sharePosterWorkoutName => '训练名称';

  @override
  String get sharePosterDate => '日期';

  @override
  String get sharePosterDuration => '总用时';

  @override
  String get sharePosterExerciseCount => '动作数';

  @override
  String get sharePosterSetCount => '总组数';

  @override
  String get sharePosterTotalVolume => '总容量';

  @override
  String get sharePosterNote => '训练备注';

  @override
  String get sharePosterBrand => '有思标识';

  @override
  String get sharePosterBrandPill => '有思';

  @override
  String get sharePosterExercisesUnit => '动作';

  @override
  String get sharePosterPickPhoto => '选择照片';

  @override
  String get sharePosterChangePhoto => '换一张';

  @override
  String get sharePosterSaveShort => '保存';

  @override
  String sharePosterDateLabel(int year, int month, int day, String weekday) {
    return '$year年$month月$day日 周$weekday';
  }

  @override
  String get sharePosterMoveTopLeft => '移到左上';

  @override
  String get sharePosterMoveTopRight => '移到右上';

  @override
  String get sharePosterMoveBottomLeft => '移到左下';

  @override
  String get sharePosterMoveBottomRight => '移到右下';

  @override
  String get sharePosterMoodHero => '心情';

  @override
  String get sharePosterStats => '数据';

  @override
  String get sharePosterFreeRecord => '自由';

  @override
  String get sharePosterBackSemantics => '关闭分享海报';

  @override
  String get sharePosterSaveSemantics => '保存到照片';

  @override
  String get sharePosterSavedSemantics => '已保存到照片';

  @override
  String get sharePosterSaveNeedPhoto => '请先选择背景照片';

  @override
  String sharePosterPosterIndex(String label, int index, int total) {
    return '$label海报（$index/$total）';
  }

  @override
  String get sharePosterKindDate => '日历';

  @override
  String get sharePosterKindMood => '心情';

  @override
  String get sharePosterKindPhoto => '照片';

  @override
  String get sharePosterHideElement => '从海报中隐藏';

  @override
  String sharePosterRestoreElement(String label) {
    return '放回$label';
  }

  @override
  String get sharePosterPrevPoster => '上一张海报';

  @override
  String get sharePosterNextPoster => '下一张海报';

  @override
  String get exerciseLibrary => '动作库';

  @override
  String get profileTitle => '我的';

  @override
  String get dataManagement => '数据管理';

  @override
  String get dataManagementDescription => '备份、Vault 与服务器同步';

  @override
  String get profileProcessingData => '正在处理数据...';

  @override
  String get profileAboutLinks => '官网、GitHub 仓库';

  @override
  String get profileAboutLinksUpdate => '官网、GitHub 仓库、检查更新';

  @override
  String profileNewVersion(String version) {
    return '发现新版本 $version';
  }

  @override
  String get profileVaultPathPending => '路径准备中';

  @override
  String get profileVaultNotExported => '尚未导出';

  @override
  String profileLastVaultExport(String date) {
    return '上次导出：$date';
  }

  @override
  String get profileExportVault => '导出 Vault';

  @override
  String get profileImportInbox => '导入 inbox';

  @override
  String get profileBackupDescription => '创建后可保存到文件 App 或其他位置';

  @override
  String get profileBackupPlaintextWarning => '备份文件包含训练数据，请妥善保存，不要公开分享。';

  @override
  String get profileBackupAndroidLocation =>
      '备份文件包含训练数据，请妥善保存。Android 可在 Documents/有思/backups 中查看。';

  @override
  String get profileBackupNotCreated => '尚未创建';

  @override
  String profileLastBackup(String date) {
    return '上次备份：$date';
  }

  @override
  String profileLatestBackup(String name) {
    return '最新备份：$name';
  }

  @override
  String get profileCreateExport => '创建并导出';

  @override
  String get profileCreateBackup => '创建备份';

  @override
  String get profileRestoreFromFile => '从文件恢复';

  @override
  String get profileExportBackup => '导出备份';

  @override
  String get profileRestoreFromICloud => '从 iCloud 恢复';

  @override
  String get profileCopyDiagnostics => '复制诊断';

  @override
  String get profileExportingVault => '正在导出 Vault';

  @override
  String get profileNotCreated => '未创建';

  @override
  String get profileAvailable => '已有';

  @override
  String get profileFile => '文件';

  @override
  String get profileReading => '读取中';

  @override
  String profilePendingCount(int count) {
    return '$count 条';
  }

  @override
  String get profileConfigured => '已配置';

  @override
  String get profileNotConfigured => '未配置';

  @override
  String get profileServerNotConfigured => '未配置服务器同步地址';

  @override
  String get profileServerConfiguredHint => '已配置服务器地址，建议先测试连接';

  @override
  String profileServerConnectionFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get profileNoServerSnapshot => '暂无服务器快照';

  @override
  String profileRecentSnapshot(String date) {
    return '最近快照：$date';
  }

  @override
  String get profileCheckingICloud => '正在检查 iCloud Drive 状态';

  @override
  String get profileICloudAvailable => 'iCloud Drive 可用。';

  @override
  String get profileICloudManualHint => '用于手动导出和恢复';

  @override
  String get profileICloudSignedOut => '当前设备未登录 iCloud，或 iCloud Drive 未启用。';

  @override
  String get profileICloudContainerUnavailable =>
      '当前设备没有可用的 iCloud 数据目录。请检查 iCloud Drive 与 App ID 配置。';

  @override
  String get profileICloudUnsupported => '当前平台不支持 iCloud Drive。';

  @override
  String get profileICloudUnknown => 'iCloud Drive 状态未知。';

  @override
  String get profileToggleDark => '切换到夜间模式';

  @override
  String get profileToggleLight => '切换到白天模式';

  @override
  String get profileServer => '服务器';

  @override
  String get profileCheckUpdates => '检查更新';

  @override
  String get profileCheckingUpdates => '正在检查...';

  @override
  String get profileUpToDate => '当前已是最新版本';

  @override
  String get profileUpdateFailed => '暂时无法检查更新';

  @override
  String get profileAndroidUpdate => '检查 Android APK 新版本';

  @override
  String profileNewVersionDownload(String version) {
    return '发现新版本 $version，去官网下载';
  }

  @override
  String get profileServerSettings => '服务器备份设置';

  @override
  String get profileServerAddress => 'Yours 备份服务器地址';

  @override
  String get profileApiKeyOptional => 'API 密钥（可选）';

  @override
  String get profileApiKeyHint => '留空则不发送 Authorization';

  @override
  String get profileClear => '清空';

  @override
  String get serverSync => '服务器同步';

  @override
  String get icloudDrive => 'iCloud Drive';

  @override
  String get backupPackage => '备份包';

  @override
  String get notCategorized => '未分类';

  @override
  String get noDescription => '暂无介绍';

  @override
  String get all => '全部';

  @override
  String get exerciseAdd => '添加动作';

  @override
  String get exerciseEdit => '编辑动作';

  @override
  String get exerciseSearchHint => '搜索动作，例如 卧推 / 深蹲 / 划船';

  @override
  String get exerciseEmpty => '本地动作库还没有动作。点击右上角「添加」先建立你的精选动作。';

  @override
  String get exerciseNoMatch => '没有找到匹配动作。可以尝试切换分类或清空搜索。';

  @override
  String get exerciseLocalSubtitle => '本地精选动作 · 离线可用';

  @override
  String get exerciseName => '名称';

  @override
  String get exerciseCategoryOne => '目标肌群';

  @override
  String get exerciseCategoryTwo => '所需器械';

  @override
  String get exerciseDescription => '介绍';

  @override
  String get exerciseSaveLocal => '保存到本地动作库';

  @override
  String get exerciseNotFilled => '未填写';

  @override
  String get profileOpenLinkFailed => '无法打开链接。';

  @override
  String profileRecentVaultExport(String name) {
    return '上次导出 Vault：$name';
  }

  @override
  String profileVaultExportSummary(int plans, int workouts, int exercises) {
    return 'Yours Vault 已导出：$plans 个计划、$workouts 份记录、$exercises 个动作。';
  }

  @override
  String profileVaultExportAndroidSummary(int plans, int workouts, int exercises) {
    return 'Yours Vault 已导出：$plans 个计划、$workouts 份记录、$exercises 个动作。公共 Documents 会在后台同步。';
  }

  @override
  String profileRecentVaultExportFailed(String error) {
    return '最近导出 Vault 失败：$error';
  }

  @override
  String profileVaultExportFailed(String error) {
    return 'Yours Vault 导出失败：$error';
  }

  @override
  String profileVaultImportSummary(int plans, int exercises, String skipped) {
    return '已从 inbox 导入 $plans 个计划、$exercises 个动作$skipped。';
  }

  @override
  String profileSkippedFiles(int count) {
    return '，跳过 $count 个文件';
  }

  @override
  String profileVaultImportFailed(String error) {
    return 'Yours Vault 导入失败：$error';
  }

  @override
  String profileVaultImportArchiveFailed(int count) {
    return '$count 个已导入文件未能归档，可能会再次显示';
  }

  @override
  String profileVaultImportNoFiles(String sources) {
    return '未在 $sources 找到可导入的 inbox 文件。';
  }

  @override
  String profileVaultImportSourcesUnavailable(String sources) {
    return '无法访问：$sources。';
  }

  @override
  String profileBackupCreated(String name) {
    return '备份包已创建：$name';
  }

  @override
  String get profileBackupShareTimedOut => '备份已创建；请确认所选位置已有文件。';

  @override
  String profileBackupFailed(String error) {
    return '备份失败：$error';
  }

  @override
  String profileRecentBackupExport(String name) {
    return '上次导出备份：$name';
  }

  @override
  String profileBackupExportedICloud(String name) {
    return '备份包已导出到 iCloud Drive：$name';
  }

  @override
  String profileRecentExportFailed(String error) {
    return '最近导出失败：$error';
  }

  @override
  String profileICloudExportFailed(String error) {
    return 'iCloud Drive 导出失败：$error';
  }

  @override
  String profilePickBackupFailed(String error) {
    return '选择备份包失败：$error';
  }

  @override
  String get profilePickBackupCancelled => '已取消选择备份包。';

  @override
  String get profileRestoreBackupTitle => '从备份包恢复？';

  @override
  String profileRestoreBackupMessage(String name) {
    return '将从 $name 恢复训练计划、训练记录和动作库。恢复前会自动创建安全快照。';
  }

  @override
  String profileRecentRestoreFailed(String error) {
    return '最近恢复失败：$error';
  }

  @override
  String profilePickICloudBackupFailed(String error) {
    return '选择 iCloud Drive 备份包失败：$error';
  }

  @override
  String get profilePickICloudBackupCancelled => '已取消选择 iCloud Drive 备份包。';

  @override
  String get profileRestoreICloudTitle => '从 iCloud Drive 恢复？';

  @override
  String get profileRestoringICloud => '正在从 iCloud Drive 恢复备份...';

  @override
  String get profileICloudRestoreComplete => 'iCloud Drive 恢复完成';

  @override
  String profileRecentICloudRestore(String name) {
    return '最近已从 iCloud Drive 恢复：$name';
  }

  @override
  String get profileServerAddressSaved => '服务器备份地址已保存。';

  @override
  String get profileServerAddressCleared => '已清空服务器备份地址。';

  @override
  String get profileConfigureServerFirst => '请先配置服务器备份地址。';

  @override
  String get profileConfigureServerSyncFirst => '请先配置服务器同步地址。';

  @override
  String profileServerSyncFailed(String error) {
    return '服务器同步失败：$error';
  }

  @override
  String get profileServerSyncComplete => '服务器同步完成。';

  @override
  String get profileServerAlreadyLatest => '已是最新，并刷新服务器快照。';

  @override
  String profileServerSyncSummary(int uploaded, int downloaded, int applied) {
    return '已上传 $uploaded 条变化，拉取 $downloaded 条服务器事件，应用 $applied 条。';
  }

  @override
  String get profileServerBackupFound => '发现服务器备份';

  @override
  String get profileServerBackupFoundMessage => '这台设备还没有本地训练数据。服务器上已有备份，是否恢复到本机？恢复前会自动创建本地安全快照。';

  @override
  String get profileRestoreToDevice => '恢复到本机';

  @override
  String get profileNormalSyncFailed => '普通同步失败';

  @override
  String profileNormalSyncFailedMessage(String error) {
    return '普通同步失败：$error\n\n可以尝试从服务器备份恢复本机。恢复前会自动创建本地安全快照。';
  }

  @override
  String get profileRestoreFromBackup => '从备份恢复';

  @override
  String profileServerAvailable(int version, int events) {
    return '服务器同步可用。';
  }

  @override
  String profileServerTestFailed(String error) {
    return '服务器连接测试失败：$error';
  }

  @override
  String get profileDiagnosticsCopied => '服务器同步诊断信息已复制。';

  @override
  String get profileDiagnosticsFallbackCopied => '诊断生成不完整，已复制基础错误信息。';

  @override
  String get profileRestoreComplete => '恢复完成';

  @override
  String profileRestoreSummary(int count, String snapshot) {
    return '已恢复 $count 个文件。\n安全快照：$snapshot\n\n页面数据已重新加载。';
  }

  @override
  String get profileAcknowledged => '知道了';

  @override
  String profileRestoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String get profileServerRestoreComplete => '服务器恢复完成';

  @override
  String profileServerSnapshotRestoreFailed(String error) {
    return '服务器快照恢复失败：$error';
  }

  @override
  String get profileDatabasePreparing => '数据库刚刚完成恢复，连接正在重新准备。请稍后重试。';

  @override
  String get profileServerReturnedHtml => '服务器返回了网页页面，请检查地址是否为 Yours 备份服务器。';

  @override
  String get profileTargetServer => '目标服务器';

  @override
  String get planRecordModeStandard => '标准记录';

  @override
  String get planRecordModeFree => '自由记录';

  @override
  String get workoutRecordMode => '记录方式';

  @override
  String get workoutReplaceExercise => '替换本次动作';

  @override
  String get workoutChooseExercise => '选择';

  @override
  String workoutExerciseReplaced(String from, String to) {
    return '已将「$from」替换为「$to」';
  }

  @override
  String get workoutCompleteFreeRecord => '完成本项';

  @override
  String get workoutUndoFreeRecord => '撤销本项记录';

  @override
  String get workoutActivityElapsed => '本项用时';

  @override
  String get workoutDurationSeconds => '持续时间 s';

  @override
  String get workoutSavedLocal => '训练已保存到本地。';

  @override
  String workoutCompletedMixedSummary(int exercises, int sets, int freeRecords) {
    return '完成 $exercises 个动作 · $sets 组 · $freeRecords 个自由项目';
  }

  @override
  String get homeFreeRecords => '自由项目';

  @override
  String homeSessionRecordCount(int sets, int freeRecords) {
    return '$sets 组 · $freeRecords 个自由项目';
  }

  @override
  String homeActivityRecordCount(int count) {
    return '$count 个活动记录';
  }

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsDescription => '外观、语言与关于有思';

  @override
  String get appearanceTitle => '外观';

  @override
  String get themeTitle => '主题';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get languageDescription => '选择有思使用的语言';

  @override
  String settingsCurrentValue(String value) {
    return '当前：$value';
  }

  @override
  String get errorBackupMissing => '备份包不存在。';

  @override
  String get errorBackupEmpty => '服务器返回的备份包为空。';

  @override
  String get errorInvalidBackup => '所选文件不是有效的有思备份包。';

  @override
  String get errorBackupManifestMissing => '备份包缺少 manifest.json，无法确认格式。';

  @override
  String get errorBackupDatabaseMissing => '备份包缺少必要数据库文件。';

  @override
  String get errorInvalidServerAddress => '服务器地址格式不正确，请使用 https://example.com 这样的格式。';

  @override
  String get errorServerTimeout => '网络超时。请检查服务器地址、HTTPS 和当前网络。';

  @override
  String get errorServerTls => 'HTTPS 握手失败。请检查服务器域名、证书和当前网络。';

  @override
  String get errorServerUnreachable => '无法连接服务器。请检查地址、端口、HTTPS 和反向代理配置。';

  @override
  String get errorServerInterrupted => '网络请求被中断。请检查服务器地址和当前网络。';

  @override
  String get errorInvalidServerResponse => '服务器返回格式不正确。请确认地址指向有思自托管同步服务。';

  @override
  String get errorInvalidServerEvents => '服务器事件接口返回格式不正确。';

  @override
  String get errorInvalidServerStatus => '服务器状态接口返回格式不正确。';

  @override
  String get errorNoServerBackup => '没有找到可恢复的备份包。';

  @override
  String errorServerOutdated(int current, int required) {
    return '自托管同步服务版本过旧。当前协议 v$current，需要 v$required。';
  }

  @override
  String errorUnappliedServerChanges(int count) {
    return '有 $count 条服务器变化暂时无法应用，建议从服务器备份恢复本机。';
  }

  @override
  String get errorWorkoutEmptySessionActionRequired => '请先添加动作';

  @override
  String get backupShareTitle => '导出有思备份包';

  @override
  String get backupShareSubject => '有思备份包';

  @override
  String get backupShareText => '这是有思备份包。你可以将它保存到 iCloud Drive、文件 App 或其他位置，需要时再从文件恢复。';

  @override
  String get exerciseExampleName => '例如：杠铃卧推';

  @override
  String get exerciseExampleCategory => '例如：胸部';

  @override
  String get exerciseExampleEquipment => '例如：杠铃';

  @override
  String get yoursVaultName => 'Yours Vault';

  @override
  String get workoutRestHint => '倒计时结束后会停在这里；滑动只浏览，不会写入或撤销记录。';

  @override
  String profileServerDetail(String backup, int events, int cursor) {
    return '$backup，事件 $events 条，游标 $cursor';
  }

  @override
  String get exerciseCopyAsCustom => '复制为自定义动作';

  @override
  String get exerciseCopyTitle => '复制内置动作';

  @override
  String get exerciseSaveCustomCopy => '保存为自定义动作';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyConsentTitle => '有思（Yours）隐私政策';

  @override
  String get privacyConsentMessage => '有思采用本地优先的数据策略。训练数据默认保存在你的设备上。';

  @override
  String get privacyPolicyUpdatedAt => '更新日期：2026-07-11';

  @override
  String get privacyPolicyDataTitle => '我们处理哪些信息';

  @override
  String get privacyPolicyDataBody =>
      '有思默认不要求注册账号，也不主动收集姓名、手机号、邮箱、定位或通讯录。\n\n你在应用中填写的训练计划、动作、训练记录、重量、次数、时长和备注，仅用于提供训练记录与统计功能。';

  @override
  String get privacyPolicyStorageTitle => '训练数据保存在哪里';

  @override
  String get privacyPolicyStorageBody =>
      '训练计划、动作、训练记录和应用设置默认保存在应用本地存储中。\n\n本机备份包同样保存在应用的本地目录中。你主动执行恢复时，可以通过系统文件选择器读取已有的有思备份包。';

  @override
  String get privacyPolicySyncTitle => '网络与同步';

  @override
  String get privacyPolicySyncBody =>
      '有思不提供或运营用于接收、存储训练数据的服务器，也不会将训练数据发送给有思。\n\n只有在你主动配置并使用自托管同步服务器时，应用才会通过网络向该服务器上传或下载训练数据、同步事件和备份快照。服务器地址、访问令牌及服务器中的数据由你或服务器管理者负责保管。';

  @override
  String get privacyPolicyPhotosTitle => '照片权限与分享海报';

  @override
  String get privacyPolicyPhotosBody => '只有在你主动保存训练分享海报时，有思才会请求系统照片写入权限。应用不会读取你的照片库，也不会在后台上传海报。';

  @override
  String get privacyPolicyBackupTitle => '数据备份与恢复';

  @override
  String get privacyPolicyBackupBody =>
      '备份文件可能包含训练计划、动作、记录和备注。恢复前，应用会在本地创建安全快照，以降低误操作造成的数据损失风险。请妥善保管备份文件和自托管服务器凭据。';

  @override
  String get privacyPolicyDeletionTitle => '数据删除';

  @override
  String get privacyPolicyDeletionBody =>
      '你可以通过以下方式删除有思中的数据：\n\n• 在应用内删除训练计划、训练记录或自定义动作。\n• 卸载有思应用，删除该应用保存在设备本地的数据。\n• 删除应用本地目录或其他位置中由你保管的备份文件。\n\n第三方位置中的备份，需要到对应位置删除。';

  @override
  String get privacyPolicyChildrenTitle => '儿童隐私';

  @override
  String get privacyPolicyChildrenBody => '未成年人请在监护人指导下使用训练功能。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三方服务';

  @override
  String get privacyPolicyThirdPartyBody =>
      'App Store、AppGallery、GitHub Releases、Cloudflare 等分发或托管平台会按照各自的隐私政策处理访问、下载或必要的服务日志。有思无法控制这些平台独立进行的处理。';

  @override
  String get privacyPolicyContactTitle => '联系我们';

  @override
  String get privacyPolicyContactBody => '如对本政策或个人信息处理有疑问，请发送邮件至 mail@yours-app.uk。';

  @override
  String get privacyPolicyUpdatesTitle => '政策更新';

  @override
  String get privacyPolicyUpdatesBody => '当功能或数据处理方式发生变化时，我们会更新本政策及更新日期。需要重新取得同意时，应用会再次展示隐私政策确认页。';

  @override
  String get privacyConsentAgree => '同意并继续';

  @override
  String get privacyConsentDecline => '不同意并退出';

  @override
  String get privacyInitializationFailed => '应用初始化失败，请重试。';

  @override
  String get commonRetry => '重试';

  @override
  String get workoutStatusDone => '已完成';

  @override
  String get workoutStatusCurrent => '该做这组';

  @override
  String get workoutStatusUpcoming => '还没轮到';

  @override
  String workoutActionProgress(int current, int total) {
    return '动作 $current/$total';
  }

  @override
  String workoutRestShort(String time) {
    return '组间 $time';
  }

  @override
  String workoutRestPlanned(String time) {
    return '组间休息 · 计划 $time';
  }

  @override
  String get workoutRestReadyHint => '休息中 · 准备好了也可以直接开始';

  @override
  String workoutRestOvertime(String time) {
    return '该练了 +$time';
  }

  @override
  String get workoutRestSkipShort => '跳过';

  @override
  String get workoutLessRest15 => '少休息 15 秒';

  @override
  String get workoutMoreRest15 => '多休息 15 秒';

  @override
  String get workoutRestSkipped => '已跳过休息';

  @override
  String get workoutRestDoneToast => '休息结束，该做下一组了';

  @override
  String workoutRestBubble(String time) {
    return '休息 $time';
  }

  @override
  String get workoutRestBubbleOver => '该练了';

  @override
  String workoutCompleteSetAction(int set) {
    return '完成第 $set 组';
  }

  @override
  String workoutUpdateSetAction(int set) {
    return '更新第 $set 组';
  }

  @override
  String workoutSetUpdated(int set) {
    return '第 $set 组已更新';
  }

  @override
  String get workoutSkipAheadAction => '先跳过前面，完成这组';

  @override
  String get workoutSkipAheadConfirm => '再点一次，确认跳过';

  @override
  String workoutSkipAheadWarning(String exercise, int set) {
    return '$exercise 第 $set 组还没做 · 点这里回去';
  }

  @override
  String workoutBackToExpected(String exercise, int set) {
    return '回到该做的：$exercise 第 $set 组';
  }

  @override
  String workoutSetOfTotal(int total) {
    return '/ $total 组';
  }

  @override
  String workoutScrubberTip(String exercise, int set) {
    return '$exercise · 第 $set 组';
  }

  @override
  String get workoutScrubberSemantic => '组别进度滑块';

  @override
  String get workoutEditRest => '调整组间休息';

  @override
  String get workoutEditNote => '编辑备注';

  @override
  String get workoutAddNote => '添加备注';

  @override
  String get workoutUnitReps => '次';

  @override
  String get profileCompanionPrefix => '有思陪你记录了';

  @override
  String get profileDaysUnit => '天';

  @override
  String profileSinceDate(String date) {
    return '从 $date 开始';
  }

  @override
  String get profileVolumeTitle => '训练量';

  @override
  String get profileRangeDay => '日';

  @override
  String get profileRangeWeek => '周';

  @override
  String get profileRangeMonth => '月';

  @override
  String get profileRangeYear => '年';

  @override
  String get navMainTabsLabel => '主导航';

  @override
  String get profileVolumeRangeLabel => '时间范围';

  @override
  String get profileSkillsTitle => '有思技能';

  @override
  String profileBackedUpAt(String time) {
    return '$time 已备份';
  }

  @override
  String get settingsAppearanceSystem => '系统';

  @override
  String aboutVersionLine(String version) {
    return '版本 $version · 开源 · 本地优先';
  }

  @override
  String get aboutOpenSourceLocal => '开源 · 本地优先';

  @override
  String get aboutWebsiteTitle => '官网';

  @override
  String get aboutGithubTitle => 'GitHub';

  @override
  String get aboutUpdateChecking => '检查中';

  @override
  String get aboutUpdateLatest => '已是最新';

  @override
  String aboutUpdateNewVersion(String version) {
    return '有新版本 $version';
  }

  @override
  String get aboutUpdateFailed => '检查失败';

  @override
  String get aboutLinkOpenFailed => '打不开';

  @override
  String get exerciseSearchOrCreateHint => '搜索或新建';

  @override
  String exerciseCreateInline(String name) {
    return '新建「$name」';
  }

  @override
  String get exerciseUncategorized => '未分类';

  @override
  String get exerciseHoldToDelete => '按住删除';

  @override
  String get exerciseDeleteDialogTitle => '删除动作';

  @override
  String exerciseDeleteDialogMessage(String name) {
    return '确定要删除「$name」吗？';
  }

  @override
  String get exerciseBodyPartHint => '部位';

  @override
  String get exerciseEquipmentHint => '器械';

  @override
  String get exerciseOptionalLabel => '可选';

  @override
  String get exerciseDescriptionPlaceholder => '简短说明，比如动作要点';

  @override
  String get exerciseNamePlaceholder => '动作名称';

  @override
  String get exerciseAddCustomChip => '其他';

  @override
  String get dataLastBackupLabel => '上次备份';

  @override
  String get dataNoBackupYet => '还没有备份';

  @override
  String get dataBackupAndShare => '备份并分享';

  @override
  String get dataCreateBackupOnly => '创建备份';

  @override
  String get dataSaveToICloud => '存到 iCloud';

  @override
  String dataICloudAt(String time) {
    return 'iCloud · $time';
  }

  @override
  String get dataICloudSignedOut => 'iCloud 未登录';

  @override
  String get dataICloudUnavailable => 'iCloud 不可用';

  @override
  String get dataBackupPlaintextNote => '备份文件没有加密，别公开分享。';

  @override
  String get dataBackupAndroidPlaintextNote => '备份文件没有加密，别公开分享。可在 Documents/有思/backups 中查看。';

  @override
  String get dataRestoreFromBackup => '从备份恢复';

  @override
  String dataVaultExportedAt(String time) {
    return '$time 导出';
  }

  @override
  String get dataVaultNotExported => '尚未导出';

  @override
  String get dataVaultExportBtn => '导出';

  @override
  String get dataVaultImportBtn => '导入 inbox';

  @override
  String get dataServerUnconfigured => '未设置';

  @override
  String get dataServerPendingCount => '条待同步';

  @override
  String get dataServerAllSynced => '全部已同步';

  @override
  String get dataServerSyncNow => '立即同步';

  @override
  String get dataServerSettingsTooltip => '服务器设置';

  @override
  String dataServerLatestSnapshot(String time) {
    return '最近快照 $time';
  }

  @override
  String get dataServerNoSnapshot => '服务器上还没有快照';

  @override
  String get restoreSourceTitle => '从哪里恢复';

  @override
  String get restoreSourceFile => '文件';

  @override
  String get restoreSourceFileSub => '选一个有思备份';

  @override
  String get restoreSourceICloud => 'iCloud Drive';

  @override
  String restoreSourceICloudRecent(String time) {
    return '最近一份 $time';
  }

  @override
  String get restoreSourceICloudPick => '选一个 iCloud 里的备份';

  @override
  String get restoreConfirmTitle => '恢复这一份？';

  @override
  String get restoreDefaultLabel => '有思备份';

  @override
  String get restoreServerSnapshotLabel => '服务器快照';

  @override
  String get restoreConfirmWarn => '本机现在的数据会被它替换。替换之前，会先自动另存一份。';

  @override
  String get restoreHoldAction => '按住恢复';

  @override
  String get restoreInProgress => '正在恢复…';

  @override
  String get restoreDoneTitle => '已恢复';

  @override
  String restoreDoneSafety(String name) {
    return '原来的数据另存为「$name」';
  }

  @override
  String get restoreDoneOk => '好';

  @override
  String get serverFieldUrl => '地址';

  @override
  String get serverFieldApiKey => 'API 密钥';

  @override
  String get serverFieldOptional => '可以不填';

  @override
  String get serverFieldApiKeyHint => '留空就不发送';

  @override
  String get serverTestBtn => '测试连接';

  @override
  String serverTestAvailable(int count) {
    return '可用 · $count 条记录';
  }

  @override
  String get serverTestFailed => '连不上';

  @override
  String get serverCopyDiagnostics => '复制诊断';

  @override
  String get serverCopied => '已复制';

  @override
  String get serverClearBtn => '清空';

  @override
  String get serverShowKeyTooltip => '显示密钥';

  @override
  String get serverHideKeyTooltip => '隐藏密钥';

  @override
  String get skillsTitle => '有思技能';

  @override
  String get skillsLead => '有思负责记，你的 AI 负责想。';

  @override
  String get skillsSec1Sub => '能做什么';

  @override
  String get skillsSec2Sub => '怎么用';

  @override
  String get skillsCap1Title => '制定计划';

  @override
  String get skillsCap1Desc => '把目标、时间和器械，变成一份能直接导入的训练计划。';

  @override
  String get skillsCap2Title => '调整计划';

  @override
  String get skillsCap2Desc => '改现有的计划，练过的记录一条不动。';

  @override
  String get skillsCap3Title => '扩展动作库';

  @override
  String get skillsCap3Desc => '计划里用到、库里没有的动作，顺手补上。';

  @override
  String get skillsCap4Title => '分析训练记录';

  @override
  String get skillsCap4Desc => '读你导出的记录，力量组和跑步、拉伸分开算。';

  @override
  String get skillsCap5Title => '排下一个周期';

  @override
  String get skillsCap5Desc => '照着你实际练过的样子，安排接下来几周。';

  @override
  String get skillsFineNote => '它只往 inbox/ 里放文件，导入前会先自己检查一遍。导不导入，由你在有思里决定。';

  @override
  String get skillsStep1Title => '安装';

  @override
  String get skillsStep1DescPrefix => '把 YoursVault 里的 ';

  @override
  String get skillsStep1DescSuffix => ' 放进你 AI 工具的技能目录。只需一次。';

  @override
  String get skillsStep1Action => '复制链接';

  @override
  String get skillsStep1Status => '链接已复制';

  @override
  String get skillsStep2Title => '导出';

  @override
  String get skillsStep2Desc => '把训练数据导出到 Vault。';

  @override
  String get skillsStep2Action => '导出';

  @override
  String skillsStep2Status(String when) {
    return '$when 导出';
  }

  @override
  String get skillsStep3Title => '告诉 AI';

  @override
  String get skillsStep3Desc => '把这句话发给它，后半句可以改。';

  @override
  String get skillsStep3Action => '复制';

  @override
  String get skillsStep3Status => '已复制';

  @override
  String get skillsStep4Title => '导入';

  @override
  String get skillsStep4Desc => 'AI 把文件放进 inbox/，回到有思导入。';

  @override
  String get skillsStep4Action => '导入';

  @override
  String get skillsPromptPrefix => '用 ';

  @override
  String get skillsPromptMiddle => ' 处理我的 Yours Vault。';

  @override
  String get skillsPromptEnd => '。';

  @override
  String get skillsPresetCycle => '排周期';

  @override
  String get skillsPresetLib => '补动作';

  @override
  String get skillsPresetBench => '看卧推';

  @override
  String get skillsPresetCycleText => '根据我最近 8 周的记录，安排下一个 4 周周期，每周练 4 天';

  @override
  String get skillsPresetLibText => '把我健身房能做的动作补进动作库：史密斯机、龙门架、哑铃到 30 kg';

  @override
  String get skillsPresetBenchText => '看看我近三个月的杠铃卧推是不是停滞了，下个月怎么调';

  @override
  String get skillsJustNow => '刚刚';

  @override
  String get aboutBrandTitle => '有思 Yours';
}
