// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Yours';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabPlan => 'プラン';

  @override
  String get tabExercises => '種目';

  @override
  String get tabProfile => 'ユーザー';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonEdit => '編集';

  @override
  String get commonSave => '保存';

  @override
  String get commonAdd => '追加';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonRestore => '復元';

  @override
  String get commonSettings => '設定';

  @override
  String get commonTest => 'テスト';

  @override
  String get commonSyncNow => '今すぐ同期';

  @override
  String get commonPendingSync => '保留中';

  @override
  String get commonSynced => '同期済み';

  @override
  String get commonUnknownError => '不明なエラー';

  @override
  String get language => '言語';

  @override
  String get languageSystem => 'システム';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => '英語';

  @override
  String get aboutYours => 'Yoursについて';

  @override
  String get officialWebsite => 'Webサイト';

  @override
  String get githubRepository => 'GitHub リポジトリ';

  @override
  String get planTitle => 'トレーニングプラン';

  @override
  String get planCreate => '新規';

  @override
  String get planNewName => '新しいトレーニングプラン';

  @override
  String get planActive => 'アクティブ';

  @override
  String get planArchived => 'アーカイブ済み';

  @override
  String get planArchive => 'アーカイブ';

  @override
  String get planRestoreActive => '復元';

  @override
  String get planNoActive => 'トレーニングプランはまだありません。';

  @override
  String get planNoArchived => 'アーカイブ済みのトレーニングプランはありません。';

  @override
  String get planNone => 'トレーニングプランなし';

  @override
  String planCount(int count) {
    return '$count プラン · ローカルファースト';
  }

  @override
  String get planSwipeHint => '左にスワイプしてプランを編集または削除します';

  @override
  String get planScheduleReady => 'スケジュール設定済み';

  @override
  String get planScheduleIncomplete => 'スケジュール未完了';

  @override
  String get planDeleteTitle => 'トレーニングプランを削除';

  @override
  String planDeleteMessage(String name) {
    return '「$name」を削除しますか?この変更は最初にローカルで有効になり、同期キューに追加されます。';
  }

  @override
  String planLocalSaveFailed(String error) {
    return 'ローカル トレーニング プランを保存できませんでした: $error';
  }

  @override
  String get planDaySelection => 'トレーニング日を選択してください';

  @override
  String planSummary(int weeks, int days) {
    return '$weeks 週 · $days 日/週';
  }

  @override
  String planScheduledDays(String summary, int count) {
    return '$summary・$count予定日';
  }

  @override
  String planWeek(int week) {
    return '週 $week';
  }

  @override
  String get planMarkWeekComplete => '完了としてマークする';

  @override
  String get planUnmarkWeekComplete => '完了マークを削除する';

  @override
  String get planNoActions => 'エクササイズはまだありません。タップして追加してください。';

  @override
  String get planRestoreArchivedTitle => 'この計画を復元しますか?';

  @override
  String get planRestoreArchivedMessage => 'ワークアウトを開始する前に、アーカイブされたプランを復元する必要があります。';

  @override
  String planDatabaseInitFailed(String error) {
    return 'ローカル トレーニング データベースを初期化できませんでした: $error';
  }

  @override
  String get planEditTitle => 'トレーニングプランを編集';

  @override
  String get planName => 'プラン名';

  @override
  String get planCycle => 'トレーニングサイクル';

  @override
  String get planWeeksSuffix => '週 (1 ～ 12)';

  @override
  String get planDaysPerWeek => '週あたりの日数';

  @override
  String get planDaysSuffix => '日 (1 ～ 7)';

  @override
  String get planArrangement => '運動スケジュール';

  @override
  String planDayTitle(int week, int day) {
    return '週 $week · D$day';
  }

  @override
  String get planDayName => 'トレーニング日の名前';

  @override
  String get planAddExercise => 'エクササイズを追加';

  @override
  String planActionList(int count) {
    return 'エクササイズ（$count）';
  }

  @override
  String get planNoExerciseHint => 'エクササイズはまだありません。「エクササイズを追加」をタップしてライブラリから選択してください。';

  @override
  String get planRemove => '削除';

  @override
  String get planSetSuffix => 'セット';

  @override
  String get planRepSuffix => '回';

  @override
  String get planRest => '休憩';

  @override
  String get planDuration => '継続時間';

  @override
  String get planWeight => '重量';

  @override
  String get planNoteHint => 'RIR 2、6 ～ 8 レップ、またはスローエキセントリックなどの注意事項';

  @override
  String get planAddFromLibrary => 'エクササイズライブラリから追加';

  @override
  String planSelectedCount(int count) {
    return '$count が選択されました';
  }

  @override
  String get planSearchLibrary => 'ローカルのエクササイズライブラリを検索';

  @override
  String get planNoMatchingExercise => '一致するエクササイズがありません。先にライブラリへ追加してください。';

  @override
  String get planAdded => '追加済み';

  @override
  String get workoutEndTitle => 'トレーニングを終了しますか?';

  @override
  String get workoutEndIncomplete => '保存済みのトレーニングデータは保持されます。このセッションのメモを追加できます。';

  @override
  String get workoutEndEmpty => 'セットは保存されていません。ワークアウトモードを閉じることを確認します。';

  @override
  String get workoutPostNote => 'トレーニング後のメモ';

  @override
  String get workoutPostNoteHint => '例: 肩の不快感、横上げのスキップ';

  @override
  String get workoutEnd => 'ワークアウトを終了する';

  @override
  String get workoutTimer => 'ワークアウトタイマー';

  @override
  String get workoutSummary => 'ワークアウトの概要';

  @override
  String get workoutDefaultDay => 'デフォルトのトレーニング日';

  @override
  String get workoutElapsed => '時間';

  @override
  String get workoutExercise => 'エクササイズ';

  @override
  String get workoutCurrentExercise => '現在のエクササイズ';

  @override
  String get workoutRestSeconds => '休息';

  @override
  String get workoutRest => '休息';

  @override
  String get workoutWeight => '重量';

  @override
  String get workoutUnitKg => 'kg';

  @override
  String get workoutUnitSeconds => '秒';

  @override
  String get workoutSaveSet => 'セットを保存して続行';

  @override
  String get workoutUndoSet => '現在のセットを元に戻す';

  @override
  String get workoutRestBetween => 'セット間の休憩';

  @override
  String get workoutNextSet => '次のセット';

  @override
  String get workoutSkipRest => '休憩をスキップして続行';

  @override
  String get workoutComplete => 'ワークアウト完了';

  @override
  String get workoutFinishSave => 'ワークアウトを終了して保存する';

  @override
  String get workoutOptional => '任意';

  @override
  String get workoutNote => 'メモ';

  @override
  String get workoutActionNote => '動作メモ';

  @override
  String get workoutSpontaneousNote => 'セットメモ';

  @override
  String get workoutSpontaneousNoteHint => 'このセットで感じたことを記録します。空欄の場合は記録されません';

  @override
  String get workoutTrainingNote => 'トレーニングノート';

  @override
  String workoutSavedBackup(String name) {
    return 'ワークアウトが自動的に保存およびバックアップされました: $name';
  }

  @override
  String workoutSavedBackupFailed(String error) {
    return 'ワークアウトは保存されましたが、自動バックアップに失敗しました: $error';
  }

  @override
  String get workoutSetUndone => '現在のセット記録を取り消しました';

  @override
  String get workoutFirstSet => 'これはすでに最初のセットです';

  @override
  String get workoutLastSet => 'もうこれが最終セットです';

  @override
  String workoutTimerStartFailed(String error) {
    return 'ワークアウトタイマーを開始できませんでした: $error';
  }

  @override
  String get workoutNoActions => 'このトレーニングプランにはエクササイズがありません。先にプランを編集して追加してください。';

  @override
  String get workoutNextSummary => '次へ: ワークアウトの概要';

  @override
  String workoutNextSetLabel(String exercise, int set) {
    return '次のセット：$exercise · セット $set';
  }

  @override
  String get workoutUndoReturnLog => '現在の設定を元に戻してログ記録に戻ります';

  @override
  String workoutCompletedSummary(int exercises, int sets) {
    return '$exercises 種目完了 · $sets セット';
  }

  @override
  String get workoutUndoLastReturnLog => '最後の設定を元に戻してログ記録に戻ります';

  @override
  String get workoutNoteHint => '例：RIR 2、休憩120秒、回数範囲6～8';

  @override
  String get homeTodayStatus => '今日';

  @override
  String homeMonthTitle(int year, int month) {
    return '$month/$year';
  }

  @override
  String get homeWeekdays => '月、火、水、木、金、土、日';

  @override
  String homeDateTitle(int month, int day, String name) {
    return '$month/$day・$name';
  }

  @override
  String get homeNoWorkout => 'トレーニングなし';

  @override
  String get homeNoWorkoutRecord => 'この日のトレーニング記録はありません';

  @override
  String get homeRecorded => '記録済み';

  @override
  String get homeIncomplete => '未完了';

  @override
  String get homeTotalVolume => '総ボリューム kg';

  @override
  String get homeEffectiveSets => 'ワーキングセット';

  @override
  String get homeMinutes => '分';

  @override
  String get homeEmptyRecordMessage => 'この日の記録はありません。ワークアウトを完了すると、ここでボリューム、セット、期間、メモが表示されます。';

  @override
  String get homeDefaultRecordName => 'トレーニング記録';

  @override
  String get homeDefaultIncompleteRecordName => '未完了のトレーニング';

  @override
  String get homeDefaultSavedNote => 'このワークアウトはローカル データベースに保存されています。';

  @override
  String get homeIncompleteWorkoutMarker => '未完了のトレーニングプラン';

  @override
  String get moodGreat => '最高';

  @override
  String get moodGood => 'ちょうどいい';

  @override
  String get moodMeh => 'まあまあ';

  @override
  String get moodTired => '疲れた';

  @override
  String get moodSore => '不調';

  @override
  String get homeToday => '今日';

  @override
  String get homeRest => '休息';

  @override
  String get homeInProgress => 'トレーニング中';

  @override
  String get homeMetricSetsUnit => 'セット';

  @override
  String get homeMetricItemsUnit => '件';

  @override
  String get homeMetricMinutesUnit => '分';

  @override
  String homeDateMonthWeekday(int month, String weekday) {
    return '$month月 ($weekday)';
  }

  @override
  String homeDateMonthDayWeekday(int month, int day, String weekday) {
    return '$month月$day日 ($weekday)';
  }

  @override
  String homeMoodSemantics(String mood) {
    return '調子：$mood';
  }

  @override
  String get homeTrainedSemantics => '記録あり';

  @override
  String get homeSelectedSemantics => '選択中';

  @override
  String get homeRecordUpdated => 'トレーニング記録を更新しました';

  @override
  String homeSaveFailed(String error) {
    return '保存できませんでした: $error';
  }

  @override
  String get homeDeleteSessionTitle => 'このワークアウト記録を削除しますか?';

  @override
  String homeDeleteSessionMessage(String time, int count) {
    return '$time のワークアウト レコードとその $count セットを削除しますか?この変更はサーバー同期キューに追加されます。';
  }

  @override
  String get homeSessionDeleted => 'トレーニング記録が削除されました';

  @override
  String homeDeleteFailed(String error) {
    return '削除できませんでした: $error';
  }

  @override
  String homeWorkoutRecordTitle(int month, int day) {
    return 'ワークアウト記録 · $month/$day';
  }

  @override
  String get homeSaving => '保存中...';

  @override
  String get homeNoSetRecords => 'この日のセット記録はありません。';

  @override
  String homeSetCount(int count) {
    return '$count セット';
  }

  @override
  String homeRecordCount(int count) {
    return '$count 件のセット記録';
  }

  @override
  String homeStartedAt(String time) {
    return '$time から開始';
  }

  @override
  String get homeSets => 'セット';

  @override
  String get homeReps => '回数';

  @override
  String get homeWeightKg => '重量kg';

  @override
  String homeSetNote(String exercise, int setIndex, String note) {
    return '$exercise · $setIndex を設定する\n$note';
  }

  @override
  String get homeDashboardSettings => 'ダッシュボードの設定';

  @override
  String get homeCalendar => 'カレンダー';

  @override
  String get commonDone => '完了';

  @override
  String get sharePosterCreate => 'ポスターを作成';

  @override
  String get sharePosterTitle => 'ポスターを作成';

  @override
  String get sharePosterSaveToPhotos => '写真に保存';

  @override
  String get sharePosterSaving => '保存中';

  @override
  String get sharePosterSavedToPhotos => '写真に保存しました';

  @override
  String sharePosterSaveFailed(String error) {
    return '保存に失敗しました: $error';
  }

  @override
  String get sharePosterRenderFailed => 'トレーニングポスターを生成できませんでした。';

  @override
  String sharePosterPhotoFailed(String error) {
    return '写真を選択できませんでした: $error';
  }

  @override
  String get sharePosterWorkoutName => 'トレーニング名';

  @override
  String get sharePosterDate => '日付';

  @override
  String get sharePosterDuration => '合計時間';

  @override
  String get sharePosterExerciseCount => '種目数';

  @override
  String get sharePosterSetCount => 'セット数';

  @override
  String get sharePosterTotalVolume => '総ボリューム';

  @override
  String get sharePosterNote => 'トレーニングメモ';

  @override
  String get sharePosterBrand => 'Yours 表示';

  @override
  String get sharePosterBrandPill => 'Yours';

  @override
  String get sharePosterExercisesUnit => '種目';

  @override
  String get sharePosterPickPhoto => '写真を選択';

  @override
  String get sharePosterChangePhoto => '変更';

  @override
  String get sharePosterSaveShort => '保存';

  @override
  String sharePosterDateLabel(int year, int month, int day, String weekday) {
    return '$year年$month月$day日 ($weekday)';
  }

  @override
  String get sharePosterMoveTopLeft => '左上に移動';

  @override
  String get sharePosterMoveTopRight => '右上に移動';

  @override
  String get sharePosterMoveBottomLeft => '左下に移動';

  @override
  String get sharePosterMoveBottomRight => '右下に移動';

  @override
  String get sharePosterMoodHero => '気分';

  @override
  String get sharePosterStats => 'データ';

  @override
  String get sharePosterFreeRecord => 'フリー';

  @override
  String get sharePosterBackSemantics => '共有ポスターを閉じる';

  @override
  String get sharePosterSaveSemantics => '写真に保存';

  @override
  String get sharePosterSavedSemantics => '写真に保存済み';

  @override
  String get sharePosterSaveNeedPhoto => '先に写真を選択してください';

  @override
  String sharePosterPosterIndex(String label, int index, int total) {
    return '$labelポスター（$index/$total）';
  }

  @override
  String get sharePosterKindDate => 'カレンダー';

  @override
  String get sharePosterKindMood => '気分';

  @override
  String get sharePosterKindPhoto => '写真';

  @override
  String get sharePosterHideElement => '要素を非表示';

  @override
  String sharePosterRestoreElement(String label) {
    return '$labelを戻す';
  }

  @override
  String get sharePosterPrevPoster => '前のポスター';

  @override
  String get sharePosterNextPoster => '次のポスター';

  @override
  String get exerciseLibrary => 'エクササイズ';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get dataManagement => 'データ管理';

  @override
  String get dataManagementDescription => 'バックアップ・Vault・サーバー同期';

  @override
  String get profileProcessingData => 'データを処理中...';

  @override
  String get profileAboutLinks => 'Web サイトと GitHub リポジトリ';

  @override
  String get profileAboutLinksUpdate => 'Web サイト、GitHub リポジトリ、およびアップデート';

  @override
  String profileNewVersion(String version) {
    return '新バージョン $version';
  }

  @override
  String get profileVaultPathPending => 'パスの準備中';

  @override
  String get profileVaultNotExported => 'まだエクスポートされていません';

  @override
  String profileLastVaultExport(String date) {
    return '前回のエクスポート: $date';
  }

  @override
  String get profileExportVault => 'Vaultをエクスポート';

  @override
  String get profileImportInbox => 'inboxをインポート';

  @override
  String get profileBackupDescription => 'バックアップを作成し、ファイルまたは別の場所に保存します。';

  @override
  String get profileBackupPlaintextWarning => 'バックアップファイルにはトレーニングデータが含まれます。大切に保管し、公開共有しないでください。';

  @override
  String get profileBackupAndroidLocation =>
      'バックアップファイルにはトレーニングデータが含まれます。Androidでは Documents/有思/backups で確認できます。';

  @override
  String get profileBackupNotCreated => 'まだ作成されていません';

  @override
  String profileLastBackup(String date) {
    return '前回のバックアップ: $date';
  }

  @override
  String profileLatestBackup(String name) {
    return '最新のバックアップ: $name';
  }

  @override
  String get profileCreateExport => '作成してエクスポート';

  @override
  String get profileCreateBackup => 'バックアップを作成';

  @override
  String get profileRestoreFromFile => 'ファイルから復元';

  @override
  String get profileExportBackup => 'バックアップのエクスポート';

  @override
  String get profileRestoreFromICloud => 'iCloudから復元';

  @override
  String get profileCopyDiagnostics => '診断情報をコピー';

  @override
  String get profileExportingVault => 'Vault をエクスポート中';

  @override
  String get profileNotCreated => '作成されていません';

  @override
  String get profileAvailable => '利用可能';

  @override
  String get profileFile => 'ファイル';

  @override
  String get profileReading => '読み込み中';

  @override
  String profilePendingCount(int count) {
    return '$count';
  }

  @override
  String get profileConfigured => '設定済み';

  @override
  String get profileNotConfigured => '未設定';

  @override
  String get profileServerNotConfigured => 'サーバー同期が構成されていません';

  @override
  String get profileServerConfiguredHint => 'サーバーアドレスが設定されています。まず接続をテストします。';

  @override
  String profileServerConnectionFailed(String error) {
    return '接続に失敗しました: $error';
  }

  @override
  String get profileNoServerSnapshot => 'サーバーのスナップショットがありません';

  @override
  String profileRecentSnapshot(String date) {
    return '最新のスナップショット: $date';
  }

  @override
  String get profileCheckingICloud => 'iCloud Driveの状態を確認中';

  @override
  String get profileICloudAvailable => 'iCloudドライブが利用可能です。';

  @override
  String get profileICloudManualHint => '手動エクスポートと復元に使用します';

  @override
  String get profileICloudSignedOut => 'このデバイスは iCloud にサインインしていないか、iCloud Drive が無効になっています。';

  @override
  String get profileICloudContainerUnavailable =>
      '使用可能な iCloud データ ディレクトリがありません。 iCloud DriveとApp IDの設定を確認してください。';

  @override
  String get profileICloudUnsupported => 'iCloud Drive はこのプラットフォームではサポートされていません。';

  @override
  String get profileICloudUnknown => 'iCloudドライブのステータスが不明です。';

  @override
  String get profileToggleDark => 'ダークモードに切り替える';

  @override
  String get profileToggleLight => 'ライトモードに切り替える';

  @override
  String get profileServer => 'サーバ';

  @override
  String get profileCheckUpdates => 'アップデートをチェックする';

  @override
  String get profileCheckingUpdates => 'チェック中...';

  @override
  String get profileUpToDate => '最新バージョンです';

  @override
  String get profileUpdateFailed => 'アップデートを確認できませんでした';

  @override
  String get profileAndroidUpdate => '新しい Android APK を確認する';

  @override
  String profileNewVersionDownload(String version) {
    return 'バージョン $version が利用可能です。ウェブサイトからダウンロードしてください。';
  }

  @override
  String get profileServerSettings => 'サーバーバックアップ設定';

  @override
  String get profileServerAddress => 'Yoursバックアップサーバーのアドレス';

  @override
  String get profileApiKeyOptional => 'APIキー(オプション)';

  @override
  String get profileApiKeyHint => '認証を省略するには空白のままにします';

  @override
  String get profileClear => 'クリア';

  @override
  String get serverSync => 'サーバー同期';

  @override
  String get icloudDrive => 'iCloudドライブ';

  @override
  String get backupPackage => 'バックアップパッケージ';

  @override
  String get notCategorized => '未分類';

  @override
  String get noDescription => '説明なし';

  @override
  String get all => '全て';

  @override
  String get exerciseAdd => 'エクササイズを追加';

  @override
  String get exerciseEdit => 'エクササイズを編集';

  @override
  String get exerciseSearchHint => 'ベンチプレスやスクワットなどのエクササイズを検索する';

  @override
  String get exerciseEmpty => 'ローカルのエクササイズ ライブラリが空です。 「追加」をタップしてエクササイズを作成します。';

  @override
  String get exerciseNoMatch => '一致するエクササイズがありません。カテゴリを変更するか検索をクリアしてください。';

  @override
  String get exerciseLocalSubtitle => 'ローカルで厳選・オフラインで利用可能';

  @override
  String get exerciseName => '名前';

  @override
  String get exerciseCategoryOne => '対象部位';

  @override
  String get exerciseCategoryTwo => '使用器具';

  @override
  String get exerciseDescription => '説明';

  @override
  String get exerciseSaveLocal => 'ローカルエクササイズライブラリに保存';

  @override
  String get exerciseNotFilled => '未入力';

  @override
  String get profileOpenLinkFailed => 'リンクを開けませんでした。';

  @override
  String profileRecentVaultExport(String name) {
    return '前回の Vault エクスポート：$name';
  }

  @override
  String profileVaultExportSummary(int plans, int workouts, int exercises) {
    return 'エクスポートされた Vault: $plans プラン、$workouts ワークアウト記録、$exercises エクササイズ。';
  }

  @override
  String profileVaultExportAndroidSummary(int plans, int workouts, int exercises) {
    return 'エクスポートされた Vault: $plans プラン、$workouts ワークアウト記録、$exercises エクササイズ。公開 Documents はバックグラウンドで同期されます。';
  }

  @override
  String profileRecentVaultExportFailed(String error) {
    return '最近の Vault エクスポートに失敗しました: $error';
  }

  @override
  String profileVaultExportFailed(String error) {
    return 'Vault のエクスポートに失敗しました: $error';
  }

  @override
  String profileVaultImportSummary(int plans, int exercises, String skipped) {
    return 'inboxからプラン$plans件、エクササイズ$exercises件をインポートしました$skipped。';
  }

  @override
  String profileSkippedFiles(int count) {
    return '、$count ファイルをスキップしました';
  }

  @override
  String profileVaultImportFailed(String error) {
    return 'Vault のインポートに失敗しました: $error';
  }

  @override
  String profileVaultImportArchiveFailed(int count) {
    return 'インポート済みの $count ファイルをアーカイブできなかったため、再度表示される場合があります';
  }

  @override
  String profileVaultImportNoFiles(String sources) {
    return '$sources にインポート可能な inbox ファイルはありません。';
  }

  @override
  String profileVaultImportSourcesUnavailable(String sources) {
    return '利用できません: $sources。';
  }

  @override
  String profileBackupCreated(String name) {
    return '作成されたバックアップ パッケージ: $name';
  }

  @override
  String get profileBackupShareTimedOut => 'バックアップを作成しました。選択した場所にファイルがあることを確認してください。';

  @override
  String profileBackupFailed(String error) {
    return 'バックアップに失敗しました: $error';
  }

  @override
  String profileRecentBackupExport(String name) {
    return '前回のバックアップエクスポート: $name';
  }

  @override
  String profileBackupExportedICloud(String name) {
    return 'iCloud Drive にエクスポートされたバックアップ: $name';
  }

  @override
  String profileRecentExportFailed(String error) {
    return '最近のエクスポートに失敗しました: $error';
  }

  @override
  String profileICloudExportFailed(String error) {
    return 'iCloud Drive のエクスポートに失敗しました: $error';
  }

  @override
  String profilePickBackupFailed(String error) {
    return 'バックアップ パッケージを選択できませんでした: $error';
  }

  @override
  String get profilePickBackupCancelled => 'バックアップの選択がキャンセルされました。';

  @override
  String get profileRestoreBackupTitle => 'このバックアップから復元しますか?';

  @override
  String profileRestoreBackupMessage(String name) {
    return '$name からトレーニング プラン、トレーニング記録、エクササイズ ライブラリを復元します。まず安全スナップショットを作成します。';
  }

  @override
  String profileRecentRestoreFailed(String error) {
    return '最近の復元に失敗しました: $error';
  }

  @override
  String profilePickICloudBackupFailed(String error) {
    return 'iCloud Drive バックアップを選択できませんでした: $error';
  }

  @override
  String get profilePickICloudBackupCancelled => 'iCloud Drive バックアップの選択がキャンセルされました。';

  @override
  String get profileRestoreICloudTitle => 'iCloud Driveから復元しますか？';

  @override
  String get profileRestoringICloud => 'iCloud Drive からバックアップを復元しています...';

  @override
  String get profileICloudRestoreComplete => 'iCloudドライブの復元が完了しました';

  @override
  String profileRecentICloudRestore(String name) {
    return '最近 iCloud Drive から復元されました: $name';
  }

  @override
  String get profileServerAddressSaved => 'サーバーのバックアップアドレスが保存されました。';

  @override
  String get profileServerAddressCleared => 'サーバーのバックアップアドレスがクリアされました。';

  @override
  String get profileConfigureServerFirst => '最初にサーバーのバックアップ アドレスを構成します。';

  @override
  String get profileConfigureServerSyncFirst => '最初にサーバー同期アドレスを構成します。';

  @override
  String profileServerSyncFailed(String error) {
    return 'サーバー同期に失敗しました: $error';
  }

  @override
  String get profileServerSyncComplete => 'サーバーの同期が完了しました。';

  @override
  String get profileServerAlreadyLatest => 'すでに最新です。サーバーのスナップショットが更新されました。';

  @override
  String profileServerSyncSummary(int uploaded, int downloaded, int applied) {
    return '$uploaded の変更をアップロードし、$downloaded サーバー イベントをプルし、$applied イベントを適用しました。';
  }

  @override
  String get profileServerBackupFound => 'サーバーのバックアップが見つかりました';

  @override
  String get profileServerBackupFoundMessage =>
      'このデバイスにはまだローカル トレーニング データがありません。サーバーのバックアップが利用可能です。このデバイスに復元しますか?まずローカルの安全スナップショットを作成します。';

  @override
  String get profileRestoreToDevice => 'このデバイスに復元';

  @override
  String get profileNormalSyncFailed => '通常の同期に失敗しました';

  @override
  String profileNormalSyncFailedMessage(String error) {
    return '通常の同期に失敗しました: $error\n\nサーバーのバックアップからこのデバイスを復元してみてください。まずローカルの安全スナップショットを作成します。';
  }

  @override
  String get profileRestoreFromBackup => 'バックアップから復元する';

  @override
  String profileServerAvailable(int version, int events) {
    return 'サーバー同期が利用可能です。';
  }

  @override
  String profileServerTestFailed(String error) {
    return 'サーバー接続テストが失敗しました: $error';
  }

  @override
  String get profileDiagnosticsCopied => 'サーバー同期診断がコピーされました。';

  @override
  String get profileDiagnosticsFallbackCopied => '診断情報を完全に取得できなかったため、基本的なエラー情報をコピーしました。';

  @override
  String get profileRestoreComplete => '復元が完了しました';

  @override
  String profileRestoreSummary(int count, String snapshot) {
    return '$count ファイルを復元しました。\n安全スナップショット: $snapshot\n\nページデータがリロードされました。';
  }

  @override
  String get profileAcknowledged => 'わかりました';

  @override
  String profileRestoreFailed(String error) {
    return '復元に失敗しました: $error';
  }

  @override
  String get profileServerRestoreComplete => 'サーバーの復元が完了しました';

  @override
  String profileServerSnapshotRestoreFailed(String error) {
    return 'サーバースナップショットの復元に失敗しました: $error';
  }

  @override
  String get profileDatabasePreparing => 'データベースは復元されたばかりで、接続の準備中です。しばらくしてからもう一度お試しください。';

  @override
  String get profileServerReturnedHtml =>
      'サーバーからWebページが返されました。アドレスがYoursバックアップサーバーを指しているか確認してください。';

  @override
  String get profileTargetServer => 'ターゲットサーバー';

  @override
  String get planRecordModeStandard => '標準';

  @override
  String get planRecordModeFree => 'フリー記録';

  @override
  String get workoutRecordMode => '記録モード';

  @override
  String get workoutReplaceExercise => 'この種目を置き換える';

  @override
  String get workoutChooseExercise => '選択';

  @override
  String workoutExerciseReplaced(String from, String to) {
    return '「$from」を「$to」に置き換えました';
  }

  @override
  String get workoutCompleteFreeRecord => 'この項目を完了';

  @override
  String get workoutUndoFreeRecord => '項目の記録を取り消す';

  @override
  String get workoutActivityElapsed => '項目の所要時間';

  @override
  String get workoutDurationSeconds => '継続時間 s';

  @override
  String get workoutSavedLocal => 'ワークアウトをローカルに保存しました。';

  @override
  String workoutCompletedMixedSummary(int exercises, int sets, int freeRecords) {
    return '$exercises種目 · $setsセット · フリー項目$freeRecords件を完了';
  }

  @override
  String get homeFreeRecords => 'フリー項目';

  @override
  String homeSessionRecordCount(int sets, int freeRecords) {
    return '$setsセット · フリー項目$freeRecords件';
  }

  @override
  String homeActivityRecordCount(int count) {
    return 'アクティビティ記録$count件';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsDescription => '外観、言語、Yoursについて';

  @override
  String get appearanceTitle => '外観';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get languageDescription => 'Yoursで使用する言語を選択';

  @override
  String settingsCurrentValue(String value) {
    return '現在: $value';
  }

  @override
  String get errorBackupMissing => 'バックアップパッケージが存在しません。';

  @override
  String get errorBackupEmpty => 'サーバーは空のバックアップ パッケージを返しました。';

  @override
  String get errorInvalidBackup => '選択したファイルは有効なバックアップ パッケージではありません。';

  @override
  String get errorBackupManifestMissing => 'バックアップ パッケージには、manifest.json がないため、その形式を検証できません。';

  @override
  String get errorBackupDatabaseMissing => 'バックアップ パッケージに必要なデータベース ファイルがありません。';

  @override
  String get errorInvalidServerAddress => 'サーバーアドレスが無効です。 https://example.com などの形式を使用します。';

  @override
  String get errorServerTimeout => 'ネットワーク要求がタイムアウトしました。サーバーアドレス、HTTPS、および現在のネットワークを確認してください。';

  @override
  String get errorServerTls => 'HTTPS ハンドシェイクが失敗しました。ドメイン、証明書、現在のネットワークを確認してください。';

  @override
  String get errorServerUnreachable => 'サーバーに接続できませんでした。アドレス、ポート、HTTPS、リバースプロキシを確認してください。';

  @override
  String get errorServerInterrupted => 'ネットワーク要求が中断されました。サーバーアドレスと現在のネットワークを確認してください。';

  @override
  String get errorInvalidServerResponse => 'サーバーの応答が無効です。アドレスが Yours セルフホステッド同期サービスを指していることを確認します。';

  @override
  String get errorInvalidServerEvents => 'サーバー イベントの応答が無効です。';

  @override
  String get errorInvalidServerStatus => 'サーバーステータス応答が無効です。';

  @override
  String get errorNoServerBackup => '復元可能なバックアップ パッケージが見つかりませんでした。';

  @override
  String errorServerOutdated(int current, int required) {
    return 'セルフホスト型同期サービスは時代遅れです。現在のプロトコル v$current。 v$required が必要です。';
  }

  @override
  String errorUnappliedServerChanges(int count) {
    return '$count サーバーの変更を適用できませんでした。このデバイスをサーバーのバックアップから復元します。';
  }

  @override
  String get errorWorkoutEmptySessionActionRequired => '先に種目を追加してください';

  @override
  String get backupShareTitle => 'Yoursバックアップをエクスポート';

  @override
  String get backupShareSubject => 'Yoursバックアップ';

  @override
  String get backupShareText =>
      'これはYoursのバックアップパッケージです。iCloud Drive、ファイル、または別の場所に保存し、必要なときにファイルから復元できます。';

  @override
  String get exerciseExampleName => '例: ベンチプレス';

  @override
  String get exerciseExampleCategory => '例: 胸部';

  @override
  String get exerciseExampleEquipment => '例: バーベル';

  @override
  String get yoursVaultName => 'Yours Vault';

  @override
  String get workoutRestHint =>
      'タイマーが終了するとここで一時停止します。スワイプするとセットのプレビューのみが表示されます。レコードの書き込みや取り消しは行いません。';

  @override
  String profileServerDetail(String backup, int events, int cursor) {
    return '$backup、$events イベント、カーソル $cursor';
  }

  @override
  String get exerciseCopyAsCustom => 'カスタム種目として複製';

  @override
  String get exerciseCopyTitle => '内蔵種目を複製';

  @override
  String get exerciseSaveCustomCopy => 'カスタム種目として保存';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get privacyConsentTitle => 'Yours プライバシーポリシー';

  @override
  String get privacyConsentMessage => 'Yoursはローカルファーストのデータ方針を採用しています。トレーニングデータはデフォルトで端末に保存されます。';

  @override
  String get privacyPolicyUpdatedAt => '更新日：2026年7月11日';

  @override
  String get privacyPolicyDataTitle => '処理する情報';

  @override
  String get privacyPolicyDataBody =>
      'Yoursはデフォルトでアカウント登録を必要とせず、氏名、電話番号、メールアドレス、位置情報、連絡先を積極的に収集しません。\n\nアプリに入力したトレーニング計画、種目、記録、重量、回数、時間、メモは、トレーニング記録と統計機能を提供するためにのみ使用されます。';

  @override
  String get privacyPolicyStorageTitle => 'トレーニングデータの保存場所';

  @override
  String get privacyPolicyStorageBody =>
      'トレーニング計画、種目、記録、アプリ設定は、デフォルトでアプリのローカルストレージに保存されます。\n\nローカルバックアップもアプリのローカルディレクトリに保存されます。復元を選択した場合、システムのファイル選択画面から既存のYoursバックアップを読み取れます。';

  @override
  String get privacyPolicySyncTitle => 'ネットワークと同期';

  @override
  String get privacyPolicySyncBody =>
      'Yoursはトレーニングデータを受信または保存するサーバーを提供・運営せず、トレーニングデータをYoursに送信することもありません。\n\nセルフホスト同期サーバーを自分で設定して使用した場合に限り、そのサーバーとの間でトレーニングデータ、同期イベント、バックアップスナップショットを送受信します。サーバーアドレス、アクセストークン、サーバー内のデータは、あなたまたはサーバー管理者が管理します。';

  @override
  String get privacyPolicyPhotosTitle => '写真権限と共有ポスター';

  @override
  String get privacyPolicyPhotosBody =>
      'トレーニング共有ポスターの保存を選択した場合に限り、写真への書き込み権限を要求します。写真ライブラリを読み取ったり、バックグラウンドでポスターをアップロードしたりすることはありません。';

  @override
  String get privacyPolicyBackupTitle => 'バックアップと復元';

  @override
  String get privacyPolicyBackupBody =>
      'バックアップにはトレーニング計画、種目、記録、メモが含まれる場合があります。復元前にローカルの安全スナップショットを作成し、誤操作によるデータ損失のリスクを軽減します。バックアップとセルフホストサーバーの認証情報は安全に保管してください。';

  @override
  String get privacyPolicyDeletionTitle => 'データの削除';

  @override
  String get privacyPolicyDeletionBody =>
      'Yoursのデータは次の方法で削除できます。\n\n• アプリ内でトレーニング計画、記録、カスタム種目を削除する。\n• Yoursをアンインストールして、アプリが端末内に保存したデータを削除する。\n• アプリのローカルディレクトリまたはその他の場所で自分が保管するバックアップファイルを削除する。\n\n第三者の場所にあるバックアップは、その場所から削除する必要があります。';

  @override
  String get privacyPolicyChildrenTitle => '子どものプライバシー';

  @override
  String get privacyPolicyChildrenBody => '未成年者は保護者の指導のもとでトレーニング機能を使用してください。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三者サービス';

  @override
  String get privacyPolicyThirdPartyBody =>
      'App Store、AppGallery、GitHub Releases、Cloudflareなどの配布・ホスティングサービスは、各自のプライバシーポリシーに基づき、アクセス、ダウンロード、必要なサービスログを処理します。Yoursはこれらのサービスが独自に行う処理を管理できません。';

  @override
  String get privacyPolicyContactTitle => 'お問い合わせ';

  @override
  String get privacyPolicyContactBody =>
      '本ポリシーまたは個人情報の処理に関する質問は、mail@yours-app.ukまでメールでお問い合わせください。';

  @override
  String get privacyPolicyUpdatesTitle => 'ポリシーの更新';

  @override
  String get privacyPolicyUpdatesBody =>
      '機能またはデータ処理方法が変更された場合、本ポリシーと更新日を更新します。再度同意が必要な場合、アプリはプライバシーポリシー確認画面を再表示します。';

  @override
  String get privacyConsentAgree => '同意して続ける';

  @override
  String get privacyConsentDecline => '同意せず終了';

  @override
  String get privacyInitializationFailed => 'アプリを初期化できませんでした。もう一度お試しください。';

  @override
  String get commonRetry => '再試行';

  @override
  String get workoutStatusDone => '完了';

  @override
  String get workoutStatusCurrent => '次のセット';

  @override
  String get workoutStatusUpcoming => 'あとで';

  @override
  String workoutActionProgress(int current, int total) {
    return '種目 $current/$total';
  }

  @override
  String workoutRestShort(String time) {
    return '休憩 $time';
  }

  @override
  String workoutRestPlanned(String time) {
    return '休憩 · 予定 $time';
  }

  @override
  String get workoutRestReadyHint => '休憩中・いつでも開始できます';

  @override
  String workoutRestOvertime(String time) {
    return '再開 +$time';
  }

  @override
  String get workoutRestSkipShort => 'スキップ';

  @override
  String get workoutLessRest15 => '休憩を15秒短縮';

  @override
  String get workoutMoreRest15 => '休憩を15秒延長';

  @override
  String get workoutRestSkipped => '休憩をスキップしました';

  @override
  String get workoutRestDoneToast => '休憩終了・次のセットへ';

  @override
  String workoutRestBubble(String time) {
    return '休憩 $time';
  }

  @override
  String get workoutRestBubbleOver => '再開';

  @override
  String workoutCompleteSetAction(int set) {
    return '第$setセット完了';
  }

  @override
  String workoutUpdateSetAction(int set) {
    return '第$setセットを更新';
  }

  @override
  String workoutSetUpdated(int set) {
    return '第$setセットを更新しました';
  }

  @override
  String get workoutSkipAheadAction => '前を飛ばして完了';

  @override
  String get workoutSkipAheadConfirm => 'もう一度タップして確定';

  @override
  String workoutSkipAheadWarning(String exercise, int set) {
    return '$exercise 第$setセット未完了・戻る';
  }

  @override
  String workoutBackToExpected(String exercise, int set) {
    return '次の組へ戻る：$exercise 第$setセット';
  }

  @override
  String workoutSetOfTotal(int total) {
    return '/ $total セット';
  }

  @override
  String workoutScrubberTip(String exercise, int set) {
    return '$exercise · 第$setセット';
  }

  @override
  String get workoutScrubberSemantic => 'セット進捗スライダー';

  @override
  String get workoutEditRest => '休憩時間を変更';

  @override
  String get workoutEditNote => 'メモを編集';

  @override
  String get workoutAddNote => 'メモを追加';

  @override
  String get workoutUnitReps => '回';

  @override
  String get profileCompanionPrefix => 'Yoursと記録した日数';

  @override
  String get profileDaysUnit => '日';

  @override
  String profileSinceDate(String date) {
    return '$date から';
  }

  @override
  String get profileVolumeTitle => 'トレーニング量';

  @override
  String get profileRangeDay => '日';

  @override
  String get profileRangeWeek => '週';

  @override
  String get profileRangeMonth => '月';

  @override
  String get profileRangeYear => '年';

  @override
  String get navMainTabsLabel => 'メインナビゲーション';

  @override
  String get profileVolumeRangeLabel => '期間';

  @override
  String get profileSkillsTitle => 'Yours スキル';

  @override
  String profileBackedUpAt(String time) {
    return '$time バックアップ済';
  }

  @override
  String get settingsAppearanceSystem => 'システム';

  @override
  String aboutVersionLine(String version) {
    return 'v$version · オープンソース · ローカル優先';
  }

  @override
  String get aboutOpenSourceLocal => 'オープンソース · ローカル優先';

  @override
  String get aboutWebsiteTitle => '公式サイト';

  @override
  String get aboutGithubTitle => 'GitHub';

  @override
  String get aboutUpdateChecking => '確認中';

  @override
  String get aboutUpdateLatest => '最新です';

  @override
  String aboutUpdateNewVersion(String version) {
    return '新バージョン $version';
  }

  @override
  String get aboutUpdateFailed => '確認に失敗';

  @override
  String get aboutLinkOpenFailed => '開けません';

  @override
  String get exerciseSearchOrCreateHint => '検索または作成';

  @override
  String exerciseCreateInline(String name) {
    return '「$name」を作成';
  }

  @override
  String get exerciseUncategorized => '未分類';

  @override
  String get exerciseHoldToDelete => '長押しで削除';

  @override
  String get exerciseDeleteDialogTitle => '種目を削除';

  @override
  String exerciseDeleteDialogMessage(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get exerciseBodyPartHint => '部位';

  @override
  String get exerciseEquipmentHint => '器具';

  @override
  String get exerciseOptionalLabel => '任意';

  @override
  String get exerciseDescriptionPlaceholder => 'フォームの要点など簡単なメモ';

  @override
  String get exerciseNamePlaceholder => '種目名';

  @override
  String get exerciseAddCustomChip => 'その他';

  @override
  String get dataLastBackupLabel => '前回のバックアップ';

  @override
  String get dataNoBackupYet => 'バックアップはまだありません';

  @override
  String get dataBackupAndShare => 'バックアップして共有';

  @override
  String get dataCreateBackupOnly => 'バックアップを作成';

  @override
  String get dataSaveToICloud => 'iCloud に保存';

  @override
  String dataICloudAt(String time) {
    return 'iCloud · $time';
  }

  @override
  String get dataICloudSignedOut => 'iCloud 未サインイン';

  @override
  String get dataICloudUnavailable => 'iCloud 利用不可';

  @override
  String get dataBackupPlaintextNote => 'バックアップは暗号化されていません。公開しないでください。';

  @override
  String get dataBackupAndroidPlaintextNote =>
      'バックアップは暗号化されていません。公開しないでください。Documents/Yours/backups に保存されます。';

  @override
  String get dataRestoreFromBackup => 'バックアップから復元';

  @override
  String dataVaultExportedAt(String time) {
    return '$time エクスポート済';
  }

  @override
  String get dataVaultNotExported => '未エクスポート';

  @override
  String get dataVaultExportBtn => 'エクスポート';

  @override
  String get dataVaultImportBtn => 'inbox を取り込む';

  @override
  String get dataServerUnconfigured => '未設定';

  @override
  String get dataServerPendingCount => '件の未同期';

  @override
  String get dataServerAllSynced => 'すべて同期済み';

  @override
  String get dataServerSyncNow => '今すぐ同期';

  @override
  String get dataServerSettingsTooltip => 'サーバー設定';

  @override
  String dataServerLatestSnapshot(String time) {
    return '最新スナップショット $time';
  }

  @override
  String get dataServerNoSnapshot => 'サーバーにまだスナップショットがありません';

  @override
  String get restoreSourceTitle => '復元元';

  @override
  String get restoreSourceFile => 'ファイル';

  @override
  String get restoreSourceFileSub => 'Yours バックアップを選択';

  @override
  String get restoreSourceICloud => 'iCloud Drive';

  @override
  String restoreSourceICloudRecent(String time) {
    return '最新 $time';
  }

  @override
  String get restoreSourceICloudPick => 'iCloud 内のバックアップを選択';

  @override
  String get restoreConfirmTitle => 'このバックアップを復元しますか？';

  @override
  String get restoreDefaultLabel => 'Yours バックアップ';

  @override
  String get restoreServerSnapshotLabel => 'サーバースナップショット';

  @override
  String get restoreConfirmWarn => 'この端末のデータが置き換わります。置き換え前に自動で現在のコピーを保存します。';

  @override
  String get restoreHoldAction => '長押しで復元';

  @override
  String get restoreInProgress => '復元中…';

  @override
  String get restoreDoneTitle => '復元しました';

  @override
  String restoreDoneSafety(String name) {
    return '元のデータは「$name」として保存しました';
  }

  @override
  String get restoreDoneOk => '完了';

  @override
  String get serverFieldUrl => 'アドレス';

  @override
  String get serverFieldApiKey => 'API キー';

  @override
  String get serverFieldOptional => '任意';

  @override
  String get serverFieldApiKeyHint => '空欄なら送信しません';

  @override
  String get serverTestBtn => '接続テスト';

  @override
  String serverTestAvailable(int count) {
    return '利用可能 · $count 件';
  }

  @override
  String get serverTestFailed => '接続できません';

  @override
  String get serverCopyDiagnostics => '診断をコピー';

  @override
  String get serverCopied => 'コピー済';

  @override
  String get serverClearBtn => 'クリア';

  @override
  String get serverShowKeyTooltip => 'キーを表示';

  @override
  String get serverHideKeyTooltip => 'キーを隠す';

  @override
  String get skillsTitle => 'Yours スキル';

  @override
  String get skillsLead => 'Yours は記録し、あなたの AI が考える。';

  @override
  String get skillsSec1Sub => 'できること';

  @override
  String get skillsSec2Sub => '使い方';

  @override
  String get skillsCap1Title => '計画を作成';

  @override
  String get skillsCap1Desc => '目標・時間・器具からそのまま取り込める計画を作成。';

  @override
  String get skillsCap2Title => '計画を調整';

  @override
  String get skillsCap2Desc => '既存の計画を変更しても、過去の記録はそのまま。';

  @override
  String get skillsCap3Title => '種目ライブラリ拡張';

  @override
  String get skillsCap3Desc => '計画で使われる未登録の種目もまとめて追加。';

  @override
  String get skillsCap4Title => '記録を分析';

  @override
  String get skillsCap4Desc => '書き出した記録を読み、筋トレと有酸素・ストレッチを分けて分析。';

  @override
  String get skillsCap5Title => '次の周期を設計';

  @override
  String get skillsCap5Desc => '実際にこなした記録をもとに今後数週間を設計。';

  @override
  String get skillsFineNote => 'inbox/ にファイルを置くだけで事前に自己チェックします。取り込むかどうかは Yours 内であなたが決められます。';

  @override
  String get skillsStep1Title => 'インストール';

  @override
  String get skillsStep1DescPrefix => 'YoursVault 内の ';

  @override
  String get skillsStep1DescSuffix => ' を AI ツールのスキルフォルダに配置します（初回のみ）。';

  @override
  String get skillsStep1Action => 'リンクをコピー';

  @override
  String get skillsStep1Status => 'リンクをコピー済';

  @override
  String get skillsStep2Title => '書き出し';

  @override
  String get skillsStep2Desc => 'トレーニングデータを Vault に書き出す。';

  @override
  String get skillsStep2Action => '書き出す';

  @override
  String skillsStep2Status(String when) {
    return '$when 書き出し済';
  }

  @override
  String get skillsStep3Title => 'AI に頼む';

  @override
  String get skillsStep3Desc => 'この一文を送り、後半は自由に書き換えられます。';

  @override
  String get skillsStep3Action => 'コピー';

  @override
  String get skillsStep3Status => 'コピー済';

  @override
  String get skillsStep4Title => '取り込み';

  @override
  String get skillsStep4Desc => 'AI が inbox/ にファイルを置いたら、ここで取り込みます。';

  @override
  String get skillsStep4Action => '取り込む';

  @override
  String get skillsPromptPrefix => '';

  @override
  String get skillsPromptMiddle => ' で私の Yours Vault を処理して。';

  @override
  String get skillsPromptEnd => '。';

  @override
  String get skillsPresetCycle => '周期設計';

  @override
  String get skillsPresetLib => '種目追加';

  @override
  String get skillsPresetBench => 'ベンチ分析';

  @override
  String get skillsPresetCycleText => '直近8週間の記録をもとに、週4日の次の4週間サイクルを組んで';

  @override
  String get skillsPresetLibText => 'ジムで使える種目をライブラリに追加して：スミスマシン、ケーブル、ダンベル30kgまで';

  @override
  String get skillsPresetBenchText => '過去3ヶ月のバーベルベンチプレスが停滞していないか見て、来月の調整案を出して';

  @override
  String get skillsJustNow => 'たった今';

  @override
  String get aboutBrandTitle => 'Yours';
}
