// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Yours';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPlan => 'Plans';

  @override
  String get tabExercises => 'Exercises';

  @override
  String get tabProfile => 'Profile';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonRestore => 'Restore';

  @override
  String get commonUnknownError => 'Unknown error';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get aboutYours => 'About Yours';

  @override
  String get planTitle => 'Training Plans';

  @override
  String get planCreate => 'New';

  @override
  String get planNewName => 'New Training Plan';

  @override
  String get planActive => 'Active';

  @override
  String get planArchived => 'Archived';

  @override
  String get planArchive => 'Archive';

  @override
  String get planRestoreActive => 'Restore';

  @override
  String get planNoActive => 'No training plans yet.';

  @override
  String get planNoArchived => 'No archived training plans.';

  @override
  String planCount(int count) {
    return '$count plans · Local first';
  }

  @override
  String get planDeleteTitle => 'Delete Training Plan';

  @override
  String planDeleteMessage(String name) {
    return 'Delete “$name”? This change takes effect locally first and will be added to the sync queue.';
  }

  @override
  String planLocalSaveFailed(String error) {
    return 'Could not save the local training plan: $error';
  }

  @override
  String get planDaySelection => 'Choose Training Day';

  @override
  String planSummary(int weeks, int days) {
    return '$weeks weeks · $days days per week';
  }

  @override
  String planScheduledDays(String summary, int count) {
    return '$summary · $count scheduled days';
  }

  @override
  String planWeek(int week) {
    return 'Week $week';
  }

  @override
  String get planMarkWeekComplete => 'Mark as complete';

  @override
  String get planUnmarkWeekComplete => 'Remove completion mark';

  @override
  String get planNoActions => 'No exercises scheduled. Tap to add.';

  @override
  String get planRestoreArchivedTitle => 'Restore this plan?';

  @override
  String get planRestoreArchivedMessage =>
      'An archived plan must be restored before you can start a workout.';

  @override
  String planDatabaseInitFailed(String error) {
    return 'Could not initialize the local training database: $error';
  }

  @override
  String get planEditTitle => 'Edit Training Plan';

  @override
  String get planName => 'Plan Name';

  @override
  String get planCycle => 'Training Cycle';

  @override
  String get planWeeksSuffix => ' weeks  (1–12)';

  @override
  String get planDaysPerWeek => 'Days per Week';

  @override
  String get planDaysSuffix => ' days  (1–7)';

  @override
  String get planArrangement => 'Exercise Schedule';

  @override
  String planDayTitle(int week, int day) {
    return 'Week $week · D$day';
  }

  @override
  String get planDayName => 'Training Day Name';

  @override
  String get planAddExercise => 'Add Exercise';

  @override
  String planActionList(int count) {
    return 'Exercises ($count)';
  }

  @override
  String get planNoExerciseHint => 'No exercises yet. Tap Add Exercise to choose from the library.';

  @override
  String get planRemove => 'Remove';

  @override
  String get planSetSuffix => 'sets';

  @override
  String get planRepSuffix => 'reps';

  @override
  String get planRest => 'Rest';

  @override
  String get planDuration => 'Duration';

  @override
  String get planWeight => 'Weight';

  @override
  String get planNoteHint => 'Note, such as RIR 2, 6–8 reps, or slow eccentric';

  @override
  String get planAddFromLibrary => 'Add from Exercise Library';

  @override
  String planSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get planSearchLibrary => 'Search local exercise library';

  @override
  String get planNoMatchingExercise =>
      'No matching exercises. Add one in the Exercise Library first.';

  @override
  String get planAdded => 'Added';

  @override
  String get workoutEndTitle => 'End workout?';

  @override
  String get workoutEndIncomplete =>
      'Saved workout data will be kept. You can add a note for this session.';

  @override
  String get workoutEndEmpty => 'No sets have been saved. Confirm to close workout mode.';

  @override
  String get workoutPostNote => 'Post-workout note';

  @override
  String get workoutPostNoteHint => 'For example: shoulder discomfort, skipped lateral raises';

  @override
  String get workoutEnd => 'End Workout';

  @override
  String get workoutTimer => 'Workout Timer';

  @override
  String get workoutSummary => 'Workout Summary';

  @override
  String get workoutElapsed => 'Time';

  @override
  String get workoutRestSeconds => 'Rest s';

  @override
  String get workoutRest => 'Rest';

  @override
  String get workoutWeight => 'Weight';

  @override
  String get workoutUnitKg => 'kg';

  @override
  String get workoutUnitSeconds => 's';

  @override
  String get workoutUndoSet => 'Undo Current Set';

  @override
  String get workoutComplete => 'Workout Complete';

  @override
  String get workoutFinishSave => 'End and Save Workout';

  @override
  String get workoutNote => 'Note';

  @override
  String get workoutTrainingNote => 'Workout Note';

  @override
  String workoutSavedBackup(String name) {
    return 'Workout saved and backed up automatically: $name';
  }

  @override
  String workoutSavedBackupFailed(String error) {
    return 'Workout saved, but automatic backup failed: $error';
  }

  @override
  String get workoutSetUndone => 'Current set record undone';

  @override
  String workoutTimerStartFailed(String error) {
    return 'Workout timer failed to start: $error';
  }

  @override
  String get workoutNoActions =>
      'This training plan has no exercises yet. Edit the plan and add exercises first.';

  @override
  String get workoutUndoLastReturnLog => 'Undo last set and return to logging';

  @override
  String homeMonthTitle(int year, int month) {
    return '$month/$year';
  }

  @override
  String get homeWeekdays => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get homeIncomplete => 'Incomplete';

  @override
  String get homeDefaultRecordName => 'Workout Record';

  @override
  String get homeDefaultIncompleteRecordName => 'Incomplete Workout';

  @override
  String get moodGreat => 'Great';

  @override
  String get moodGood => 'Good';

  @override
  String get moodMeh => 'Okay';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodSore => 'Sore';

  @override
  String get homeToday => 'Today';

  @override
  String get homeRest => 'Rest';

  @override
  String get homeInProgress => 'In progress';

  @override
  String get homeMetricSetsUnit => 'sets';

  @override
  String get homeMetricItemsUnit => 'items';

  @override
  String get homeMetricMinutesUnit => 'min';

  @override
  String homeDateMonthDayWeekday(int month, int day, String weekday) {
    return '$month/$day · $weekday';
  }

  @override
  String homeMoodSemantics(String mood) {
    return 'Mood: $mood';
  }

  @override
  String get homeTrainedSemantics => 'Trained';

  @override
  String get homeSelectedSemantics => 'Selected';

  @override
  String get homeRecordUpdated => 'Workout record updated';

  @override
  String homeSaveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get homeDeleteSessionTitle => 'Delete this workout record?';

  @override
  String homeDeleteSessionMessage(String time, int count) {
    return 'Delete the workout record at $time and its $count sets? This change will be added to the server sync queue.';
  }

  @override
  String get homeSessionDeleted => 'Workout record deleted';

  @override
  String homeDeleteFailed(String error) {
    return 'Could not delete: $error';
  }

  @override
  String homeWorkoutRecordTitle(int month, int day) {
    return 'Workout Records · $month/$day';
  }

  @override
  String get homeSaving => 'Saving...';

  @override
  String get homeNoSetRecords => 'No workout sets are available for this day.';

  @override
  String homeRecordCount(int count) {
    return '$count set records';
  }

  @override
  String homeStartedAt(String time) {
    return 'Started at $time';
  }

  @override
  String get homeSets => 'Sets';

  @override
  String get homeReps => 'Reps';

  @override
  String get homeWeightKg => 'Weight kg';

  @override
  String get homeDashboardSettings => 'Dashboard Settings';

  @override
  String get homeCalendar => 'Calendar';

  @override
  String get commonDone => 'Done';

  @override
  String get sharePosterCreate => 'Create Poster';

  @override
  String get sharePosterSaving => 'Saving';

  @override
  String sharePosterSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get sharePosterRenderFailed => 'Could not render the workout poster.';

  @override
  String sharePosterPhotoFailed(String error) {
    return 'Could not choose photo: $error';
  }

  @override
  String get sharePosterWorkoutName => 'Workout Name';

  @override
  String get sharePosterDate => 'Date';

  @override
  String get sharePosterDuration => 'Duration';

  @override
  String get sharePosterExerciseCount => 'Exercises';

  @override
  String get sharePosterSetCount => 'Sets';

  @override
  String get sharePosterTotalVolume => 'Volume';

  @override
  String get sharePosterNote => 'Training Note';

  @override
  String get sharePosterBrand => 'Yours Mark';

  @override
  String get sharePosterBrandPill => 'Yours';

  @override
  String get sharePosterExercisesUnit => 'ex';

  @override
  String get sharePosterChangePhoto => 'Change';

  @override
  String get sharePosterSaveShort => 'Save';

  @override
  String sharePosterDateLabel(int year, int month, int day, String weekday) {
    return '$weekday, $month/$day/$year';
  }

  @override
  String get sharePosterMoveTopLeft => 'Move to top-left';

  @override
  String get sharePosterMoveTopRight => 'Move to top-right';

  @override
  String get sharePosterMoveBottomLeft => 'Move to bottom-left';

  @override
  String get sharePosterMoveBottomRight => 'Move to bottom-right';

  @override
  String get sharePosterFreeRecord => 'Free';

  @override
  String get sharePosterBackSemantics => 'Close share poster';

  @override
  String get sharePosterSaveSemantics => 'Save to Photos';

  @override
  String get sharePosterSavedSemantics => 'Saved to Photos';

  @override
  String get sharePosterSaveNeedPhoto => 'Choose a photo first';

  @override
  String sharePosterPosterIndex(String label, int index, int total) {
    return '$label poster ($index of $total)';
  }

  @override
  String get sharePosterKindDate => 'Calendar';

  @override
  String get sharePosterKindMood => 'Mood';

  @override
  String get sharePosterKindPhoto => 'Photo';

  @override
  String get sharePosterHideElement => 'Hide element';

  @override
  String sharePosterRestoreElement(String label) {
    return 'Restore $label';
  }

  @override
  String get exerciseLibrary => 'Exercise Library';

  @override
  String get profileTitle => 'Profile';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get profileBackupPlaintextWarning =>
      'Backup files contain training data. Store them carefully and do not share them publicly.';

  @override
  String get profileICloudSignedOut =>
      'This device is not signed in to iCloud, or iCloud Drive is disabled.';

  @override
  String get profileICloudContainerUnavailable =>
      'No iCloud data directory is available. Check iCloud Drive and the App ID configuration.';

  @override
  String get profileICloudUnsupported => 'iCloud Drive is not supported on this platform.';

  @override
  String get profileICloudUnknown => 'iCloud Drive status is unknown.';

  @override
  String get profileCheckUpdates => 'Check for Updates';

  @override
  String get serverSync => 'Server Sync';

  @override
  String get notCategorized => 'Uncategorized';

  @override
  String get all => 'All';

  @override
  String get exerciseAdd => 'Add Exercise';

  @override
  String get exerciseEmpty =>
      'Your local exercise library is empty. Tap Add to create an exercise.';

  @override
  String get exerciseName => 'Name';

  @override
  String get exerciseDescription => 'Description';

  @override
  String profileVaultExportSummary(int plans, int workouts, int exercises) {
    return 'Yours Vault exported: $plans plans, $workouts workout records, $exercises exercises.';
  }

  @override
  String profileVaultExportAndroidSummary(int plans, int workouts, int exercises) {
    return 'Yours Vault exported: $plans plans, $workouts workout records, $exercises exercises. Public Documents will sync in the background.';
  }

  @override
  String profileVaultExportFailed(String error) {
    return 'Yours Vault export failed: $error';
  }

  @override
  String profileVaultImportSummary(int plans, int exercises, String skipped) {
    return 'Imported $plans plans and $exercises exercises from inbox$skipped.';
  }

  @override
  String profileSkippedFiles(int count) {
    return ', skipped $count files';
  }

  @override
  String profileVaultImportFailed(String error) {
    return 'Yours Vault import failed: $error';
  }

  @override
  String profileVaultImportArchiveFailed(int count) {
    return '$count imported files could not be archived and may appear again';
  }

  @override
  String profileVaultImportNoFiles(String sources) {
    return 'No importable inbox files were found in $sources.';
  }

  @override
  String profileVaultImportSourcesUnavailable(String sources) {
    return 'Unavailable: $sources.';
  }

  @override
  String profileBackupCreated(String name) {
    return 'Backup package created: $name';
  }

  @override
  String get profileBackupShareTimedOut =>
      'Backup created; please confirm the file exists in the selected location.';

  @override
  String profileBackupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String profileBackupExportedICloud(String name) {
    return 'Backup exported to iCloud Drive: $name';
  }

  @override
  String profileICloudExportFailed(String error) {
    return 'iCloud Drive export failed: $error';
  }

  @override
  String get profileServerAddressSaved => 'Server backup address saved.';

  @override
  String get profileServerAddressCleared => 'Server backup address cleared.';

  @override
  String get profileConfigureServerFirst => 'Configure the server backup address first.';

  @override
  String profileServerSyncFailed(String error) {
    return 'Server sync failed: $error';
  }

  @override
  String get profileServerSyncComplete => 'Server sync complete.';

  @override
  String get profileServerAlreadyLatest => 'Already up to date. Server snapshot refreshed.';

  @override
  String profileServerSyncSummary(int uploaded, int downloaded, int applied) {
    return 'Uploaded $uploaded changes, pulled $downloaded server events, and applied $applied events.';
  }

  @override
  String profileNormalSyncFailedMessage(String error) {
    return 'Normal sync failed: $error\n\nYou can try restoring this device from the server backup. Yours will create a local safety snapshot first.';
  }

  @override
  String get profileRestoreComplete => 'Restore complete';

  @override
  String get profileDatabasePreparing =>
      'The database was just restored and is preparing its connection. Try again shortly.';

  @override
  String get profileServerReturnedHtml =>
      'The server returned a web page. Check that the address points to the Yours backup server.';

  @override
  String get profileTargetServer => 'target server';

  @override
  String get planRecordModeStandard => 'Standard';

  @override
  String get planRecordModeFree => 'Free';

  @override
  String get workoutRecordMode => 'Record Mode';

  @override
  String get workoutReplaceExercise => 'Replace This Exercise';

  @override
  String get workoutChooseExercise => 'Choose';

  @override
  String workoutExerciseReplaced(String from, String to) {
    return 'Replaced $from with $to';
  }

  @override
  String get workoutCompleteFreeRecord => 'Complete Item';

  @override
  String get workoutUndoFreeRecord => 'Undo Item Record';

  @override
  String get workoutActivityElapsed => 'Item Time';

  @override
  String get workoutSavedLocal => 'Workout saved locally.';

  @override
  String workoutCompletedMixedSummary(int exercises, int sets, int freeRecords) {
    return 'Completed $exercises exercises · $sets sets · $freeRecords free items';
  }

  @override
  String homeActivityRecordCount(int count) {
    return '$count activity records';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get errorBackupMissing => 'The backup package does not exist.';

  @override
  String get errorBackupEmpty => 'The server returned an empty backup package.';

  @override
  String get errorInvalidBackup => 'The selected file is not a valid Yours backup package.';

  @override
  String get errorBackupManifestMissing =>
      'The backup package is missing manifest.json, so its format cannot be verified.';

  @override
  String get errorBackupDatabaseMissing => 'The backup package is missing required database files.';

  @override
  String get errorInvalidServerAddress =>
      'The server address is invalid. Use a format such as https://example.com.';

  @override
  String get errorServerTimeout =>
      'The network request timed out. Check the server address, HTTPS, and current network.';

  @override
  String get errorServerTls =>
      'The HTTPS handshake failed. Check the domain, certificate, and current network.';

  @override
  String get errorServerUnreachable =>
      'Could not connect to the server. Check the address, port, HTTPS, and reverse proxy.';

  @override
  String get errorServerInterrupted =>
      'The network request was interrupted. Check the server address and current network.';

  @override
  String get errorInvalidServerResponse =>
      'The server response is invalid. Confirm the address points to the Yours self-hosted sync service.';

  @override
  String get errorInvalidServerEvents => 'The server events response is invalid.';

  @override
  String get errorInvalidServerStatus => 'The server status response is invalid.';

  @override
  String get errorNoServerBackup => 'No restorable backup package was found.';

  @override
  String errorServerOutdated(int current, int required) {
    return 'The self-hosted sync service is outdated. Current protocol v$current; required v$required.';
  }

  @override
  String errorUnappliedServerChanges(int count) {
    return '$count server changes could not be applied. Restore this device from the server backup.';
  }

  @override
  String get errorWorkoutEmptySessionActionRequired => 'Add an exercise first';

  @override
  String get backupShareTitle => 'Export Yours Backup';

  @override
  String get backupShareSubject => 'Yours Backup';

  @override
  String get backupShareText =>
      'This is a Yours backup package. Save it to iCloud Drive, Files, or another location, then restore it from a file when needed.';

  @override
  String get yoursVaultName => 'Yours Vault';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyConsentTitle => 'Yours Privacy Policy';

  @override
  String get privacyConsentMessage =>
      'Yours uses a local-first data strategy. Workout data is stored on your device by default.';

  @override
  String get privacyPolicyUpdatedAt => 'Updated: July 11, 2026';

  @override
  String get privacyPolicyDataTitle => 'Information we process';

  @override
  String get privacyPolicyDataBody =>
      'Yours does not require an account by default and does not actively collect your name, phone number, email address, location, or contacts.\n\nWorkout plans, exercises, workout records, weights, repetitions, durations, and notes that you enter in the app are used only to provide workout logging and statistics.';

  @override
  String get privacyPolicyStorageTitle => 'Where workout data is stored';

  @override
  String get privacyPolicyStorageBody =>
      'Workout plans, exercises, workout records, and app settings are stored in the app\'s local storage by default.\n\nLocal backup packages are also stored in the app\'s local directory. When you choose to restore, the system file picker can read an existing Yours backup package.';

  @override
  String get privacyPolicySyncTitle => 'Network and sync';

  @override
  String get privacyPolicySyncBody =>
      'Yours does not provide or operate a server that receives or stores workout data, and it does not send workout data to Yours.\n\nOnly when you configure and use a self-hosted sync server will the app upload or download workout data, sync events, and backup snapshots to or from that server. You or the server administrator are responsible for safeguarding the server address, access token, and data on the server.';

  @override
  String get privacyPolicyPhotosTitle => 'Photo permission and share posters';

  @override
  String get privacyPolicyPhotosBody =>
      'Yours requests photo write permission only when you choose to save a workout share poster. The app does not read your photo library or upload posters in the background.';

  @override
  String get privacyPolicyBackupTitle => 'Backup and restore';

  @override
  String get privacyPolicyBackupBody =>
      'Backup files may contain workout plans, exercises, records, and notes. Before restoring, the app creates a local safety snapshot to reduce the risk of data loss from mistakes. Keep backup files and self-hosted server credentials secure.';

  @override
  String get privacyPolicyDeletionTitle => 'Deleting data';

  @override
  String get privacyPolicyDeletionBody =>
      'You can delete data from Yours in the following ways:\n\n• Delete workout plans, workout records, or custom exercises in the app.\n• Uninstall Yours to delete data stored by the app locally on the device.\n• Delete backup files that you keep in the app\'s local directory or elsewhere.\n\nBackups in third-party locations must be deleted from those locations.';

  @override
  String get privacyPolicyChildrenTitle => 'Children\'s privacy';

  @override
  String get privacyPolicyChildrenBody =>
      'Minors should use workout features with guidance from a parent or guardian.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Third-party services';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Distribution or hosting platforms such as the App Store, AppGallery, GitHub Releases, and Cloudflare process access, download, or necessary service logs under their own privacy policies. Yours does not control processing performed independently by these platforms.';

  @override
  String get privacyPolicyContactTitle => 'Contact us';

  @override
  String get privacyPolicyContactBody =>
      'For questions about this policy or personal information processing, email mail@yours-app.uk.';

  @override
  String get privacyPolicyUpdatesTitle => 'Policy updates';

  @override
  String get privacyPolicyUpdatesBody =>
      'When features or data processing change, we will update this policy and its update date. When renewed consent is required, the app will display the Privacy Policy confirmation again.';

  @override
  String get privacyConsentAgree => 'Agree and Continue';

  @override
  String get privacyConsentDecline => 'Decline and Exit';

  @override
  String get privacyInitializationFailed => 'The app could not initialize. Try again.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get workoutRestSkipShort => 'Skip';

  @override
  String get workoutLessRest15 => '15s less rest';

  @override
  String get workoutMoreRest15 => '15s more rest';

  @override
  String get workoutRestDoneToast => 'Rest complete — next set';

  @override
  String workoutRestBubble(String time) {
    return 'Rest $time';
  }

  @override
  String get workoutRestBubbleOver => 'Ready';

  @override
  String workoutCompleteSetAction(int set) {
    return 'Complete Set $set';
  }

  @override
  String workoutUpdateSetAction(int set) {
    return 'Update Set $set';
  }

  @override
  String workoutSetUpdated(int set) {
    return 'Set $set updated';
  }

  @override
  String workoutSetOfTotal(int total) {
    return '/ $total';
  }

  @override
  String workoutScrubberTip(String exercise, int set) {
    return '$exercise · Set $set';
  }

  @override
  String get workoutScrubberSemantic => 'Set progress scrubber';

  @override
  String get workoutEditRest => 'Edit rest time';

  @override
  String get workoutEditNote => 'Edit note';

  @override
  String get workoutAddNote => 'Add note';

  @override
  String get workoutUnitReps => 'reps';

  @override
  String get profileCompanionPrefix => 'Training with Yours';

  @override
  String get profileDaysUnit => 'days';

  @override
  String profileSinceDate(String date) {
    return 'Since $date';
  }

  @override
  String get profileVolumeTitle => 'Volume';

  @override
  String get profileRangeDay => 'Day';

  @override
  String get profileRangeWeek => 'Week';

  @override
  String get profileRangeMonth => 'Month';

  @override
  String get profileRangeYear => 'Year';

  @override
  String get navMainTabsLabel => 'Main navigation';

  @override
  String get profileVolumeRangeLabel => 'Time range';

  @override
  String get profileSkillsTitle => 'Yours Skills';

  @override
  String profileBackedUpAt(String time) {
    return 'Backed up $time';
  }

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String aboutVersionLine(String version) {
    return 'v$version · Open source · Local-first';
  }

  @override
  String get aboutOpenSourceLocal => 'Open source · Local-first';

  @override
  String get aboutWebsiteTitle => 'Website';

  @override
  String get aboutGithubTitle => 'GitHub';

  @override
  String get aboutUpdateChecking => 'Checking';

  @override
  String get aboutUpdateLatest => 'Up to date';

  @override
  String aboutUpdateNewVersion(String version) {
    return 'New v$version';
  }

  @override
  String get aboutUpdateFailed => 'Check failed';

  @override
  String get aboutLinkOpenFailed => 'Can\'t open';

  @override
  String get exerciseSearchOrCreateHint => 'Search or create';

  @override
  String exerciseCreateInline(String name) {
    return 'Create \"$name\"';
  }

  @override
  String get exerciseUncategorized => 'Uncategorized';

  @override
  String get exerciseHoldToDelete => 'Hold to delete';

  @override
  String get exerciseDeleteDialogTitle => 'Delete Exercise';

  @override
  String exerciseDeleteDialogMessage(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get exerciseBodyPartHint => 'Body part';

  @override
  String get exerciseEquipmentHint => 'Equipment';

  @override
  String get exerciseOptionalLabel => 'Optional';

  @override
  String get exerciseDescriptionPlaceholder => 'Short notes or form cues';

  @override
  String get exerciseNamePlaceholder => 'Exercise name';

  @override
  String get exerciseAddCustomChip => 'Other';

  @override
  String get dataLastBackupLabel => 'Last Backup';

  @override
  String get dataNoBackupYet => 'No backups yet';

  @override
  String get dataBackupAndShare => 'Backup & Share';

  @override
  String get dataCreateBackupOnly => 'Create Backup';

  @override
  String get dataSaveToICloud => 'Save to iCloud';

  @override
  String dataICloudAt(String time) {
    return 'iCloud · $time';
  }

  @override
  String get dataICloudSignedOut => 'iCloud signed out';

  @override
  String get dataICloudUnavailable => 'iCloud unavailable';

  @override
  String get dataBackupPlaintextNote => 'Backups aren\'t encrypted; don\'t share publicly.';

  @override
  String get dataBackupAndroidPlaintextNote =>
      'Backups aren\'t encrypted; don\'t share publicly. Saved under Documents/有思/backups.';

  @override
  String get dataRestoreFromBackup => 'Restore from Backup';

  @override
  String dataVaultExportedAt(String time) {
    return 'Exported $time';
  }

  @override
  String get dataVaultNotExported => 'Not exported';

  @override
  String get dataVaultExportBtn => 'Export';

  @override
  String get dataVaultImportBtn => 'Import inbox';

  @override
  String get dataServerUnconfigured => 'Not set';

  @override
  String get dataServerPendingCount => 'pending';

  @override
  String get dataServerAllSynced => 'All synced';

  @override
  String get dataServerSyncNow => 'Sync Now';

  @override
  String get dataServerSettingsTooltip => 'Server settings';

  @override
  String dataServerLatestSnapshot(String time) {
    return 'Latest snapshot $time';
  }

  @override
  String get dataServerNoSnapshot => 'No snapshot on server yet';

  @override
  String get restoreSourceTitle => 'Restore from';

  @override
  String get restoreSourceFile => 'File';

  @override
  String get restoreSourceFileSub => 'Pick a Yours backup';

  @override
  String get restoreSourceICloud => 'iCloud Drive';

  @override
  String restoreSourceICloudRecent(String time) {
    return 'Latest $time';
  }

  @override
  String get restoreSourceICloudPick => 'Pick a backup in iCloud';

  @override
  String get restoreConfirmTitle => 'Restore this backup?';

  @override
  String get restoreDefaultLabel => 'Yours Backup';

  @override
  String get restoreServerSnapshotLabel => 'Server Snapshot';

  @override
  String get restoreConfirmWarn =>
      'Current data on this device will be replaced. A safety backup will be saved first.';

  @override
  String get restoreHoldAction => 'Hold to Restore';

  @override
  String get restoreInProgress => 'Restoring…';

  @override
  String get restoreDoneTitle => 'Restored';

  @override
  String restoreDoneSafety(String name) {
    return 'Previous data saved as \"$name\"';
  }

  @override
  String get restoreDoneOk => 'Done';

  @override
  String get serverFieldUrl => 'Address';

  @override
  String get serverFieldApiKey => 'API Key';

  @override
  String get serverFieldOptional => 'Optional';

  @override
  String get serverFieldApiKeyHint => 'Leave blank to omit';

  @override
  String get serverTestBtn => 'Test Connection';

  @override
  String serverTestAvailable(int count) {
    return 'Available · $count events';
  }

  @override
  String get serverTestFailed => 'Can\'t connect';

  @override
  String get serverCopyDiagnostics => 'Copy Diagnostics';

  @override
  String get serverCopied => 'Copied';

  @override
  String get serverClearBtn => 'Clear';

  @override
  String get serverShowKeyTooltip => 'Show key';

  @override
  String get serverHideKeyTooltip => 'Hide key';

  @override
  String get skillsTitle => 'Yours Skills';

  @override
  String get skillsLead => 'Yours records. Your AI thinks.';

  @override
  String get skillsSec1Sub => 'Capabilities';

  @override
  String get skillsSec2Sub => 'Workflow';

  @override
  String get skillsCap1Title => 'Build a Plan';

  @override
  String get skillsCap1Desc => 'Turn goals, schedule, and equipment into an importable plan.';

  @override
  String get skillsCap2Title => 'Adjust a Plan';

  @override
  String get skillsCap2Desc => 'Modify existing plans without touching logged workouts.';

  @override
  String get skillsCap3Title => 'Expand Library';

  @override
  String get skillsCap3Desc => 'Automatically add missing exercises referenced by a plan.';

  @override
  String get skillsCap4Title => 'Analyze Logs';

  @override
  String get skillsCap4Desc =>
      'Read exported logs, separating strength sets from cardio and mobility.';

  @override
  String get skillsCap5Title => 'Plan Next Block';

  @override
  String get skillsCap5Desc => 'Schedule the upcoming weeks based on what you actually trained.';

  @override
  String get skillsFineNote =>
      'It only writes files into inbox/ and validates them first. You always decide whether to import inside Yours.';

  @override
  String get skillsStep1Title => 'Install';

  @override
  String get skillsStep1DescPrefix => 'Place ';

  @override
  String get skillsStep1DescSuffix =>
      ' from YoursVault into your AI tool\'s skills folder. Once only.';

  @override
  String get skillsStep1Action => 'Copy link';

  @override
  String get skillsStep1Status => 'Link copied';

  @override
  String get skillsStep2Title => 'Export';

  @override
  String get skillsStep2Desc => 'Export training data to Vault.';

  @override
  String get skillsStep2Action => 'Export';

  @override
  String skillsStep2Status(String when) {
    return 'Exported $when';
  }

  @override
  String get skillsStep3Title => 'Ask AI';

  @override
  String get skillsStep3Desc => 'Send this prompt—edit the second half as you like.';

  @override
  String get skillsStep3Action => 'Copy';

  @override
  String get skillsStep3Status => 'Copied';

  @override
  String get skillsStep4Title => 'Import';

  @override
  String get skillsStep4Desc => 'Once the AI places files into inbox/, come back here to import.';

  @override
  String get skillsStep4Action => 'Import';

  @override
  String get skillsPromptPrefix => 'Use ';

  @override
  String get skillsPromptMiddle => ' on my Yours Vault. ';

  @override
  String get skillsPromptEnd => '.';

  @override
  String get skillsPresetCycle => 'Next cycle';

  @override
  String get skillsPresetLib => 'Add exercises';

  @override
  String get skillsPresetBench => 'Check bench';

  @override
  String get skillsPresetCycleText =>
      'Based on my last 8 weeks of logs, plan the next 4-week block, 4 days per week';

  @override
  String get skillsPresetLibText =>
      'Add exercises available at my gym to the library: Smith machine, cable crossover, dumbbells up to 30 kg';

  @override
  String get skillsPresetBenchText =>
      'Check if my barbell bench press has plateaued over the past 3 months and how to adjust next month';

  @override
  String get skillsJustNow => 'Just now';

  @override
  String get aboutBrandTitle => 'Yours';
}
