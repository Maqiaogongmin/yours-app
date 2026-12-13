import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ja'), Locale('zh')];

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'有思'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get tabHome;

  /// No description provided for @tabPlan.
  ///
  /// In zh, this message translates to:
  /// **'训练计划'**
  String get tabPlan;

  /// No description provided for @tabExercises.
  ///
  /// In zh, this message translates to:
  /// **'动作库'**
  String get tabExercises;

  /// No description provided for @tabProfile.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get tabProfile;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get commonSave;

  /// No description provided for @commonAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get commonAdd;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复'**
  String get commonRestore;

  /// No description provided for @commonSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get commonSettings;

  /// No description provided for @commonTest.
  ///
  /// In zh, this message translates to:
  /// **'测试'**
  String get commonTest;

  /// No description provided for @commonSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get commonSyncNow;

  /// No description provided for @commonPendingSync.
  ///
  /// In zh, this message translates to:
  /// **'待同步'**
  String get commonPendingSync;

  /// No description provided for @commonSynced.
  ///
  /// In zh, this message translates to:
  /// **'已同步'**
  String get commonSynced;

  /// No description provided for @commonUnknownError.
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get commonUnknownError;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get languageSystem;

  /// No description provided for @languageChinese.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @aboutYours.
  ///
  /// In zh, this message translates to:
  /// **'关于有思（Yours）'**
  String get aboutYours;

  /// No description provided for @officialWebsite.
  ///
  /// In zh, this message translates to:
  /// **'官网'**
  String get officialWebsite;

  /// No description provided for @githubRepository.
  ///
  /// In zh, this message translates to:
  /// **'GitHub 仓库'**
  String get githubRepository;

  /// No description provided for @planTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练计划'**
  String get planTitle;

  /// No description provided for @planCreate.
  ///
  /// In zh, this message translates to:
  /// **'新建'**
  String get planCreate;

  /// No description provided for @planNewName.
  ///
  /// In zh, this message translates to:
  /// **'新训练计划'**
  String get planNewName;

  /// No description provided for @planActive.
  ///
  /// In zh, this message translates to:
  /// **'使用中'**
  String get planActive;

  /// No description provided for @planArchived.
  ///
  /// In zh, this message translates to:
  /// **'已归档'**
  String get planArchived;

  /// No description provided for @planArchive.
  ///
  /// In zh, this message translates to:
  /// **'归档'**
  String get planArchive;

  /// No description provided for @planRestoreActive.
  ///
  /// In zh, this message translates to:
  /// **'恢复使用'**
  String get planRestoreActive;

  /// No description provided for @planNoActive.
  ///
  /// In zh, this message translates to:
  /// **'还没有训练计划。'**
  String get planNoActive;

  /// No description provided for @planNoArchived.
  ///
  /// In zh, this message translates to:
  /// **'还没有已归档的训练计划。'**
  String get planNoArchived;

  /// No description provided for @planNone.
  ///
  /// In zh, this message translates to:
  /// **'暂无训练计划'**
  String get planNone;

  /// No description provided for @planCount.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 个计划 · 本地优先'**
  String planCount(int count);

  /// No description provided for @planSwipeHint.
  ///
  /// In zh, this message translates to:
  /// **'左滑计划可以进行编辑或删除'**
  String get planSwipeHint;

  /// No description provided for @planScheduleReady.
  ///
  /// In zh, this message translates to:
  /// **'已完成编排'**
  String get planScheduleReady;

  /// No description provided for @planScheduleIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'编排未完成'**
  String get planScheduleIncomplete;

  /// No description provided for @planDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除训练计划'**
  String get planDeleteTitle;

  /// No description provided for @planDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除「{name}」吗？此操作会先在本地生效，并进入待同步队列。'**
  String planDeleteMessage(String name);

  /// No description provided for @planLocalSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'本地训练计划保存失败：{error}'**
  String planLocalSaveFailed(String error);

  /// No description provided for @planDaySelection.
  ///
  /// In zh, this message translates to:
  /// **'训练日选择'**
  String get planDaySelection;

  /// No description provided for @planSummary.
  ///
  /// In zh, this message translates to:
  /// **'{weeks} 周 · 每周 {days} 天'**
  String planSummary(int weeks, int days);

  /// No description provided for @planScheduledDays.
  ///
  /// In zh, this message translates to:
  /// **'{summary} · 已编排 {count} 个训练日'**
  String planScheduledDays(String summary, int count);

  /// No description provided for @planWeek.
  ///
  /// In zh, this message translates to:
  /// **'第 {week} 周'**
  String planWeek(int week);

  /// No description provided for @planMarkWeekComplete.
  ///
  /// In zh, this message translates to:
  /// **'标记为已完成'**
  String get planMarkWeekComplete;

  /// No description provided for @planUnmarkWeekComplete.
  ///
  /// In zh, this message translates to:
  /// **'取消完成标记'**
  String get planUnmarkWeekComplete;

  /// No description provided for @planNoActions.
  ///
  /// In zh, this message translates to:
  /// **'当天未安排动作，点击添加'**
  String get planNoActions;

  /// No description provided for @planRestoreArchivedTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复使用这份计划？'**
  String get planRestoreArchivedTitle;

  /// No description provided for @planRestoreArchivedMessage.
  ///
  /// In zh, this message translates to:
  /// **'已归档计划需要先恢复为使用中，才能开始训练。'**
  String get planRestoreArchivedMessage;

  /// No description provided for @planDatabaseInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'本地训练数据库初始化失败：{error}'**
  String planDatabaseInitFailed(String error);

  /// No description provided for @planEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑训练计划'**
  String get planEditTitle;

  /// No description provided for @planName.
  ///
  /// In zh, this message translates to:
  /// **'计划名称'**
  String get planName;

  /// No description provided for @planCycle.
  ///
  /// In zh, this message translates to:
  /// **'训练周期'**
  String get planCycle;

  /// No description provided for @planWeeksSuffix.
  ///
  /// In zh, this message translates to:
  /// **' 周  (1–12)'**
  String get planWeeksSuffix;

  /// No description provided for @planDaysPerWeek.
  ///
  /// In zh, this message translates to:
  /// **'每周训练日'**
  String get planDaysPerWeek;

  /// No description provided for @planDaysSuffix.
  ///
  /// In zh, this message translates to:
  /// **' 天  (1–7)'**
  String get planDaysSuffix;

  /// No description provided for @planArrangement.
  ///
  /// In zh, this message translates to:
  /// **'动作安排'**
  String get planArrangement;

  /// No description provided for @planDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'第 {week} 周 · D{day}'**
  String planDayTitle(int week, int day);

  /// No description provided for @planDayName.
  ///
  /// In zh, this message translates to:
  /// **'训练日名称'**
  String get planDayName;

  /// No description provided for @planAddExercise.
  ///
  /// In zh, this message translates to:
  /// **'添加动作'**
  String get planAddExercise;

  /// No description provided for @planActionList.
  ///
  /// In zh, this message translates to:
  /// **'动作列表 ({count})'**
  String planActionList(int count);

  /// No description provided for @planNoExerciseHint.
  ///
  /// In zh, this message translates to:
  /// **'还没有动作。点击「添加动作」从动作库选择。'**
  String get planNoExerciseHint;

  /// No description provided for @planRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get planRemove;

  /// No description provided for @planSetSuffix.
  ///
  /// In zh, this message translates to:
  /// **'组'**
  String get planSetSuffix;

  /// No description provided for @planRepSuffix.
  ///
  /// In zh, this message translates to:
  /// **'次'**
  String get planRepSuffix;

  /// No description provided for @planRest.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get planRest;

  /// No description provided for @planDuration.
  ///
  /// In zh, this message translates to:
  /// **'持续时间'**
  String get planDuration;

  /// No description provided for @planWeight.
  ///
  /// In zh, this message translates to:
  /// **'重量'**
  String get planWeight;

  /// No description provided for @planNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'备注：例如 RIR 2；次数范围 6-8；动作节奏慢下放'**
  String get planNoteHint;

  /// No description provided for @planAddFromLibrary.
  ///
  /// In zh, this message translates to:
  /// **'从动作库添加'**
  String get planAddFromLibrary;

  /// No description provided for @planSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count}'**
  String planSelectedCount(int count);

  /// No description provided for @planSearchLibrary.
  ///
  /// In zh, this message translates to:
  /// **'搜索本地动作库'**
  String get planSearchLibrary;

  /// No description provided for @planNoMatchingExercise.
  ///
  /// In zh, this message translates to:
  /// **'没有找到匹配动作。可以先到动作库页面添加。'**
  String get planNoMatchingExercise;

  /// No description provided for @planAdded.
  ///
  /// In zh, this message translates to:
  /// **'已添加'**
  String get planAdded;

  /// No description provided for @workoutEndTitle.
  ///
  /// In zh, this message translates to:
  /// **'结束训练？'**
  String get workoutEndTitle;

  /// No description provided for @workoutEndIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'已记录的训练数据会保留。你可以补充本次训练备注。'**
  String get workoutEndIncomplete;

  /// No description provided for @workoutEndEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前训练还没有保存任何组记录。确认后会直接关闭训练模式。'**
  String get workoutEndEmpty;

  /// No description provided for @workoutPostNote.
  ///
  /// In zh, this message translates to:
  /// **'练后备注'**
  String get workoutPostNote;

  /// No description provided for @workoutPostNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：肩部不适，放弃侧平举'**
  String get workoutPostNoteHint;

  /// No description provided for @workoutEnd.
  ///
  /// In zh, this message translates to:
  /// **'结束训练'**
  String get workoutEnd;

  /// No description provided for @workoutTimer.
  ///
  /// In zh, this message translates to:
  /// **'训练计时'**
  String get workoutTimer;

  /// No description provided for @workoutSummary.
  ///
  /// In zh, this message translates to:
  /// **'训练总结'**
  String get workoutSummary;

  /// No description provided for @workoutDefaultDay.
  ///
  /// In zh, this message translates to:
  /// **'默认训练日'**
  String get workoutDefaultDay;

  /// No description provided for @workoutElapsed.
  ///
  /// In zh, this message translates to:
  /// **'用时'**
  String get workoutElapsed;

  /// No description provided for @workoutExercise.
  ///
  /// In zh, this message translates to:
  /// **'动作'**
  String get workoutExercise;

  /// No description provided for @workoutCurrentExercise.
  ///
  /// In zh, this message translates to:
  /// **'当前动作'**
  String get workoutCurrentExercise;

  /// No description provided for @workoutRestSeconds.
  ///
  /// In zh, this message translates to:
  /// **'休息时间 s'**
  String get workoutRestSeconds;

  /// No description provided for @workoutRest.
  ///
  /// In zh, this message translates to:
  /// **'休息时间'**
  String get workoutRest;

  /// No description provided for @workoutWeight.
  ///
  /// In zh, this message translates to:
  /// **'重量'**
  String get workoutWeight;

  /// No description provided for @workoutUnitKg.
  ///
  /// In zh, this message translates to:
  /// **'kg'**
  String get workoutUnitKg;

  /// No description provided for @workoutUnitSeconds.
  ///
  /// In zh, this message translates to:
  /// **'s'**
  String get workoutUnitSeconds;

  /// No description provided for @workoutSaveSet.
  ///
  /// In zh, this message translates to:
  /// **'保存本组并继续'**
  String get workoutSaveSet;

  /// No description provided for @workoutUndoSet.
  ///
  /// In zh, this message translates to:
  /// **'撤销当前组记录'**
  String get workoutUndoSet;

  /// No description provided for @workoutRestBetween.
  ///
  /// In zh, this message translates to:
  /// **'组间休息'**
  String get workoutRestBetween;

  /// No description provided for @workoutNextSet.
  ///
  /// In zh, this message translates to:
  /// **'进入下一组'**
  String get workoutNextSet;

  /// No description provided for @workoutSkipRest.
  ///
  /// In zh, this message translates to:
  /// **'跳过休息，进入下一组'**
  String get workoutSkipRest;

  /// No description provided for @workoutComplete.
  ///
  /// In zh, this message translates to:
  /// **'训练完成'**
  String get workoutComplete;

  /// No description provided for @workoutFinishSave.
  ///
  /// In zh, this message translates to:
  /// **'结束并保存训练'**
  String get workoutFinishSave;

  /// No description provided for @workoutOptional.
  ///
  /// In zh, this message translates to:
  /// **'可空'**
  String get workoutOptional;

  /// No description provided for @workoutNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get workoutNote;

  /// No description provided for @workoutActionNote.
  ///
  /// In zh, this message translates to:
  /// **'动作备注'**
  String get workoutActionNote;

  /// No description provided for @workoutSpontaneousNote.
  ///
  /// In zh, this message translates to:
  /// **'即兴备注'**
  String get workoutSpontaneousNote;

  /// No description provided for @workoutSpontaneousNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'记录这一组的即时感受；留空则不写入训练记录'**
  String get workoutSpontaneousNoteHint;

  /// No description provided for @workoutTrainingNote.
  ///
  /// In zh, this message translates to:
  /// **'训练备注'**
  String get workoutTrainingNote;

  /// No description provided for @workoutSavedBackup.
  ///
  /// In zh, this message translates to:
  /// **'训练已保存，并已自动备份：{name}'**
  String workoutSavedBackup(String name);

  /// No description provided for @workoutSavedBackupFailed.
  ///
  /// In zh, this message translates to:
  /// **'训练已保存，但自动备份失败：{error}'**
  String workoutSavedBackupFailed(String error);

  /// No description provided for @workoutSetUndone.
  ///
  /// In zh, this message translates to:
  /// **'已撤销当前组记录'**
  String get workoutSetUndone;

  /// No description provided for @workoutFirstSet.
  ///
  /// In zh, this message translates to:
  /// **'已经是第一组了'**
  String get workoutFirstSet;

  /// No description provided for @workoutLastSet.
  ///
  /// In zh, this message translates to:
  /// **'已经是最后一组了'**
  String get workoutLastSet;

  /// No description provided for @workoutTimerStartFailed.
  ///
  /// In zh, this message translates to:
  /// **'训练计时启动失败：{error}'**
  String workoutTimerStartFailed(String error);

  /// No description provided for @workoutNoActions.
  ///
  /// In zh, this message translates to:
  /// **'这个训练计划还没有可执行动作。请先编辑计划并补充动作。'**
  String get workoutNoActions;

  /// No description provided for @workoutNextSummary.
  ///
  /// In zh, this message translates to:
  /// **'下一步：训练总结'**
  String get workoutNextSummary;

  /// No description provided for @workoutNextSetLabel.
  ///
  /// In zh, this message translates to:
  /// **'下一组：{exercise} · 第 {set} 组'**
  String workoutNextSetLabel(String exercise, int set);

  /// No description provided for @workoutUndoReturnLog.
  ///
  /// In zh, this message translates to:
  /// **'撤销当前组，返回记录页'**
  String get workoutUndoReturnLog;

  /// No description provided for @workoutCompletedSummary.
  ///
  /// In zh, this message translates to:
  /// **'完成 {exercises} 个动作 · {sets} 组'**
  String workoutCompletedSummary(int exercises, int sets);

  /// No description provided for @workoutUndoLastReturnLog.
  ///
  /// In zh, this message translates to:
  /// **'撤销最后一组，返回记录页'**
  String get workoutUndoLastReturnLog;

  /// No description provided for @workoutNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：RIR 2；休息 120s；次数范围 6-8'**
  String get workoutNoteHint;

  /// No description provided for @homeTodayStatus.
  ///
  /// In zh, this message translates to:
  /// **'今日状态'**
  String get homeTodayStatus;

  /// No description provided for @homeMonthTitle.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月'**
  String homeMonthTitle(int year, int month);

  /// No description provided for @homeWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'一,二,三,四,五,六,日'**
  String get homeWeekdays;

  /// No description provided for @homeDateTitle.
  ///
  /// In zh, this message translates to:
  /// **'{month}月{day}日 · {name}'**
  String homeDateTitle(int month, int day, String name);

  /// No description provided for @homeNoWorkout.
  ///
  /// In zh, this message translates to:
  /// **'暂无训练'**
  String get homeNoWorkout;

  /// No description provided for @homeNoWorkoutRecord.
  ///
  /// In zh, this message translates to:
  /// **'当天还没有训练记录'**
  String get homeNoWorkoutRecord;

  /// No description provided for @homeRecorded.
  ///
  /// In zh, this message translates to:
  /// **'已记录'**
  String get homeRecorded;

  /// No description provided for @homeIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'未完成'**
  String get homeIncomplete;

  /// No description provided for @homeTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'总训练量 kg'**
  String get homeTotalVolume;

  /// No description provided for @homeEffectiveSets.
  ///
  /// In zh, this message translates to:
  /// **'有效组'**
  String get homeEffectiveSets;

  /// No description provided for @homeMinutes.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get homeMinutes;

  /// No description provided for @homeEmptyRecordMessage.
  ///
  /// In zh, this message translates to:
  /// **'当天还没有记录。完成训练后，这里会自动显示训练量、组数、时长和备注。'**
  String get homeEmptyRecordMessage;

  /// No description provided for @homeDefaultRecordName.
  ///
  /// In zh, this message translates to:
  /// **'训练记录'**
  String get homeDefaultRecordName;

  /// No description provided for @homeDefaultIncompleteRecordName.
  ///
  /// In zh, this message translates to:
  /// **'未完成训练'**
  String get homeDefaultIncompleteRecordName;

  /// No description provided for @homeDefaultSavedNote.
  ///
  /// In zh, this message translates to:
  /// **'当天训练已保存到本地数据库。'**
  String get homeDefaultSavedNote;

  /// No description provided for @homeIncompleteWorkoutMarker.
  ///
  /// In zh, this message translates to:
  /// **'未完成训练计划'**
  String get homeIncompleteWorkoutMarker;

  /// No description provided for @moodGreat.
  ///
  /// In zh, this message translates to:
  /// **'状态好'**
  String get moodGreat;

  /// No description provided for @moodGood.
  ///
  /// In zh, this message translates to:
  /// **'正好'**
  String get moodGood;

  /// No description provided for @moodMeh.
  ///
  /// In zh, this message translates to:
  /// **'一般'**
  String get moodMeh;

  /// No description provided for @moodTired.
  ///
  /// In zh, this message translates to:
  /// **'累'**
  String get moodTired;

  /// No description provided for @moodSore.
  ///
  /// In zh, this message translates to:
  /// **'不舒服'**
  String get moodSore;

  /// No description provided for @homeToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get homeToday;

  /// No description provided for @homeRest.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get homeRest;

  /// No description provided for @homeInProgress.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get homeInProgress;

  /// No description provided for @homeMetricSetsUnit.
  ///
  /// In zh, this message translates to:
  /// **'组'**
  String get homeMetricSetsUnit;

  /// No description provided for @homeMetricItemsUnit.
  ///
  /// In zh, this message translates to:
  /// **'项'**
  String get homeMetricItemsUnit;

  /// No description provided for @homeMetricMinutesUnit.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get homeMetricMinutesUnit;

  /// No description provided for @homeDateMonthWeekday.
  ///
  /// In zh, this message translates to:
  /// **'{month}月 周{weekday}'**
  String homeDateMonthWeekday(int month, String weekday);

  /// No description provided for @homeDateMonthDayWeekday.
  ///
  /// In zh, this message translates to:
  /// **'{month}月{day}日 周{weekday}'**
  String homeDateMonthDayWeekday(int month, int day, String weekday);

  /// No description provided for @homeMoodSemantics.
  ///
  /// In zh, this message translates to:
  /// **'感受：{mood}'**
  String homeMoodSemantics(String mood);

  /// No description provided for @homeTrainedSemantics.
  ///
  /// In zh, this message translates to:
  /// **'已训练'**
  String get homeTrainedSemantics;

  /// No description provided for @homeSelectedSemantics.
  ///
  /// In zh, this message translates to:
  /// **'已选中'**
  String get homeSelectedSemantics;

  /// No description provided for @homeRecordUpdated.
  ///
  /// In zh, this message translates to:
  /// **'训练记录已更新'**
  String get homeRecordUpdated;

  /// No description provided for @homeSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String homeSaveFailed(String error);

  /// No description provided for @homeDeleteSessionTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除本次训练记录？'**
  String get homeDeleteSessionTitle;

  /// No description provided for @homeDeleteSessionMessage.
  ///
  /// In zh, this message translates to:
  /// **'将删除 {time} 的训练记录及其 {count} 组数据。这个操作会进入服务器同步队列。'**
  String homeDeleteSessionMessage(String time, int count);

  /// No description provided for @homeSessionDeleted.
  ///
  /// In zh, this message translates to:
  /// **'本次训练记录已删除'**
  String get homeSessionDeleted;

  /// No description provided for @homeDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败：{error}'**
  String homeDeleteFailed(String error);

  /// No description provided for @homeWorkoutRecordTitle.
  ///
  /// In zh, this message translates to:
  /// **'{month}月{day}日训练记录'**
  String homeWorkoutRecordTitle(int month, int day);

  /// No description provided for @homeSaving.
  ///
  /// In zh, this message translates to:
  /// **'保存中...'**
  String get homeSaving;

  /// No description provided for @homeNoSetRecords.
  ///
  /// In zh, this message translates to:
  /// **'当天还没有可查看的训练组记录。'**
  String get homeNoSetRecords;

  /// No description provided for @homeSetCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 组'**
  String homeSetCount(int count);

  /// No description provided for @homeRecordCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 组记录'**
  String homeRecordCount(int count);

  /// No description provided for @homeStartedAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 开始'**
  String homeStartedAt(String time);

  /// No description provided for @homeSets.
  ///
  /// In zh, this message translates to:
  /// **'组数'**
  String get homeSets;

  /// No description provided for @homeReps.
  ///
  /// In zh, this message translates to:
  /// **'次数'**
  String get homeReps;

  /// No description provided for @homeWeightKg.
  ///
  /// In zh, this message translates to:
  /// **'重量 kg'**
  String get homeWeightKg;

  /// No description provided for @homeSetNote.
  ///
  /// In zh, this message translates to:
  /// **'{exercise} · 第 {setIndex} 组\n{note}'**
  String homeSetNote(String exercise, int setIndex, String note);

  /// No description provided for @homeDashboardSettings.
  ///
  /// In zh, this message translates to:
  /// **'仪表盘设置'**
  String get homeDashboardSettings;

  /// No description provided for @homeCalendar.
  ///
  /// In zh, this message translates to:
  /// **'日历'**
  String get homeCalendar;

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @sharePosterCreate.
  ///
  /// In zh, this message translates to:
  /// **'生成海报'**
  String get sharePosterCreate;

  /// No description provided for @sharePosterTitle.
  ///
  /// In zh, this message translates to:
  /// **'生成海报'**
  String get sharePosterTitle;

  /// No description provided for @sharePosterSaveToPhotos.
  ///
  /// In zh, this message translates to:
  /// **'保存到照片'**
  String get sharePosterSaveToPhotos;

  /// No description provided for @sharePosterSaving.
  ///
  /// In zh, this message translates to:
  /// **'正在保存'**
  String get sharePosterSaving;

  /// No description provided for @sharePosterSavedToPhotos.
  ///
  /// In zh, this message translates to:
  /// **'已保存到照片'**
  String get sharePosterSavedToPhotos;

  /// No description provided for @sharePosterSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String sharePosterSaveFailed(String error);

  /// No description provided for @sharePosterRenderFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法生成训练海报图片。'**
  String get sharePosterRenderFailed;

  /// No description provided for @sharePosterPhotoFailed.
  ///
  /// In zh, this message translates to:
  /// **'选择照片失败：{error}'**
  String sharePosterPhotoFailed(String error);

  /// No description provided for @sharePosterWorkoutName.
  ///
  /// In zh, this message translates to:
  /// **'训练名称'**
  String get sharePosterWorkoutName;

  /// No description provided for @sharePosterDate.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get sharePosterDate;

  /// No description provided for @sharePosterDuration.
  ///
  /// In zh, this message translates to:
  /// **'总用时'**
  String get sharePosterDuration;

  /// No description provided for @sharePosterExerciseCount.
  ///
  /// In zh, this message translates to:
  /// **'动作数'**
  String get sharePosterExerciseCount;

  /// No description provided for @sharePosterSetCount.
  ///
  /// In zh, this message translates to:
  /// **'总组数'**
  String get sharePosterSetCount;

  /// No description provided for @sharePosterTotalVolume.
  ///
  /// In zh, this message translates to:
  /// **'总容量'**
  String get sharePosterTotalVolume;

  /// No description provided for @sharePosterNote.
  ///
  /// In zh, this message translates to:
  /// **'训练备注'**
  String get sharePosterNote;

  /// No description provided for @sharePosterBrand.
  ///
  /// In zh, this message translates to:
  /// **'有思标识'**
  String get sharePosterBrand;

  /// No description provided for @sharePosterBrandPill.
  ///
  /// In zh, this message translates to:
  /// **'有思'**
  String get sharePosterBrandPill;

  /// No description provided for @sharePosterExercisesUnit.
  ///
  /// In zh, this message translates to:
  /// **'动作'**
  String get sharePosterExercisesUnit;

  /// No description provided for @sharePosterPickPhoto.
  ///
  /// In zh, this message translates to:
  /// **'选择照片'**
  String get sharePosterPickPhoto;

  /// No description provided for @sharePosterChangePhoto.
  ///
  /// In zh, this message translates to:
  /// **'换一张'**
  String get sharePosterChangePhoto;

  /// No description provided for @sharePosterSaveShort.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get sharePosterSaveShort;

  /// No description provided for @sharePosterDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月{day}日 周{weekday}'**
  String sharePosterDateLabel(int year, int month, int day, String weekday);

  /// No description provided for @sharePosterMoveTopLeft.
  ///
  /// In zh, this message translates to:
  /// **'移到左上'**
  String get sharePosterMoveTopLeft;

  /// No description provided for @sharePosterMoveTopRight.
  ///
  /// In zh, this message translates to:
  /// **'移到右上'**
  String get sharePosterMoveTopRight;

  /// No description provided for @sharePosterMoveBottomLeft.
  ///
  /// In zh, this message translates to:
  /// **'移到左下'**
  String get sharePosterMoveBottomLeft;

  /// No description provided for @sharePosterMoveBottomRight.
  ///
  /// In zh, this message translates to:
  /// **'移到右下'**
  String get sharePosterMoveBottomRight;

  /// No description provided for @sharePosterMoodHero.
  ///
  /// In zh, this message translates to:
  /// **'心情'**
  String get sharePosterMoodHero;

  /// No description provided for @sharePosterStats.
  ///
  /// In zh, this message translates to:
  /// **'数据'**
  String get sharePosterStats;

  /// No description provided for @sharePosterFreeRecord.
  ///
  /// In zh, this message translates to:
  /// **'自由'**
  String get sharePosterFreeRecord;

  /// No description provided for @sharePosterBackSemantics.
  ///
  /// In zh, this message translates to:
  /// **'关闭分享海报'**
  String get sharePosterBackSemantics;

  /// No description provided for @sharePosterSaveSemantics.
  ///
  /// In zh, this message translates to:
  /// **'保存到照片'**
  String get sharePosterSaveSemantics;

  /// No description provided for @sharePosterSavedSemantics.
  ///
  /// In zh, this message translates to:
  /// **'已保存到照片'**
  String get sharePosterSavedSemantics;

  /// No description provided for @sharePosterSaveNeedPhoto.
  ///
  /// In zh, this message translates to:
  /// **'请先选择背景照片'**
  String get sharePosterSaveNeedPhoto;

  /// No description provided for @sharePosterPosterIndex.
  ///
  /// In zh, this message translates to:
  /// **'{label}海报（{index}/{total}）'**
  String sharePosterPosterIndex(String label, int index, int total);

  /// No description provided for @sharePosterKindDate.
  ///
  /// In zh, this message translates to:
  /// **'日历'**
  String get sharePosterKindDate;

  /// No description provided for @sharePosterKindMood.
  ///
  /// In zh, this message translates to:
  /// **'心情'**
  String get sharePosterKindMood;

  /// No description provided for @sharePosterKindPhoto.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get sharePosterKindPhoto;

  /// No description provided for @sharePosterHideElement.
  ///
  /// In zh, this message translates to:
  /// **'从海报中隐藏'**
  String get sharePosterHideElement;

  /// No description provided for @sharePosterRestoreElement.
  ///
  /// In zh, this message translates to:
  /// **'放回{label}'**
  String sharePosterRestoreElement(String label);

  /// No description provided for @sharePosterPrevPoster.
  ///
  /// In zh, this message translates to:
  /// **'上一张海报'**
  String get sharePosterPrevPoster;

  /// No description provided for @sharePosterNextPoster.
  ///
  /// In zh, this message translates to:
  /// **'下一张海报'**
  String get sharePosterNextPoster;

  /// No description provided for @exerciseLibrary.
  ///
  /// In zh, this message translates to:
  /// **'动作库'**
  String get exerciseLibrary;

  /// No description provided for @profileTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get profileTitle;

  /// No description provided for @dataManagement.
  ///
  /// In zh, this message translates to:
  /// **'数据管理'**
  String get dataManagement;

  /// No description provided for @dataManagementDescription.
  ///
  /// In zh, this message translates to:
  /// **'备份、Vault 与服务器同步'**
  String get dataManagementDescription;

  /// No description provided for @profileProcessingData.
  ///
  /// In zh, this message translates to:
  /// **'正在处理数据...'**
  String get profileProcessingData;

  /// No description provided for @profileAboutLinks.
  ///
  /// In zh, this message translates to:
  /// **'官网、GitHub 仓库'**
  String get profileAboutLinks;

  /// No description provided for @profileAboutLinksUpdate.
  ///
  /// In zh, this message translates to:
  /// **'官网、GitHub 仓库、检查更新'**
  String get profileAboutLinksUpdate;

  /// No description provided for @profileNewVersion.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 {version}'**
  String profileNewVersion(String version);

  /// No description provided for @profileVaultPathPending.
  ///
  /// In zh, this message translates to:
  /// **'路径准备中'**
  String get profileVaultPathPending;

  /// No description provided for @profileVaultNotExported.
  ///
  /// In zh, this message translates to:
  /// **'尚未导出'**
  String get profileVaultNotExported;

  /// No description provided for @profileLastVaultExport.
  ///
  /// In zh, this message translates to:
  /// **'上次导出：{date}'**
  String profileLastVaultExport(String date);

  /// No description provided for @profileExportVault.
  ///
  /// In zh, this message translates to:
  /// **'导出 Vault'**
  String get profileExportVault;

  /// No description provided for @profileImportInbox.
  ///
  /// In zh, this message translates to:
  /// **'导入 inbox'**
  String get profileImportInbox;

  /// No description provided for @profileBackupDescription.
  ///
  /// In zh, this message translates to:
  /// **'创建后可保存到文件 App 或其他位置'**
  String get profileBackupDescription;

  /// No description provided for @profileBackupPlaintextWarning.
  ///
  /// In zh, this message translates to:
  /// **'备份文件包含训练数据，请妥善保存，不要公开分享。'**
  String get profileBackupPlaintextWarning;

  /// No description provided for @profileBackupAndroidLocation.
  ///
  /// In zh, this message translates to:
  /// **'备份文件包含训练数据，请妥善保存。Android 可在 Documents/有思/backups 中查看。'**
  String get profileBackupAndroidLocation;

  /// No description provided for @profileBackupNotCreated.
  ///
  /// In zh, this message translates to:
  /// **'尚未创建'**
  String get profileBackupNotCreated;

  /// No description provided for @profileLastBackup.
  ///
  /// In zh, this message translates to:
  /// **'上次备份：{date}'**
  String profileLastBackup(String date);

  /// No description provided for @profileLatestBackup.
  ///
  /// In zh, this message translates to:
  /// **'最新备份：{name}'**
  String profileLatestBackup(String name);

  /// No description provided for @profileCreateExport.
  ///
  /// In zh, this message translates to:
  /// **'创建并导出'**
  String get profileCreateExport;

  /// No description provided for @profileCreateBackup.
  ///
  /// In zh, this message translates to:
  /// **'创建备份'**
  String get profileCreateBackup;

  /// No description provided for @profileRestoreFromFile.
  ///
  /// In zh, this message translates to:
  /// **'从文件恢复'**
  String get profileRestoreFromFile;

  /// No description provided for @profileExportBackup.
  ///
  /// In zh, this message translates to:
  /// **'导出备份'**
  String get profileExportBackup;

  /// No description provided for @profileRestoreFromICloud.
  ///
  /// In zh, this message translates to:
  /// **'从 iCloud 恢复'**
  String get profileRestoreFromICloud;

  /// No description provided for @profileCopyDiagnostics.
  ///
  /// In zh, this message translates to:
  /// **'复制诊断'**
  String get profileCopyDiagnostics;

  /// No description provided for @profileExportingVault.
  ///
  /// In zh, this message translates to:
  /// **'正在导出 Vault'**
  String get profileExportingVault;

  /// No description provided for @profileNotCreated.
  ///
  /// In zh, this message translates to:
  /// **'未创建'**
  String get profileNotCreated;

  /// No description provided for @profileAvailable.
  ///
  /// In zh, this message translates to:
  /// **'已有'**
  String get profileAvailable;

  /// No description provided for @profileFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get profileFile;

  /// No description provided for @profileReading.
  ///
  /// In zh, this message translates to:
  /// **'读取中'**
  String get profileReading;

  /// No description provided for @profilePendingCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String profilePendingCount(int count);

  /// No description provided for @profileConfigured.
  ///
  /// In zh, this message translates to:
  /// **'已配置'**
  String get profileConfigured;

  /// No description provided for @profileNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'未配置'**
  String get profileNotConfigured;

  /// No description provided for @profileServerNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'未配置服务器同步地址'**
  String get profileServerNotConfigured;

  /// No description provided for @profileServerConfiguredHint.
  ///
  /// In zh, this message translates to:
  /// **'已配置服务器地址，建议先测试连接'**
  String get profileServerConfiguredHint;

  /// No description provided for @profileServerConnectionFailed.
  ///
  /// In zh, this message translates to:
  /// **'连接失败：{error}'**
  String profileServerConnectionFailed(String error);

  /// No description provided for @profileNoServerSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'暂无服务器快照'**
  String get profileNoServerSnapshot;

  /// No description provided for @profileRecentSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'最近快照：{date}'**
  String profileRecentSnapshot(String date);

  /// No description provided for @profileCheckingICloud.
  ///
  /// In zh, this message translates to:
  /// **'正在检查 iCloud Drive 状态'**
  String get profileCheckingICloud;

  /// No description provided for @profileICloudAvailable.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive 可用。'**
  String get profileICloudAvailable;

  /// No description provided for @profileICloudManualHint.
  ///
  /// In zh, this message translates to:
  /// **'用于手动导出和恢复'**
  String get profileICloudManualHint;

  /// No description provided for @profileICloudSignedOut.
  ///
  /// In zh, this message translates to:
  /// **'当前设备未登录 iCloud，或 iCloud Drive 未启用。'**
  String get profileICloudSignedOut;

  /// No description provided for @profileICloudContainerUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前设备没有可用的 iCloud 数据目录。请检查 iCloud Drive 与 App ID 配置。'**
  String get profileICloudContainerUnavailable;

  /// No description provided for @profileICloudUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持 iCloud Drive。'**
  String get profileICloudUnsupported;

  /// No description provided for @profileICloudUnknown.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive 状态未知。'**
  String get profileICloudUnknown;

  /// No description provided for @profileToggleDark.
  ///
  /// In zh, this message translates to:
  /// **'切换到夜间模式'**
  String get profileToggleDark;

  /// No description provided for @profileToggleLight.
  ///
  /// In zh, this message translates to:
  /// **'切换到白天模式'**
  String get profileToggleLight;

  /// No description provided for @profileServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get profileServer;

  /// No description provided for @profileCheckUpdates.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get profileCheckUpdates;

  /// No description provided for @profileCheckingUpdates.
  ///
  /// In zh, this message translates to:
  /// **'正在检查...'**
  String get profileCheckingUpdates;

  /// No description provided for @profileUpToDate.
  ///
  /// In zh, this message translates to:
  /// **'当前已是最新版本'**
  String get profileUpToDate;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法检查更新'**
  String get profileUpdateFailed;

  /// No description provided for @profileAndroidUpdate.
  ///
  /// In zh, this message translates to:
  /// **'检查 Android APK 新版本'**
  String get profileAndroidUpdate;

  /// No description provided for @profileNewVersionDownload.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 {version}，去官网下载'**
  String profileNewVersionDownload(String version);

  /// No description provided for @profileServerSettings.
  ///
  /// In zh, this message translates to:
  /// **'服务器备份设置'**
  String get profileServerSettings;

  /// No description provided for @profileServerAddress.
  ///
  /// In zh, this message translates to:
  /// **'Yours 备份服务器地址'**
  String get profileServerAddress;

  /// No description provided for @profileApiKeyOptional.
  ///
  /// In zh, this message translates to:
  /// **'API 密钥（可选）'**
  String get profileApiKeyOptional;

  /// No description provided for @profileApiKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'留空则不发送 Authorization'**
  String get profileApiKeyHint;

  /// No description provided for @profileClear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get profileClear;

  /// No description provided for @serverSync.
  ///
  /// In zh, this message translates to:
  /// **'服务器同步'**
  String get serverSync;

  /// No description provided for @icloudDrive.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive'**
  String get icloudDrive;

  /// No description provided for @backupPackage.
  ///
  /// In zh, this message translates to:
  /// **'备份包'**
  String get backupPackage;

  /// No description provided for @notCategorized.
  ///
  /// In zh, this message translates to:
  /// **'未分类'**
  String get notCategorized;

  /// No description provided for @noDescription.
  ///
  /// In zh, this message translates to:
  /// **'暂无介绍'**
  String get noDescription;

  /// No description provided for @all.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get all;

  /// No description provided for @exerciseAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加动作'**
  String get exerciseAdd;

  /// No description provided for @exerciseEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑动作'**
  String get exerciseEdit;

  /// No description provided for @exerciseSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索动作，例如 卧推 / 深蹲 / 划船'**
  String get exerciseSearchHint;

  /// No description provided for @exerciseEmpty.
  ///
  /// In zh, this message translates to:
  /// **'本地动作库还没有动作。点击右上角「添加」先建立你的精选动作。'**
  String get exerciseEmpty;

  /// No description provided for @exerciseNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'没有找到匹配动作。可以尝试切换分类或清空搜索。'**
  String get exerciseNoMatch;

  /// No description provided for @exerciseLocalSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'本地精选动作 · 离线可用'**
  String get exerciseLocalSubtitle;

  /// No description provided for @exerciseName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get exerciseName;

  /// No description provided for @exerciseCategoryOne.
  ///
  /// In zh, this message translates to:
  /// **'目标肌群'**
  String get exerciseCategoryOne;

  /// No description provided for @exerciseCategoryTwo.
  ///
  /// In zh, this message translates to:
  /// **'所需器械'**
  String get exerciseCategoryTwo;

  /// No description provided for @exerciseDescription.
  ///
  /// In zh, this message translates to:
  /// **'介绍'**
  String get exerciseDescription;

  /// No description provided for @exerciseSaveLocal.
  ///
  /// In zh, this message translates to:
  /// **'保存到本地动作库'**
  String get exerciseSaveLocal;

  /// No description provided for @exerciseNotFilled.
  ///
  /// In zh, this message translates to:
  /// **'未填写'**
  String get exerciseNotFilled;

  /// No description provided for @profileOpenLinkFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开链接。'**
  String get profileOpenLinkFailed;

  /// No description provided for @profileRecentVaultExport.
  ///
  /// In zh, this message translates to:
  /// **'上次导出 Vault：{name}'**
  String profileRecentVaultExport(String name);

  /// No description provided for @profileVaultExportSummary.
  ///
  /// In zh, this message translates to:
  /// **'Yours Vault 已导出：{plans} 个计划、{workouts} 份记录、{exercises} 个动作。'**
  String profileVaultExportSummary(int plans, int workouts, int exercises);

  /// No description provided for @profileVaultExportAndroidSummary.
  ///
  /// In zh, this message translates to:
  /// **'Yours Vault 已导出：{plans} 个计划、{workouts} 份记录、{exercises} 个动作。公共 Documents 会在后台同步。'**
  String profileVaultExportAndroidSummary(int plans, int workouts, int exercises);

  /// No description provided for @profileRecentVaultExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'最近导出 Vault 失败：{error}'**
  String profileRecentVaultExportFailed(String error);

  /// No description provided for @profileVaultExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'Yours Vault 导出失败：{error}'**
  String profileVaultExportFailed(String error);

  /// No description provided for @profileVaultImportSummary.
  ///
  /// In zh, this message translates to:
  /// **'已从 inbox 导入 {plans} 个计划、{exercises} 个动作{skipped}。'**
  String profileVaultImportSummary(int plans, int exercises, String skipped);

  /// No description provided for @profileSkippedFiles.
  ///
  /// In zh, this message translates to:
  /// **'，跳过 {count} 个文件'**
  String profileSkippedFiles(int count);

  /// No description provided for @profileVaultImportFailed.
  ///
  /// In zh, this message translates to:
  /// **'Yours Vault 导入失败：{error}'**
  String profileVaultImportFailed(String error);

  /// No description provided for @profileVaultImportArchiveFailed.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个已导入文件未能归档，可能会再次显示'**
  String profileVaultImportArchiveFailed(int count);

  /// No description provided for @profileVaultImportNoFiles.
  ///
  /// In zh, this message translates to:
  /// **'未在 {sources} 找到可导入的 inbox 文件。'**
  String profileVaultImportNoFiles(String sources);

  /// No description provided for @profileVaultImportSourcesUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'无法访问：{sources}。'**
  String profileVaultImportSourcesUnavailable(String sources);

  /// No description provided for @profileBackupCreated.
  ///
  /// In zh, this message translates to:
  /// **'备份包已创建：{name}'**
  String profileBackupCreated(String name);

  /// No description provided for @profileBackupShareTimedOut.
  ///
  /// In zh, this message translates to:
  /// **'备份已创建；请确认所选位置已有文件。'**
  String get profileBackupShareTimedOut;

  /// No description provided for @profileBackupFailed.
  ///
  /// In zh, this message translates to:
  /// **'备份失败：{error}'**
  String profileBackupFailed(String error);

  /// No description provided for @profileRecentBackupExport.
  ///
  /// In zh, this message translates to:
  /// **'上次导出备份：{name}'**
  String profileRecentBackupExport(String name);

  /// No description provided for @profileBackupExportedICloud.
  ///
  /// In zh, this message translates to:
  /// **'备份包已导出到 iCloud Drive：{name}'**
  String profileBackupExportedICloud(String name);

  /// No description provided for @profileRecentExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'最近导出失败：{error}'**
  String profileRecentExportFailed(String error);

  /// No description provided for @profileICloudExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive 导出失败：{error}'**
  String profileICloudExportFailed(String error);

  /// No description provided for @profilePickBackupFailed.
  ///
  /// In zh, this message translates to:
  /// **'选择备份包失败：{error}'**
  String profilePickBackupFailed(String error);

  /// No description provided for @profilePickBackupCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消选择备份包。'**
  String get profilePickBackupCancelled;

  /// No description provided for @profileRestoreBackupTitle.
  ///
  /// In zh, this message translates to:
  /// **'从备份包恢复？'**
  String get profileRestoreBackupTitle;

  /// No description provided for @profileRestoreBackupMessage.
  ///
  /// In zh, this message translates to:
  /// **'将从 {name} 恢复训练计划、训练记录和动作库。恢复前会自动创建安全快照。'**
  String profileRestoreBackupMessage(String name);

  /// No description provided for @profileRecentRestoreFailed.
  ///
  /// In zh, this message translates to:
  /// **'最近恢复失败：{error}'**
  String profileRecentRestoreFailed(String error);

  /// No description provided for @profilePickICloudBackupFailed.
  ///
  /// In zh, this message translates to:
  /// **'选择 iCloud Drive 备份包失败：{error}'**
  String profilePickICloudBackupFailed(String error);

  /// No description provided for @profilePickICloudBackupCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消选择 iCloud Drive 备份包。'**
  String get profilePickICloudBackupCancelled;

  /// No description provided for @profileRestoreICloudTitle.
  ///
  /// In zh, this message translates to:
  /// **'从 iCloud Drive 恢复？'**
  String get profileRestoreICloudTitle;

  /// No description provided for @profileRestoringICloud.
  ///
  /// In zh, this message translates to:
  /// **'正在从 iCloud Drive 恢复备份...'**
  String get profileRestoringICloud;

  /// No description provided for @profileICloudRestoreComplete.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive 恢复完成'**
  String get profileICloudRestoreComplete;

  /// No description provided for @profileRecentICloudRestore.
  ///
  /// In zh, this message translates to:
  /// **'最近已从 iCloud Drive 恢复：{name}'**
  String profileRecentICloudRestore(String name);

  /// No description provided for @profileServerAddressSaved.
  ///
  /// In zh, this message translates to:
  /// **'服务器备份地址已保存。'**
  String get profileServerAddressSaved;

  /// No description provided for @profileServerAddressCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清空服务器备份地址。'**
  String get profileServerAddressCleared;

  /// No description provided for @profileConfigureServerFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先配置服务器备份地址。'**
  String get profileConfigureServerFirst;

  /// No description provided for @profileConfigureServerSyncFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先配置服务器同步地址。'**
  String get profileConfigureServerSyncFirst;

  /// No description provided for @profileServerSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'服务器同步失败：{error}'**
  String profileServerSyncFailed(String error);

  /// No description provided for @profileServerSyncComplete.
  ///
  /// In zh, this message translates to:
  /// **'服务器同步完成。'**
  String get profileServerSyncComplete;

  /// No description provided for @profileServerAlreadyLatest.
  ///
  /// In zh, this message translates to:
  /// **'已是最新，并刷新服务器快照。'**
  String get profileServerAlreadyLatest;

  /// No description provided for @profileServerSyncSummary.
  ///
  /// In zh, this message translates to:
  /// **'已上传 {uploaded} 条变化，拉取 {downloaded} 条服务器事件，应用 {applied} 条。'**
  String profileServerSyncSummary(int uploaded, int downloaded, int applied);

  /// No description provided for @profileServerBackupFound.
  ///
  /// In zh, this message translates to:
  /// **'发现服务器备份'**
  String get profileServerBackupFound;

  /// No description provided for @profileServerBackupFoundMessage.
  ///
  /// In zh, this message translates to:
  /// **'这台设备还没有本地训练数据。服务器上已有备份，是否恢复到本机？恢复前会自动创建本地安全快照。'**
  String get profileServerBackupFoundMessage;

  /// No description provided for @profileRestoreToDevice.
  ///
  /// In zh, this message translates to:
  /// **'恢复到本机'**
  String get profileRestoreToDevice;

  /// No description provided for @profileNormalSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'普通同步失败'**
  String get profileNormalSyncFailed;

  /// No description provided for @profileNormalSyncFailedMessage.
  ///
  /// In zh, this message translates to:
  /// **'普通同步失败：{error}\n\n可以尝试从服务器备份恢复本机。恢复前会自动创建本地安全快照。'**
  String profileNormalSyncFailedMessage(String error);

  /// No description provided for @profileRestoreFromBackup.
  ///
  /// In zh, this message translates to:
  /// **'从备份恢复'**
  String get profileRestoreFromBackup;

  /// No description provided for @profileServerAvailable.
  ///
  /// In zh, this message translates to:
  /// **'服务器同步可用。'**
  String profileServerAvailable(int version, int events);

  /// No description provided for @profileServerTestFailed.
  ///
  /// In zh, this message translates to:
  /// **'服务器连接测试失败：{error}'**
  String profileServerTestFailed(String error);

  /// No description provided for @profileDiagnosticsCopied.
  ///
  /// In zh, this message translates to:
  /// **'服务器同步诊断信息已复制。'**
  String get profileDiagnosticsCopied;

  /// No description provided for @profileDiagnosticsFallbackCopied.
  ///
  /// In zh, this message translates to:
  /// **'诊断生成不完整，已复制基础错误信息。'**
  String get profileDiagnosticsFallbackCopied;

  /// No description provided for @profileRestoreComplete.
  ///
  /// In zh, this message translates to:
  /// **'恢复完成'**
  String get profileRestoreComplete;

  /// No description provided for @profileRestoreSummary.
  ///
  /// In zh, this message translates to:
  /// **'已恢复 {count} 个文件。\n安全快照：{snapshot}\n\n页面数据已重新加载。'**
  String profileRestoreSummary(int count, String snapshot);

  /// No description provided for @profileAcknowledged.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get profileAcknowledged;

  /// No description provided for @profileRestoreFailed.
  ///
  /// In zh, this message translates to:
  /// **'恢复失败：{error}'**
  String profileRestoreFailed(String error);

  /// No description provided for @profileServerRestoreComplete.
  ///
  /// In zh, this message translates to:
  /// **'服务器恢复完成'**
  String get profileServerRestoreComplete;

  /// No description provided for @profileServerSnapshotRestoreFailed.
  ///
  /// In zh, this message translates to:
  /// **'服务器快照恢复失败：{error}'**
  String profileServerSnapshotRestoreFailed(String error);

  /// No description provided for @profileDatabasePreparing.
  ///
  /// In zh, this message translates to:
  /// **'数据库刚刚完成恢复，连接正在重新准备。请稍后重试。'**
  String get profileDatabasePreparing;

  /// No description provided for @profileServerReturnedHtml.
  ///
  /// In zh, this message translates to:
  /// **'服务器返回了网页页面，请检查地址是否为 Yours 备份服务器。'**
  String get profileServerReturnedHtml;

  /// No description provided for @profileTargetServer.
  ///
  /// In zh, this message translates to:
  /// **'目标服务器'**
  String get profileTargetServer;

  /// No description provided for @planRecordModeStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准记录'**
  String get planRecordModeStandard;

  /// No description provided for @planRecordModeFree.
  ///
  /// In zh, this message translates to:
  /// **'自由记录'**
  String get planRecordModeFree;

  /// No description provided for @workoutRecordMode.
  ///
  /// In zh, this message translates to:
  /// **'记录方式'**
  String get workoutRecordMode;

  /// No description provided for @workoutReplaceExercise.
  ///
  /// In zh, this message translates to:
  /// **'替换本次动作'**
  String get workoutReplaceExercise;

  /// No description provided for @workoutChooseExercise.
  ///
  /// In zh, this message translates to:
  /// **'选择'**
  String get workoutChooseExercise;

  /// No description provided for @workoutExerciseReplaced.
  ///
  /// In zh, this message translates to:
  /// **'已将「{from}」替换为「{to}」'**
  String workoutExerciseReplaced(String from, String to);

  /// No description provided for @workoutCompleteFreeRecord.
  ///
  /// In zh, this message translates to:
  /// **'完成本项'**
  String get workoutCompleteFreeRecord;

  /// No description provided for @workoutUndoFreeRecord.
  ///
  /// In zh, this message translates to:
  /// **'撤销本项记录'**
  String get workoutUndoFreeRecord;

  /// No description provided for @workoutActivityElapsed.
  ///
  /// In zh, this message translates to:
  /// **'本项用时'**
  String get workoutActivityElapsed;

  /// No description provided for @workoutDurationSeconds.
  ///
  /// In zh, this message translates to:
  /// **'持续时间 s'**
  String get workoutDurationSeconds;

  /// No description provided for @workoutSavedLocal.
  ///
  /// In zh, this message translates to:
  /// **'训练已保存到本地。'**
  String get workoutSavedLocal;

  /// No description provided for @workoutCompletedMixedSummary.
  ///
  /// In zh, this message translates to:
  /// **'完成 {exercises} 个动作 · {sets} 组 · {freeRecords} 个自由项目'**
  String workoutCompletedMixedSummary(int exercises, int sets, int freeRecords);

  /// No description provided for @homeFreeRecords.
  ///
  /// In zh, this message translates to:
  /// **'自由项目'**
  String get homeFreeRecords;

  /// No description provided for @homeSessionRecordCount.
  ///
  /// In zh, this message translates to:
  /// **'{sets} 组 · {freeRecords} 个自由项目'**
  String homeSessionRecordCount(int sets, int freeRecords);

  /// No description provided for @homeActivityRecordCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个活动记录'**
  String homeActivityRecordCount(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsDescription.
  ///
  /// In zh, this message translates to:
  /// **'外观、语言与关于有思'**
  String get settingsDescription;

  /// No description provided for @appearanceTitle.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get appearanceTitle;

  /// No description provided for @themeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get themeDark;

  /// No description provided for @languageDescription.
  ///
  /// In zh, this message translates to:
  /// **'选择有思使用的语言'**
  String get languageDescription;

  /// No description provided for @settingsCurrentValue.
  ///
  /// In zh, this message translates to:
  /// **'当前：{value}'**
  String settingsCurrentValue(String value);

  /// No description provided for @errorBackupMissing.
  ///
  /// In zh, this message translates to:
  /// **'备份包不存在。'**
  String get errorBackupMissing;

  /// No description provided for @errorBackupEmpty.
  ///
  /// In zh, this message translates to:
  /// **'服务器返回的备份包为空。'**
  String get errorBackupEmpty;

  /// No description provided for @errorInvalidBackup.
  ///
  /// In zh, this message translates to:
  /// **'所选文件不是有效的有思备份包。'**
  String get errorInvalidBackup;

  /// No description provided for @errorBackupManifestMissing.
  ///
  /// In zh, this message translates to:
  /// **'备份包缺少 manifest.json，无法确认格式。'**
  String get errorBackupManifestMissing;

  /// No description provided for @errorBackupDatabaseMissing.
  ///
  /// In zh, this message translates to:
  /// **'备份包缺少必要数据库文件。'**
  String get errorBackupDatabaseMissing;

  /// No description provided for @errorInvalidServerAddress.
  ///
  /// In zh, this message translates to:
  /// **'服务器地址格式不正确，请使用 https://example.com 这样的格式。'**
  String get errorInvalidServerAddress;

  /// No description provided for @errorServerTimeout.
  ///
  /// In zh, this message translates to:
  /// **'网络超时。请检查服务器地址、HTTPS 和当前网络。'**
  String get errorServerTimeout;

  /// No description provided for @errorServerTls.
  ///
  /// In zh, this message translates to:
  /// **'HTTPS 握手失败。请检查服务器域名、证书和当前网络。'**
  String get errorServerTls;

  /// No description provided for @errorServerUnreachable.
  ///
  /// In zh, this message translates to:
  /// **'无法连接服务器。请检查地址、端口、HTTPS 和反向代理配置。'**
  String get errorServerUnreachable;

  /// No description provided for @errorServerInterrupted.
  ///
  /// In zh, this message translates to:
  /// **'网络请求被中断。请检查服务器地址和当前网络。'**
  String get errorServerInterrupted;

  /// No description provided for @errorInvalidServerResponse.
  ///
  /// In zh, this message translates to:
  /// **'服务器返回格式不正确。请确认地址指向有思自托管同步服务。'**
  String get errorInvalidServerResponse;

  /// No description provided for @errorInvalidServerEvents.
  ///
  /// In zh, this message translates to:
  /// **'服务器事件接口返回格式不正确。'**
  String get errorInvalidServerEvents;

  /// No description provided for @errorInvalidServerStatus.
  ///
  /// In zh, this message translates to:
  /// **'服务器状态接口返回格式不正确。'**
  String get errorInvalidServerStatus;

  /// No description provided for @errorNoServerBackup.
  ///
  /// In zh, this message translates to:
  /// **'没有找到可恢复的备份包。'**
  String get errorNoServerBackup;

  /// No description provided for @errorServerOutdated.
  ///
  /// In zh, this message translates to:
  /// **'自托管同步服务版本过旧。当前协议 v{current}，需要 v{required}。'**
  String errorServerOutdated(int current, int required);

  /// No description provided for @errorUnappliedServerChanges.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 条服务器变化暂时无法应用，建议从服务器备份恢复本机。'**
  String errorUnappliedServerChanges(int count);

  /// No description provided for @errorWorkoutEmptySessionActionRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先添加动作'**
  String get errorWorkoutEmptySessionActionRequired;

  /// No description provided for @backupShareTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出有思备份包'**
  String get backupShareTitle;

  /// No description provided for @backupShareSubject.
  ///
  /// In zh, this message translates to:
  /// **'有思备份包'**
  String get backupShareSubject;

  /// No description provided for @backupShareText.
  ///
  /// In zh, this message translates to:
  /// **'这是有思备份包。你可以将它保存到 iCloud Drive、文件 App 或其他位置，需要时再从文件恢复。'**
  String get backupShareText;

  /// No description provided for @exerciseExampleName.
  ///
  /// In zh, this message translates to:
  /// **'例如：杠铃卧推'**
  String get exerciseExampleName;

  /// No description provided for @exerciseExampleCategory.
  ///
  /// In zh, this message translates to:
  /// **'例如：胸部'**
  String get exerciseExampleCategory;

  /// No description provided for @exerciseExampleEquipment.
  ///
  /// In zh, this message translates to:
  /// **'例如：杠铃'**
  String get exerciseExampleEquipment;

  /// No description provided for @yoursVaultName.
  ///
  /// In zh, this message translates to:
  /// **'Yours Vault'**
  String get yoursVaultName;

  /// No description provided for @workoutRestHint.
  ///
  /// In zh, this message translates to:
  /// **'倒计时结束后会停在这里；滑动只浏览，不会写入或撤销记录。'**
  String get workoutRestHint;

  /// No description provided for @profileServerDetail.
  ///
  /// In zh, this message translates to:
  /// **'{backup}，事件 {events} 条，游标 {cursor}'**
  String profileServerDetail(String backup, int events, int cursor);

  /// No description provided for @exerciseCopyAsCustom.
  ///
  /// In zh, this message translates to:
  /// **'复制为自定义动作'**
  String get exerciseCopyAsCustom;

  /// No description provided for @exerciseCopyTitle.
  ///
  /// In zh, this message translates to:
  /// **'复制内置动作'**
  String get exerciseCopyTitle;

  /// No description provided for @exerciseSaveCustomCopy.
  ///
  /// In zh, this message translates to:
  /// **'保存为自定义动作'**
  String get exerciseSaveCustomCopy;

  /// No description provided for @privacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get privacyPolicy;

  /// No description provided for @privacyConsentTitle.
  ///
  /// In zh, this message translates to:
  /// **'有思（Yours）隐私政策'**
  String get privacyConsentTitle;

  /// No description provided for @privacyConsentMessage.
  ///
  /// In zh, this message translates to:
  /// **'有思采用本地优先的数据策略。训练数据默认保存在你的设备上。'**
  String get privacyConsentMessage;

  /// No description provided for @privacyPolicyUpdatedAt.
  ///
  /// In zh, this message translates to:
  /// **'更新日期：2026-07-11'**
  String get privacyPolicyUpdatedAt;

  /// No description provided for @privacyPolicyDataTitle.
  ///
  /// In zh, this message translates to:
  /// **'我们处理哪些信息'**
  String get privacyPolicyDataTitle;

  /// No description provided for @privacyPolicyDataBody.
  ///
  /// In zh, this message translates to:
  /// **'有思默认不要求注册账号，也不主动收集姓名、手机号、邮箱、定位或通讯录。\n\n你在应用中填写的训练计划、动作、训练记录、重量、次数、时长和备注，仅用于提供训练记录与统计功能。'**
  String get privacyPolicyDataBody;

  /// No description provided for @privacyPolicyStorageTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练数据保存在哪里'**
  String get privacyPolicyStorageTitle;

  /// No description provided for @privacyPolicyStorageBody.
  ///
  /// In zh, this message translates to:
  /// **'训练计划、动作、训练记录和应用设置默认保存在应用本地存储中。\n\n本机备份包同样保存在应用的本地目录中。你主动执行恢复时，可以通过系统文件选择器读取已有的有思备份包。'**
  String get privacyPolicyStorageBody;

  /// No description provided for @privacyPolicySyncTitle.
  ///
  /// In zh, this message translates to:
  /// **'网络与同步'**
  String get privacyPolicySyncTitle;

  /// No description provided for @privacyPolicySyncBody.
  ///
  /// In zh, this message translates to:
  /// **'有思不提供或运营用于接收、存储训练数据的服务器，也不会将训练数据发送给有思。\n\n只有在你主动配置并使用自托管同步服务器时，应用才会通过网络向该服务器上传或下载训练数据、同步事件和备份快照。服务器地址、访问令牌及服务器中的数据由你或服务器管理者负责保管。'**
  String get privacyPolicySyncBody;

  /// No description provided for @privacyPolicyPhotosTitle.
  ///
  /// In zh, this message translates to:
  /// **'照片权限与分享海报'**
  String get privacyPolicyPhotosTitle;

  /// No description provided for @privacyPolicyPhotosBody.
  ///
  /// In zh, this message translates to:
  /// **'只有在你主动保存训练分享海报时，有思才会请求系统照片写入权限。应用不会读取你的照片库，也不会在后台上传海报。'**
  String get privacyPolicyPhotosBody;

  /// No description provided for @privacyPolicyBackupTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据备份与恢复'**
  String get privacyPolicyBackupTitle;

  /// No description provided for @privacyPolicyBackupBody.
  ///
  /// In zh, this message translates to:
  /// **'备份文件可能包含训练计划、动作、记录和备注。恢复前，应用会在本地创建安全快照，以降低误操作造成的数据损失风险。请妥善保管备份文件和自托管服务器凭据。'**
  String get privacyPolicyBackupBody;

  /// No description provided for @privacyPolicyDeletionTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据删除'**
  String get privacyPolicyDeletionTitle;

  /// No description provided for @privacyPolicyDeletionBody.
  ///
  /// In zh, this message translates to:
  /// **'你可以通过以下方式删除有思中的数据：\n\n• 在应用内删除训练计划、训练记录或自定义动作。\n• 卸载有思应用，删除该应用保存在设备本地的数据。\n• 删除应用本地目录或其他位置中由你保管的备份文件。\n\n第三方位置中的备份，需要到对应位置删除。'**
  String get privacyPolicyDeletionBody;

  /// No description provided for @privacyPolicyChildrenTitle.
  ///
  /// In zh, this message translates to:
  /// **'儿童隐私'**
  String get privacyPolicyChildrenTitle;

  /// No description provided for @privacyPolicyChildrenBody.
  ///
  /// In zh, this message translates to:
  /// **'未成年人请在监护人指导下使用训练功能。'**
  String get privacyPolicyChildrenBody;

  /// No description provided for @privacyPolicyThirdPartyTitle.
  ///
  /// In zh, this message translates to:
  /// **'第三方服务'**
  String get privacyPolicyThirdPartyTitle;

  /// No description provided for @privacyPolicyThirdPartyBody.
  ///
  /// In zh, this message translates to:
  /// **'App Store、AppGallery、GitHub Releases、Cloudflare 等分发或托管平台会按照各自的隐私政策处理访问、下载或必要的服务日志。有思无法控制这些平台独立进行的处理。'**
  String get privacyPolicyThirdPartyBody;

  /// No description provided for @privacyPolicyContactTitle.
  ///
  /// In zh, this message translates to:
  /// **'联系我们'**
  String get privacyPolicyContactTitle;

  /// No description provided for @privacyPolicyContactBody.
  ///
  /// In zh, this message translates to:
  /// **'如对本政策或个人信息处理有疑问，请发送邮件至 mail@yours-app.uk。'**
  String get privacyPolicyContactBody;

  /// No description provided for @privacyPolicyUpdatesTitle.
  ///
  /// In zh, this message translates to:
  /// **'政策更新'**
  String get privacyPolicyUpdatesTitle;

  /// No description provided for @privacyPolicyUpdatesBody.
  ///
  /// In zh, this message translates to:
  /// **'当功能或数据处理方式发生变化时，我们会更新本政策及更新日期。需要重新取得同意时，应用会再次展示隐私政策确认页。'**
  String get privacyPolicyUpdatesBody;

  /// No description provided for @privacyConsentAgree.
  ///
  /// In zh, this message translates to:
  /// **'同意并继续'**
  String get privacyConsentAgree;

  /// No description provided for @privacyConsentDecline.
  ///
  /// In zh, this message translates to:
  /// **'不同意并退出'**
  String get privacyConsentDecline;

  /// No description provided for @privacyInitializationFailed.
  ///
  /// In zh, this message translates to:
  /// **'应用初始化失败，请重试。'**
  String get privacyInitializationFailed;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @workoutStatusDone.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get workoutStatusDone;

  /// No description provided for @workoutStatusCurrent.
  ///
  /// In zh, this message translates to:
  /// **'该做这组'**
  String get workoutStatusCurrent;

  /// No description provided for @workoutStatusUpcoming.
  ///
  /// In zh, this message translates to:
  /// **'还没轮到'**
  String get workoutStatusUpcoming;

  /// No description provided for @workoutActionProgress.
  ///
  /// In zh, this message translates to:
  /// **'动作 {current}/{total}'**
  String workoutActionProgress(int current, int total);

  /// No description provided for @workoutRestShort.
  ///
  /// In zh, this message translates to:
  /// **'组间 {time}'**
  String workoutRestShort(String time);

  /// No description provided for @workoutRestPlanned.
  ///
  /// In zh, this message translates to:
  /// **'组间休息 · 计划 {time}'**
  String workoutRestPlanned(String time);

  /// No description provided for @workoutRestReadyHint.
  ///
  /// In zh, this message translates to:
  /// **'休息中 · 准备好了也可以直接开始'**
  String get workoutRestReadyHint;

  /// No description provided for @workoutRestOvertime.
  ///
  /// In zh, this message translates to:
  /// **'该练了 +{time}'**
  String workoutRestOvertime(String time);

  /// No description provided for @workoutRestSkipShort.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get workoutRestSkipShort;

  /// No description provided for @workoutLessRest15.
  ///
  /// In zh, this message translates to:
  /// **'少休息 15 秒'**
  String get workoutLessRest15;

  /// No description provided for @workoutMoreRest15.
  ///
  /// In zh, this message translates to:
  /// **'多休息 15 秒'**
  String get workoutMoreRest15;

  /// No description provided for @workoutRestSkipped.
  ///
  /// In zh, this message translates to:
  /// **'已跳过休息'**
  String get workoutRestSkipped;

  /// No description provided for @workoutRestDoneToast.
  ///
  /// In zh, this message translates to:
  /// **'休息结束，该做下一组了'**
  String get workoutRestDoneToast;

  /// No description provided for @workoutRestBubble.
  ///
  /// In zh, this message translates to:
  /// **'休息 {time}'**
  String workoutRestBubble(String time);

  /// No description provided for @workoutRestBubbleOver.
  ///
  /// In zh, this message translates to:
  /// **'该练了'**
  String get workoutRestBubbleOver;

  /// No description provided for @workoutCompleteSetAction.
  ///
  /// In zh, this message translates to:
  /// **'完成第 {set} 组'**
  String workoutCompleteSetAction(int set);

  /// No description provided for @workoutUpdateSetAction.
  ///
  /// In zh, this message translates to:
  /// **'更新第 {set} 组'**
  String workoutUpdateSetAction(int set);

  /// No description provided for @workoutSetUpdated.
  ///
  /// In zh, this message translates to:
  /// **'第 {set} 组已更新'**
  String workoutSetUpdated(int set);

  /// No description provided for @workoutSkipAheadAction.
  ///
  /// In zh, this message translates to:
  /// **'先跳过前面，完成这组'**
  String get workoutSkipAheadAction;

  /// No description provided for @workoutSkipAheadConfirm.
  ///
  /// In zh, this message translates to:
  /// **'再点一次，确认跳过'**
  String get workoutSkipAheadConfirm;

  /// No description provided for @workoutSkipAheadWarning.
  ///
  /// In zh, this message translates to:
  /// **'{exercise} 第 {set} 组还没做 · 点这里回去'**
  String workoutSkipAheadWarning(String exercise, int set);

  /// No description provided for @workoutBackToExpected.
  ///
  /// In zh, this message translates to:
  /// **'回到该做的：{exercise} 第 {set} 组'**
  String workoutBackToExpected(String exercise, int set);

  /// No description provided for @workoutSetOfTotal.
  ///
  /// In zh, this message translates to:
  /// **'/ {total} 组'**
  String workoutSetOfTotal(int total);

  /// No description provided for @workoutScrubberTip.
  ///
  /// In zh, this message translates to:
  /// **'{exercise} · 第 {set} 组'**
  String workoutScrubberTip(String exercise, int set);

  /// No description provided for @workoutScrubberSemantic.
  ///
  /// In zh, this message translates to:
  /// **'组别进度滑块'**
  String get workoutScrubberSemantic;

  /// No description provided for @workoutEditRest.
  ///
  /// In zh, this message translates to:
  /// **'调整组间休息'**
  String get workoutEditRest;

  /// No description provided for @workoutEditNote.
  ///
  /// In zh, this message translates to:
  /// **'编辑备注'**
  String get workoutEditNote;

  /// No description provided for @workoutAddNote.
  ///
  /// In zh, this message translates to:
  /// **'添加备注'**
  String get workoutAddNote;

  /// No description provided for @workoutUnitReps.
  ///
  /// In zh, this message translates to:
  /// **'次'**
  String get workoutUnitReps;

  /// No description provided for @profileCompanionPrefix.
  ///
  /// In zh, this message translates to:
  /// **'有思陪你记录了'**
  String get profileCompanionPrefix;

  /// No description provided for @profileDaysUnit.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get profileDaysUnit;

  /// No description provided for @profileSinceDate.
  ///
  /// In zh, this message translates to:
  /// **'从 {date} 开始'**
  String profileSinceDate(String date);

  /// No description provided for @profileVolumeTitle.
  ///
  /// In zh, this message translates to:
  /// **'训练量'**
  String get profileVolumeTitle;

  /// No description provided for @profileRangeDay.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get profileRangeDay;

  /// No description provided for @profileRangeWeek.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get profileRangeWeek;

  /// No description provided for @profileRangeMonth.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get profileRangeMonth;

  /// No description provided for @profileRangeYear.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get profileRangeYear;

  /// No description provided for @navMainTabsLabel.
  ///
  /// In zh, this message translates to:
  /// **'主导航'**
  String get navMainTabsLabel;

  /// No description provided for @profileVolumeRangeLabel.
  ///
  /// In zh, this message translates to:
  /// **'时间范围'**
  String get profileVolumeRangeLabel;

  /// No description provided for @profileSkillsTitle.
  ///
  /// In zh, this message translates to:
  /// **'有思技能'**
  String get profileSkillsTitle;

  /// No description provided for @profileBackedUpAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 已备份'**
  String profileBackedUpAt(String time);

  /// No description provided for @settingsAppearanceSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统'**
  String get settingsAppearanceSystem;

  /// No description provided for @aboutVersionLine.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version} · 开源 · 本地优先'**
  String aboutVersionLine(String version);

  /// No description provided for @aboutOpenSourceLocal.
  ///
  /// In zh, this message translates to:
  /// **'开源 · 本地优先'**
  String get aboutOpenSourceLocal;

  /// No description provided for @aboutWebsiteTitle.
  ///
  /// In zh, this message translates to:
  /// **'官网'**
  String get aboutWebsiteTitle;

  /// No description provided for @aboutGithubTitle.
  ///
  /// In zh, this message translates to:
  /// **'GitHub'**
  String get aboutGithubTitle;

  /// No description provided for @aboutUpdateChecking.
  ///
  /// In zh, this message translates to:
  /// **'检查中'**
  String get aboutUpdateChecking;

  /// No description provided for @aboutUpdateLatest.
  ///
  /// In zh, this message translates to:
  /// **'已是最新'**
  String get aboutUpdateLatest;

  /// No description provided for @aboutUpdateNewVersion.
  ///
  /// In zh, this message translates to:
  /// **'有新版本 {version}'**
  String aboutUpdateNewVersion(String version);

  /// No description provided for @aboutUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'检查失败'**
  String get aboutUpdateFailed;

  /// No description provided for @aboutLinkOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'打不开'**
  String get aboutLinkOpenFailed;

  /// No description provided for @exerciseSearchOrCreateHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索或新建'**
  String get exerciseSearchOrCreateHint;

  /// No description provided for @exerciseCreateInline.
  ///
  /// In zh, this message translates to:
  /// **'新建「{name}」'**
  String exerciseCreateInline(String name);

  /// No description provided for @exerciseUncategorized.
  ///
  /// In zh, this message translates to:
  /// **'未分类'**
  String get exerciseUncategorized;

  /// No description provided for @exerciseHoldToDelete.
  ///
  /// In zh, this message translates to:
  /// **'按住删除'**
  String get exerciseHoldToDelete;

  /// No description provided for @exerciseDeleteDialogTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除动作'**
  String get exerciseDeleteDialogTitle;

  /// No description provided for @exerciseDeleteDialogMessage.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除「{name}」吗？'**
  String exerciseDeleteDialogMessage(String name);

  /// No description provided for @exerciseBodyPartHint.
  ///
  /// In zh, this message translates to:
  /// **'部位'**
  String get exerciseBodyPartHint;

  /// No description provided for @exerciseEquipmentHint.
  ///
  /// In zh, this message translates to:
  /// **'器械'**
  String get exerciseEquipmentHint;

  /// No description provided for @exerciseOptionalLabel.
  ///
  /// In zh, this message translates to:
  /// **'可选'**
  String get exerciseOptionalLabel;

  /// No description provided for @exerciseDescriptionPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'简短说明，比如动作要点'**
  String get exerciseDescriptionPlaceholder;

  /// No description provided for @exerciseNamePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'动作名称'**
  String get exerciseNamePlaceholder;

  /// No description provided for @exerciseAddCustomChip.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get exerciseAddCustomChip;

  /// No description provided for @dataLastBackupLabel.
  ///
  /// In zh, this message translates to:
  /// **'上次备份'**
  String get dataLastBackupLabel;

  /// No description provided for @dataNoBackupYet.
  ///
  /// In zh, this message translates to:
  /// **'还没有备份'**
  String get dataNoBackupYet;

  /// No description provided for @dataBackupAndShare.
  ///
  /// In zh, this message translates to:
  /// **'备份并分享'**
  String get dataBackupAndShare;

  /// No description provided for @dataCreateBackupOnly.
  ///
  /// In zh, this message translates to:
  /// **'创建备份'**
  String get dataCreateBackupOnly;

  /// No description provided for @dataSaveToICloud.
  ///
  /// In zh, this message translates to:
  /// **'存到 iCloud'**
  String get dataSaveToICloud;

  /// No description provided for @dataICloudAt.
  ///
  /// In zh, this message translates to:
  /// **'iCloud · {time}'**
  String dataICloudAt(String time);

  /// No description provided for @dataICloudSignedOut.
  ///
  /// In zh, this message translates to:
  /// **'iCloud 未登录'**
  String get dataICloudSignedOut;

  /// No description provided for @dataICloudUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'iCloud 不可用'**
  String get dataICloudUnavailable;

  /// No description provided for @dataBackupPlaintextNote.
  ///
  /// In zh, this message translates to:
  /// **'备份文件没有加密，别公开分享。'**
  String get dataBackupPlaintextNote;

  /// No description provided for @dataBackupAndroidPlaintextNote.
  ///
  /// In zh, this message translates to:
  /// **'备份文件没有加密，别公开分享。可在 Documents/有思/backups 中查看。'**
  String get dataBackupAndroidPlaintextNote;

  /// No description provided for @dataRestoreFromBackup.
  ///
  /// In zh, this message translates to:
  /// **'从备份恢复'**
  String get dataRestoreFromBackup;

  /// No description provided for @dataVaultExportedAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 导出'**
  String dataVaultExportedAt(String time);

  /// No description provided for @dataVaultNotExported.
  ///
  /// In zh, this message translates to:
  /// **'尚未导出'**
  String get dataVaultNotExported;

  /// No description provided for @dataVaultExportBtn.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get dataVaultExportBtn;

  /// No description provided for @dataVaultImportBtn.
  ///
  /// In zh, this message translates to:
  /// **'导入 inbox'**
  String get dataVaultImportBtn;

  /// No description provided for @dataServerUnconfigured.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get dataServerUnconfigured;

  /// No description provided for @dataServerPendingCount.
  ///
  /// In zh, this message translates to:
  /// **'条待同步'**
  String get dataServerPendingCount;

  /// No description provided for @dataServerAllSynced.
  ///
  /// In zh, this message translates to:
  /// **'全部已同步'**
  String get dataServerAllSynced;

  /// No description provided for @dataServerSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get dataServerSyncNow;

  /// No description provided for @dataServerSettingsTooltip.
  ///
  /// In zh, this message translates to:
  /// **'服务器设置'**
  String get dataServerSettingsTooltip;

  /// No description provided for @dataServerLatestSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'最近快照 {time}'**
  String dataServerLatestSnapshot(String time);

  /// No description provided for @dataServerNoSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'服务器上还没有快照'**
  String get dataServerNoSnapshot;

  /// No description provided for @restoreSourceTitle.
  ///
  /// In zh, this message translates to:
  /// **'从哪里恢复'**
  String get restoreSourceTitle;

  /// No description provided for @restoreSourceFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get restoreSourceFile;

  /// No description provided for @restoreSourceFileSub.
  ///
  /// In zh, this message translates to:
  /// **'选一个有思备份'**
  String get restoreSourceFileSub;

  /// No description provided for @restoreSourceICloud.
  ///
  /// In zh, this message translates to:
  /// **'iCloud Drive'**
  String get restoreSourceICloud;

  /// No description provided for @restoreSourceICloudRecent.
  ///
  /// In zh, this message translates to:
  /// **'最近一份 {time}'**
  String restoreSourceICloudRecent(String time);

  /// No description provided for @restoreSourceICloudPick.
  ///
  /// In zh, this message translates to:
  /// **'选一个 iCloud 里的备份'**
  String get restoreSourceICloudPick;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复这一份？'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreDefaultLabel.
  ///
  /// In zh, this message translates to:
  /// **'有思备份'**
  String get restoreDefaultLabel;

  /// No description provided for @restoreServerSnapshotLabel.
  ///
  /// In zh, this message translates to:
  /// **'服务器快照'**
  String get restoreServerSnapshotLabel;

  /// No description provided for @restoreConfirmWarn.
  ///
  /// In zh, this message translates to:
  /// **'本机现在的数据会被它替换。替换之前，会先自动另存一份。'**
  String get restoreConfirmWarn;

  /// No description provided for @restoreHoldAction.
  ///
  /// In zh, this message translates to:
  /// **'按住恢复'**
  String get restoreHoldAction;

  /// No description provided for @restoreInProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在恢复…'**
  String get restoreInProgress;

  /// No description provided for @restoreDoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'已恢复'**
  String get restoreDoneTitle;

  /// No description provided for @restoreDoneSafety.
  ///
  /// In zh, this message translates to:
  /// **'原来的数据另存为「{name}」'**
  String restoreDoneSafety(String name);

  /// No description provided for @restoreDoneOk.
  ///
  /// In zh, this message translates to:
  /// **'好'**
  String get restoreDoneOk;

  /// No description provided for @serverFieldUrl.
  ///
  /// In zh, this message translates to:
  /// **'地址'**
  String get serverFieldUrl;

  /// No description provided for @serverFieldApiKey.
  ///
  /// In zh, this message translates to:
  /// **'API 密钥'**
  String get serverFieldApiKey;

  /// No description provided for @serverFieldOptional.
  ///
  /// In zh, this message translates to:
  /// **'可以不填'**
  String get serverFieldOptional;

  /// No description provided for @serverFieldApiKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'留空就不发送'**
  String get serverFieldApiKeyHint;

  /// No description provided for @serverTestBtn.
  ///
  /// In zh, this message translates to:
  /// **'测试连接'**
  String get serverTestBtn;

  /// No description provided for @serverTestAvailable.
  ///
  /// In zh, this message translates to:
  /// **'可用 · {count} 条记录'**
  String serverTestAvailable(int count);

  /// No description provided for @serverTestFailed.
  ///
  /// In zh, this message translates to:
  /// **'连不上'**
  String get serverTestFailed;

  /// No description provided for @serverCopyDiagnostics.
  ///
  /// In zh, this message translates to:
  /// **'复制诊断'**
  String get serverCopyDiagnostics;

  /// No description provided for @serverCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get serverCopied;

  /// No description provided for @serverClearBtn.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get serverClearBtn;

  /// No description provided for @serverShowKeyTooltip.
  ///
  /// In zh, this message translates to:
  /// **'显示密钥'**
  String get serverShowKeyTooltip;

  /// No description provided for @serverHideKeyTooltip.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密钥'**
  String get serverHideKeyTooltip;

  /// No description provided for @skillsTitle.
  ///
  /// In zh, this message translates to:
  /// **'有思技能'**
  String get skillsTitle;

  /// No description provided for @skillsLead.
  ///
  /// In zh, this message translates to:
  /// **'有思负责记，你的 AI 负责想。'**
  String get skillsLead;

  /// No description provided for @skillsSec1Sub.
  ///
  /// In zh, this message translates to:
  /// **'能做什么'**
  String get skillsSec1Sub;

  /// No description provided for @skillsSec2Sub.
  ///
  /// In zh, this message translates to:
  /// **'怎么用'**
  String get skillsSec2Sub;

  /// No description provided for @skillsCap1Title.
  ///
  /// In zh, this message translates to:
  /// **'制定计划'**
  String get skillsCap1Title;

  /// No description provided for @skillsCap1Desc.
  ///
  /// In zh, this message translates to:
  /// **'把目标、时间和器械，变成一份能直接导入的训练计划。'**
  String get skillsCap1Desc;

  /// No description provided for @skillsCap2Title.
  ///
  /// In zh, this message translates to:
  /// **'调整计划'**
  String get skillsCap2Title;

  /// No description provided for @skillsCap2Desc.
  ///
  /// In zh, this message translates to:
  /// **'改现有的计划，练过的记录一条不动。'**
  String get skillsCap2Desc;

  /// No description provided for @skillsCap3Title.
  ///
  /// In zh, this message translates to:
  /// **'扩展动作库'**
  String get skillsCap3Title;

  /// No description provided for @skillsCap3Desc.
  ///
  /// In zh, this message translates to:
  /// **'计划里用到、库里没有的动作，顺手补上。'**
  String get skillsCap3Desc;

  /// No description provided for @skillsCap4Title.
  ///
  /// In zh, this message translates to:
  /// **'分析训练记录'**
  String get skillsCap4Title;

  /// No description provided for @skillsCap4Desc.
  ///
  /// In zh, this message translates to:
  /// **'读你导出的记录，力量组和跑步、拉伸分开算。'**
  String get skillsCap4Desc;

  /// No description provided for @skillsCap5Title.
  ///
  /// In zh, this message translates to:
  /// **'排下一个周期'**
  String get skillsCap5Title;

  /// No description provided for @skillsCap5Desc.
  ///
  /// In zh, this message translates to:
  /// **'照着你实际练过的样子，安排接下来几周。'**
  String get skillsCap5Desc;

  /// No description provided for @skillsFineNote.
  ///
  /// In zh, this message translates to:
  /// **'它只往 inbox/ 里放文件，导入前会先自己检查一遍。导不导入，由你在有思里决定。'**
  String get skillsFineNote;

  /// No description provided for @skillsStep1Title.
  ///
  /// In zh, this message translates to:
  /// **'安装'**
  String get skillsStep1Title;

  /// No description provided for @skillsStep1DescPrefix.
  ///
  /// In zh, this message translates to:
  /// **'把 YoursVault 里的 '**
  String get skillsStep1DescPrefix;

  /// No description provided for @skillsStep1DescSuffix.
  ///
  /// In zh, this message translates to:
  /// **' 放进你 AI 工具的技能目录。只需一次。'**
  String get skillsStep1DescSuffix;

  /// No description provided for @skillsStep1Action.
  ///
  /// In zh, this message translates to:
  /// **'复制链接'**
  String get skillsStep1Action;

  /// No description provided for @skillsStep1Status.
  ///
  /// In zh, this message translates to:
  /// **'链接已复制'**
  String get skillsStep1Status;

  /// No description provided for @skillsStep2Title.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get skillsStep2Title;

  /// No description provided for @skillsStep2Desc.
  ///
  /// In zh, this message translates to:
  /// **'把训练数据导出到 Vault。'**
  String get skillsStep2Desc;

  /// No description provided for @skillsStep2Action.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get skillsStep2Action;

  /// No description provided for @skillsStep2Status.
  ///
  /// In zh, this message translates to:
  /// **'{when} 导出'**
  String skillsStep2Status(String when);

  /// No description provided for @skillsStep3Title.
  ///
  /// In zh, this message translates to:
  /// **'告诉 AI'**
  String get skillsStep3Title;

  /// No description provided for @skillsStep3Desc.
  ///
  /// In zh, this message translates to:
  /// **'把这句话发给它，后半句可以改。'**
  String get skillsStep3Desc;

  /// No description provided for @skillsStep3Action.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get skillsStep3Action;

  /// No description provided for @skillsStep3Status.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get skillsStep3Status;

  /// No description provided for @skillsStep4Title.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get skillsStep4Title;

  /// No description provided for @skillsStep4Desc.
  ///
  /// In zh, this message translates to:
  /// **'AI 把文件放进 inbox/，回到有思导入。'**
  String get skillsStep4Desc;

  /// No description provided for @skillsStep4Action.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get skillsStep4Action;

  /// No description provided for @skillsPromptPrefix.
  ///
  /// In zh, this message translates to:
  /// **'用 '**
  String get skillsPromptPrefix;

  /// No description provided for @skillsPromptMiddle.
  ///
  /// In zh, this message translates to:
  /// **' 处理我的 Yours Vault。'**
  String get skillsPromptMiddle;

  /// No description provided for @skillsPromptEnd.
  ///
  /// In zh, this message translates to:
  /// **'。'**
  String get skillsPromptEnd;

  /// No description provided for @skillsPresetCycle.
  ///
  /// In zh, this message translates to:
  /// **'排周期'**
  String get skillsPresetCycle;

  /// No description provided for @skillsPresetLib.
  ///
  /// In zh, this message translates to:
  /// **'补动作'**
  String get skillsPresetLib;

  /// No description provided for @skillsPresetBench.
  ///
  /// In zh, this message translates to:
  /// **'看卧推'**
  String get skillsPresetBench;

  /// No description provided for @skillsPresetCycleText.
  ///
  /// In zh, this message translates to:
  /// **'根据我最近 8 周的记录，安排下一个 4 周周期，每周练 4 天'**
  String get skillsPresetCycleText;

  /// No description provided for @skillsPresetLibText.
  ///
  /// In zh, this message translates to:
  /// **'把我健身房能做的动作补进动作库：史密斯机、龙门架、哑铃到 30 kg'**
  String get skillsPresetLibText;

  /// No description provided for @skillsPresetBenchText.
  ///
  /// In zh, this message translates to:
  /// **'看看我近三个月的杠铃卧推是不是停滞了，下个月怎么调'**
  String get skillsPresetBenchText;

  /// No description provided for @skillsJustNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get skillsJustNow;

  /// No description provided for @aboutBrandTitle.
  ///
  /// In zh, this message translates to:
  /// **'有思 Yours'**
  String get aboutBrandTitle;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
