// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '日痕 Daymark';

  @override
  String get habitsTab => '習慣';

  @override
  String get settingsTab => '設定';

  @override
  String get habitsEmptyTitle => '還沒有習慣';

  @override
  String get habitsEmptyMessage => '點右上角的 + 新增你的第一個習慣。';

  @override
  String get todayEmptyTitle => '今天沒有排定的習慣';

  @override
  String get todayEmptyMessage => '好好休息。所有習慣都在「全部」列表裡。';

  @override
  String get todaySegment => '今日';

  @override
  String get allSegment => '全部';

  @override
  String get addHabit => '新增習慣';

  @override
  String get newHabitTitle => '新增習慣';

  @override
  String get editHabitTitle => '編輯習慣';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get habitNameLabel => '名稱';

  @override
  String get habitNamePlaceholder => '例如：讀 10 頁書';

  @override
  String get habitNoteLabel => '備註';

  @override
  String get habitNotePlaceholder => '選填';

  @override
  String get colorLabel => '顏色';

  @override
  String get dailyTargetLabel => '每日目標';

  @override
  String targetPerDay(int count) {
    return '每天 $count 次';
  }

  @override
  String get scheduleLabel => '排程';

  @override
  String get scheduleRequiredHint => '至少選一天。';

  @override
  String get everyDay => '每天';

  @override
  String get weekdaysPreset => '平日';

  @override
  String get weekendsPreset => '週末';

  @override
  String get reminderLabel => '提醒';

  @override
  String get reminderTimeLabel => '時間';

  @override
  String get deleteHabit => '刪除習慣';

  @override
  String get deleteHabitConfirmTitle => '要刪除這個習慣嗎？';

  @override
  String get deleteHabitConfirmMessage => '這個習慣和它的全部打卡紀錄都會被永久刪除，無法復原。';

  @override
  String get checkInAction => '打卡';

  @override
  String get decrementAction => '減少一次打卡';

  @override
  String get loadErrorMessage => '載入習慣時發生問題。';

  @override
  String get weekdayShort1 => '一';

  @override
  String get weekdayShort2 => '二';

  @override
  String get weekdayShort3 => '三';

  @override
  String get weekdayShort4 => '四';

  @override
  String get weekdayShort5 => '五';

  @override
  String get weekdayShort6 => '六';

  @override
  String get weekdayShort7 => '日';

  @override
  String weekdaySummaryItem(String day) {
    return '週$day';
  }

  @override
  String get appearanceSection => '外觀';

  @override
  String get themeModeLabel => '主題';

  @override
  String get themeSystem => '系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColorLabel => '主題色';

  @override
  String get accentBlue => '藍色';

  @override
  String get accentGreen => '綠色';

  @override
  String get accentOrange => '橘色';

  @override
  String get accentPurple => '紫色';

  @override
  String get accentPink => '粉紅色';

  @override
  String get languageLabel => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get reminderNotificationBody => '該打卡了。';

  @override
  String get reminderChannelName => '習慣提醒';

  @override
  String get notificationsSection => '通知';

  @override
  String get notificationsPermissionLabel => '提醒通知';

  @override
  String get notificationsEnabled => '已開啟';

  @override
  String get notificationsDisabled => '已關閉';

  @override
  String get notificationsUnavailable => '桌面版不支援';

  @override
  String get notificationsOpenSettings => '開啟設定';

  @override
  String get notificationPermissionDeniedTitle => '通知未開啟';

  @override
  String get notificationPermissionDeniedMessage =>
      '習慣已儲存，但要到系統設定允許日痕的通知，提醒才會出現。';

  @override
  String get ok => '好';

  @override
  String get edit => '編輯';

  @override
  String get done => '完成';

  @override
  String get reorderAction => '重新排序';

  @override
  String get reorderFailedTitle => '無法儲存新的排序';

  @override
  String get reorderFailedMessage => '習慣已回到原本的順序。';

  @override
  String get statisticsSection => '統計';

  @override
  String get completionRateLabel => '完成率';

  @override
  String get last30DaysLabel => '最近 30 天';

  @override
  String get allTimeLabel => '全部期間';

  @override
  String get completedDaysLabel => '完成天數';

  @override
  String get totalCheckInsLabel => '總打卡次數';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get dayStatusCompleted => '已完成';

  @override
  String get dayStatusPartial => '進行中';

  @override
  String get dayStatusMissed => '未完成';

  @override
  String get dayStatusRest => '休息日';

  @override
  String get dayStatusTodayPending => '今天還沒打卡';

  @override
  String get dayStatusFuture => '尚未到來';

  @override
  String get dayStatusBeforeCreation => '習慣建立之前';

  @override
  String get backupSection => '備份';

  @override
  String get exportBackup => '匯出備份';

  @override
  String get importBackup => '匯入備份';

  @override
  String get backupFooter => '匯出會把所有習慣、打卡紀錄與設定存成 JSON 檔案。匯入會以備份內容取代目前的全部資料。';

  @override
  String get importConfirmTitle => '取代全部資料？';

  @override
  String importConfirmMessage(
    String date,
    int habitCount,
    int checkInCount,
    int todoCount,
    int countdownCount,
    int noteCount,
  ) {
    return '這份備份匯出於 $date，包含 $habitCount 個習慣、$checkInCount 筆打卡、$todoCount 個待辦、$countdownCount 個倒數日與 $noteCount 則每日一痕。\n\n匯入會永久取代目前所有資料，無法復原。';
  }

  @override
  String get importReplaceAction => '取代';

  @override
  String get importSuccessTitle => '備份已還原';

  @override
  String get importSuccessMessage => '習慣、打卡紀錄與設定已還原為備份內容。';

  @override
  String get backupFailedTitle => '發生問題';

  @override
  String get exportFailedMessage => '無法建立或分享備份檔案。';

  @override
  String get importInvalidMessage => '這個檔案不是有效的日痕備份，目前的資料未被更動。';

  @override
  String importUnsupportedVersionMessage(int version) {
    return '這份備份的格式版本為 $version，目前的 App 版本不支援。目前的資料未被更動。';
  }

  @override
  String get importUnreadableMessage => '無法讀取所選檔案，目前的資料未被更動。';

  @override
  String get importFailedMessage => '無法匯入這份備份，目前的資料未被更動。';

  @override
  String get selectHabitTitle => '尚未選擇習慣';

  @override
  String get selectHabitMessage => '從左邊列表選擇一個習慣，查看它的統計與月曆。';

  @override
  String get desktopSection => '桌面';

  @override
  String get closeToTrayLabel => '關閉時縮到系統匣';

  @override
  String get closeToTrayFooter =>
      '開啟時，關閉視窗會讓日痕繼續在系統匣執行，提醒才能跳出。要完全結束請從系統匣圖示選「結束」。';

  @override
  String get launchAtStartupLabel => '登入時自動啟動';

  @override
  String get notificationsDesktopFooter =>
      'Windows 版提醒在 App 執行中（包含縮在系統匣）才會跳出，完全結束 App 後不會提醒，建議保持「關閉時縮到系統匣」或「登入時自動啟動」開啟。若通知一直沒出現，請檢查 Windows 設定 → 系統 → 通知。';

  @override
  String get trayOpen => '開啟日痕';

  @override
  String get trayQuit => '結束';

  @override
  String get trayAllDone => '今天全部完成';

  @override
  String trayRemaining(int count) {
    return '今天還剩 $count 個';
  }

  @override
  String todayCompletedSummary(int completed, int total) {
    return '已完成 $completed/$total';
  }

  @override
  String get todayAllDoneSummary => '今天的都完成了';

  @override
  String get addFirstHabit => '新增第一個習慣';

  @override
  String get exampleHabitWater => '喝水';

  @override
  String get exampleHabitExercise => '運動';

  @override
  String get exampleHabitReading => '閱讀';

  @override
  String get viewAllHabits => '查看全部習慣';

  @override
  String reminderProgressBody(int remaining, int count, int target) {
    return '今天還差 $remaining 次（$count/$target）';
  }

  @override
  String get last7DaysLabel => '最近 7 天';

  @override
  String get weekdayDistributionLabel => '星期分布';

  @override
  String vsPrevious30Days(String delta) {
    return '與前 30 天相比 $delta';
  }

  @override
  String get aboutSection => '關於';

  @override
  String get versionLabel => '版本';

  @override
  String get keyboardShortcutsLabel => '鍵盤快捷鍵';

  @override
  String get shortcutNewHabit => '新增習慣';

  @override
  String get shortcutSwitchTab => '切換分頁';

  @override
  String get shortcutMoveSelection => '移動選取';

  @override
  String get shortcutCheckIn => '打卡';

  @override
  String get shortcutDecrement => '減少一次';

  @override
  String get shortcutBack => '返回／關閉';

  @override
  String get trayNewHabit => '新增習慣';

  @override
  String trayCheckInHabit(String name) {
    return '打卡：$name';
  }

  @override
  String get focusTab => '專注';

  @override
  String get focusSection => '專注計時';

  @override
  String get focusPresetsLabel => '時長';

  @override
  String focusMinutesUnit(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get focusCustom => '自訂';

  @override
  String get focusCustomTitle => '自訂時長';

  @override
  String get focusCustomHint => '分鐘（1–480）';

  @override
  String get focusStart => '開始專注';

  @override
  String get focusPause => '暫停';

  @override
  String get focusResume => '繼續';

  @override
  String get focusCancel => '結束';

  @override
  String get focusExtend => '+5 分鐘';

  @override
  String get focusLinkedHabit => '綁定習慣';

  @override
  String get focusNoHabit => '不綁定（休息／自由）';

  @override
  String get focusRunning => '專注中';

  @override
  String get focusPaused => '已暫停';

  @override
  String focusRemaining(String time) {
    return '剩 $time';
  }

  @override
  String get focusCompleteTitle => '專注完成';

  @override
  String focusCompleteBody(int minutes) {
    return '$minutes 分鐘完成，穩穩的。';
  }

  @override
  String focusTodayTotal(int minutes) {
    return '今天已專注 $minutes 分鐘';
  }

  @override
  String get focusRecent => '最近的專注';

  @override
  String get focusEmptyHint => '選一個時長開始。綁定習慣的話，完成會自動打卡。';

  @override
  String get startFocusForHabit => '開始專注';

  @override
  String get todosSection => '今日待辦';

  @override
  String get todoAddPlaceholder => '新增今天的待辦…';

  @override
  String get todoAdd => '新增待辦';

  @override
  String get todoEditTitle => '編輯待辦';

  @override
  String get todoTitleLabel => '待辦';

  @override
  String get todoPriorityLabel => '優先程度';

  @override
  String get todoPriorityLow => '低';

  @override
  String get todoPriorityNormal => '一般';

  @override
  String get todoPriorityHigh => '高';

  @override
  String get todoDueLabel => '日期';

  @override
  String get todoDueToday => '今天';

  @override
  String get todoDueTomorrow => '明天';

  @override
  String get todoOverdue => '已逾期';

  @override
  String get todoEmptyHint => '今天沒有待辦，在上方新增。';

  @override
  String get todoDeleteConfirmTitle => '刪除這個待辦？';

  @override
  String get countdownsSection => '倒數日';

  @override
  String get countdownAdd => '新增倒數日';

  @override
  String get countdownEditTitle => '編輯倒數日';

  @override
  String get countdownNewTitle => '新增倒數日';

  @override
  String get countdownTitleLabel => '標題';

  @override
  String get countdownTitlePlaceholder => '例如：考試日';

  @override
  String get countdownDateLabel => '日期';

  @override
  String get countdownAllDay => '全天';

  @override
  String get countdownTimeLabel => '時間';

  @override
  String get countdownRepeatYearly => '每年重複';

  @override
  String countdownDaysLeft(int days) {
    return '還有 $days 天';
  }

  @override
  String get countdownToday => '就是今天';

  @override
  String get countdownTomorrow => '明天';

  @override
  String countdownDaysAgo(int days) {
    return '已過 $days 天';
  }

  @override
  String get countdownEmptyHint => '還沒有倒數日，新增一個重要日期。';

  @override
  String get countdownArchive => '封存';

  @override
  String get countdownUnarchive => '取消封存';

  @override
  String get countdownDeleteConfirmTitle => '刪除這個倒數日？';

  @override
  String get shortcutNewTodo => '新增待辦（專注頁）';

  @override
  String get shortcutStartFocus => '前往專注頁';

  @override
  String trayFocusRemaining(String time) {
    return '專注中：剩 $time';
  }

  @override
  String trayFocusPaused(String time) {
    return '專注已暫停：剩 $time';
  }

  @override
  String get trayStartFocus25 => '開始 25 分鐘專注';

  @override
  String get reviewTab => '回顧';

  @override
  String get shortcutReview => '前往回顧';

  @override
  String get dailyNoteSection => '今日一痕';

  @override
  String get dailyNotePlaceholder => '為今天留一句話…';

  @override
  String get dailyNoteEmptyHint => '留一句話、選一個心情，三十秒就夠。';

  @override
  String get moodLabel => '心情';

  @override
  String get moodLow => '低落';

  @override
  String get moodTired => '疲累';

  @override
  String get moodCalm => '平穩';

  @override
  String get moodFocused => '專注';

  @override
  String get moodBright => '開心';

  @override
  String get energyLabel => '精力';

  @override
  String get dailyNoteHistory => '最近的日痕';

  @override
  String get dailyNoteEditTitle => '編輯日痕';

  @override
  String get dailyNoteDeleteConfirmTitle => '刪除這則日痕？';

  @override
  String reviewWeekOf(String date) {
    return '$date 那一週';
  }

  @override
  String get reviewPreviousWeek => '上一週';

  @override
  String get reviewNextWeek => '下一週';

  @override
  String get reviewCompletion => '習慣完成率';

  @override
  String get reviewFocusTime => '專注時間';

  @override
  String get reviewTodosDone => '完成待辦';

  @override
  String get reviewMarks => '每日一痕';

  @override
  String reviewVsPrevious(String delta) {
    return '與上一週相比 $delta';
  }

  @override
  String get reviewMoodDistribution => '本週心情';

  @override
  String get reviewNotesThisWeek => '本週的日痕';

  @override
  String get reviewReflectionLabel => '本週反思';

  @override
  String get reviewReflectionPlaceholder => '為這一週留幾句話…';

  @override
  String get reviewOverviewTitle => '各習慣近 30 天';

  @override
  String get reviewWeekdayTitle => '星期分布（近 90 天）';

  @override
  String get reviewYearPixels => '年度像素圖';

  @override
  String get reviewModeMood => '心情';

  @override
  String get reviewModeCompletion => '完成率';

  @override
  String get reviewModeFocus => '專注';

  @override
  String get reviewPreviousYear => '上一年';

  @override
  String get reviewNextYear => '下一年';

  @override
  String reviewDayHabits(int completed, int scheduled) {
    return '習慣 $completed/$scheduled';
  }

  @override
  String reviewDayFocus(int minutes) {
    return '專注 $minutes 分鐘';
  }

  @override
  String reviewDayTodos(int count) {
    return '完成待辦 $count';
  }

  @override
  String get reviewNoData => '還沒有資料，日子過去就會慢慢累積。';

  @override
  String get exportSection => '匯出資料';

  @override
  String get exportCheckInsCsv => '打卡紀錄（CSV）';

  @override
  String get exportFocusCsv => '專注紀錄（CSV）';

  @override
  String get exportTodosCsv => '待辦（CSV）';

  @override
  String get exportDailyNotesCsv => '每日一痕（CSV）';

  @override
  String get exportWeekMarkdown => '本週回顧（Markdown）';

  @override
  String get exportDailyNotesMarkdown => '每日一痕（Markdown）';

  @override
  String get exportFooter =>
      'CSV 與 Markdown 是給閱讀與分析用的，無法匯入還原；還原請保留上方的 JSON 備份。';

  @override
  String get exportDataFailedMessage => '匯出檔案無法建立或分享。';

  @override
  String get backupFooterV3 =>
      '匯出會把習慣、打卡、專注紀錄、待辦、倒數日、每日一痕與設定存成 JSON 檔（格式 v3）。匯入會整包取代目前資料；v1、v2 備份仍可匯入。';

  @override
  String get hotkeyLabel => '全域快速記錄快捷鍵';

  @override
  String get hotkeyFooter => '在任何程式按下快捷鍵，開啟快速記錄（待辦、每日一痕、打卡、專注）。';

  @override
  String get hotkeyRecord => '錄製快捷鍵';

  @override
  String get hotkeyRecordHint => '按下新的組合鍵（需含 Ctrl、Alt 或 Win），Esc 取消。';

  @override
  String get hotkeyConflict => '這個組合已被其他程式占用，請換一個。';

  @override
  String get hotkeyRegistered => '已啟用';

  @override
  String get hotkeyDisabledStatus => '已停用';

  @override
  String get quickCaptureTitle => '快速記錄';

  @override
  String get quickCaptureTodo => '待辦';

  @override
  String get quickCaptureMark => '每日一痕';

  @override
  String get quickCaptureCheckIn => '打卡';

  @override
  String get quickCaptureFocus => '專注';

  @override
  String get quickCaptureTodoHint => '輸入待辦，按 Enter 儲存';

  @override
  String get quickCaptureMarkHint => '今天留一句，按 Enter 儲存';

  @override
  String get quickCaptureAllDone => '今天的習慣都完成了。';

  @override
  String quickCaptureStartFocus(int minutes) {
    return '開始 $minutes 分鐘專注';
  }

  @override
  String get trayMiniPanel => '迷你面板';

  @override
  String get trayQuickCapture => '快速記錄';

  @override
  String get miniPanelOpenApp => '開啟 Daymark';

  @override
  String get miniPanelToday => '今天';

  @override
  String get miniPanelNoTodos => '沒有待辦';

  @override
  String get autoBackupSection => '自動備份與資料夾同步';

  @override
  String get autoBackupLabel => '自動備份';

  @override
  String get autoBackupFolder => '備份資料夾';

  @override
  String get autoBackupChooseFolder => '選擇資料夾';

  @override
  String get autoBackupNoFolder => '尚未選擇';

  @override
  String get autoBackupFrequencyLabel => '頻率';

  @override
  String get autoBackupDaily => '每天';

  @override
  String get autoBackupWeekly => '每週';

  @override
  String get autoBackupRetentionLabel => '保留份數';

  @override
  String get autoBackupNow => '立即備份';

  @override
  String autoBackupLast(String time) {
    return '上次備份 $time';
  }

  @override
  String get autoBackupNever => '尚未備份';

  @override
  String autoBackupFailed(String error) {
    return '上次備份失敗：$error';
  }

  @override
  String get autoBackupFooter =>
      '備份寫入你選的資料夾（可用 OneDrive／Google Drive 同步資料夾）。若資料夾出現其他裝置較新的備份，Daymark 只會提示，絕不自動覆蓋。';

  @override
  String get syncPromptTitle => '發現較新的備份';

  @override
  String syncPromptBody(String file, String date, int habits) {
    return '資料夾中有 $file（$date 匯出，含 $habits 個習慣）。匯入會整包取代目前資料，要匯入嗎？';
  }

  @override
  String get syncPromptImport => '匯入';

  @override
  String get syncPromptLater => '稍後';

  @override
  String get syncPromptDismiss => '不要再提示這個檔案';

  @override
  String get syncImported => '已匯入資料夾備份。';

  @override
  String get syncImportFailed => '匯入失敗，目前資料未被更動。';

  @override
  String get shortcutQuickCapture => '快速記錄（全域）';

  @override
  String checkInSemanticLabel(String name, int count, int target) {
    return '$name，打卡，目前 $count/$target';
  }

  @override
  String decrementSemanticLabel(String name) {
    return '$name，減少一次打卡';
  }

  @override
  String get colorNameBlue => '藍色';

  @override
  String get colorNameGreen => '綠色';

  @override
  String get colorNameTeal => '青色';

  @override
  String get colorNameOrange => '橘色';

  @override
  String get colorNamePink => '粉紅色';

  @override
  String get colorNamePurple => '紫色';

  @override
  String get colorNameIndigo => '靛色';

  @override
  String get colorNameBrown => '棕色';

  @override
  String get weekdayFull1 => '星期一';

  @override
  String get weekdayFull2 => '星期二';

  @override
  String get weekdayFull3 => '星期三';

  @override
  String get weekdayFull4 => '星期四';

  @override
  String get weekdayFull5 => '星期五';

  @override
  String get weekdayFull6 => '星期六';

  @override
  String get weekdayFull7 => '星期日';

  @override
  String get weekdayMedium1 => '一';

  @override
  String get weekdayMedium2 => '二';

  @override
  String get weekdayMedium3 => '三';

  @override
  String get weekdayMedium4 => '四';

  @override
  String get weekdayMedium5 => '五';

  @override
  String get weekdayMedium6 => '六';

  @override
  String get weekdayMedium7 => '日';

  @override
  String get stepperDecreaseLabel => '減少每日目標';

  @override
  String get stepperIncreaseLabel => '增加每日目標';

  @override
  String dailyTargetSemanticLabel(int count) {
    return '每日目標，$count';
  }

  @override
  String calendarDaySemanticLabel(String date, String status) {
    return '$date，$status';
  }

  @override
  String get habitNameRequiredHint => '請輸入習慣名稱。';

  @override
  String reminderExplanation(String time) {
    return '開啟後每天 $time 提醒你。';
  }

  @override
  String get addNoteLabel => '加入備註';

  @override
  String get exportSuccessTitle => '匯出完成';

  @override
  String exportSuccessMessage(String fileName) {
    return '已匯出到 $fileName。';
  }

  @override
  String lastExportLabel(String date) {
    return '上次匯出 $date';
  }

  @override
  String get lastExportNever => '尚未匯出過';

  @override
  String get moveToTopLabel => '移到最上';

  @override
  String allHabitRate30(int percent) {
    return '近 30 天 $percent%';
  }

  @override
  String dayDetailTarget(int target) {
    return '當天目標 $target 次';
  }

  @override
  String get onboardingWelcomeTitle => '歡迎使用日痕';

  @override
  String get onboardingWelcomeMessage => '一天一痕，慢慢累積。先建立你的第一個習慣。';

  @override
  String get onboardingSkip => '略過';

  @override
  String get calendarLegendCompleted => '完成';

  @override
  String get calendarLegendPartial => '部分完成';

  @override
  String get calendarLegendMissed => '未完成';

  @override
  String get calendarLegendRest => '休息';

  @override
  String get commandPaletteTitle => '命令面板';

  @override
  String get commandPaletteHint => '搜尋命令…';

  @override
  String get commandPaletteEmpty => '沒有符合的命令';

  @override
  String get commandGoTo => '前往';

  @override
  String get commandCheckIn => '打卡';

  @override
  String get commandOpenHabit => '開啟習慣';

  @override
  String get commandNewTodo => '新增待辦…';

  @override
  String get commandTodoHint => '輸入待辦內容，Enter 新增';

  @override
  String get commandStartFocus => '開始專注';

  @override
  String get commandMinutes => '分鐘';

  @override
  String get commandExportBackup => '匯出備份';

  @override
  String get commandToggleTheme => '切換主題';

  @override
  String get commandToggleLanguage => '切換語言';

  @override
  String get shortcutCommandPalette => '命令面板';

  @override
  String get commandPaletteSettingsHint => 'Ctrl+K 開啟命令面板';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => '日痕 Daymark';

  @override
  String get habitsTab => '習慣';

  @override
  String get settingsTab => '設定';

  @override
  String get habitsEmptyTitle => '還沒有習慣';

  @override
  String get habitsEmptyMessage => '點右上角的 + 新增你的第一個習慣。';

  @override
  String get todayEmptyTitle => '今天沒有排定的習慣';

  @override
  String get todayEmptyMessage => '好好休息。所有習慣都在「全部」列表裡。';

  @override
  String get todaySegment => '今日';

  @override
  String get allSegment => '全部';

  @override
  String get addHabit => '新增習慣';

  @override
  String get newHabitTitle => '新增習慣';

  @override
  String get editHabitTitle => '編輯習慣';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get habitNameLabel => '名稱';

  @override
  String get habitNamePlaceholder => '例如：讀 10 頁書';

  @override
  String get habitNoteLabel => '備註';

  @override
  String get habitNotePlaceholder => '選填';

  @override
  String get colorLabel => '顏色';

  @override
  String get dailyTargetLabel => '每日目標';

  @override
  String targetPerDay(int count) {
    return '每天 $count 次';
  }

  @override
  String get scheduleLabel => '排程';

  @override
  String get scheduleRequiredHint => '至少選一天。';

  @override
  String get everyDay => '每天';

  @override
  String get weekdaysPreset => '平日';

  @override
  String get weekendsPreset => '週末';

  @override
  String get reminderLabel => '提醒';

  @override
  String get reminderTimeLabel => '時間';

  @override
  String get deleteHabit => '刪除習慣';

  @override
  String get deleteHabitConfirmTitle => '要刪除這個習慣嗎？';

  @override
  String get deleteHabitConfirmMessage => '這個習慣和它的全部打卡紀錄都會被永久刪除，無法復原。';

  @override
  String get checkInAction => '打卡';

  @override
  String get decrementAction => '減少一次打卡';

  @override
  String get loadErrorMessage => '載入習慣時發生問題。';

  @override
  String get weekdayShort1 => '一';

  @override
  String get weekdayShort2 => '二';

  @override
  String get weekdayShort3 => '三';

  @override
  String get weekdayShort4 => '四';

  @override
  String get weekdayShort5 => '五';

  @override
  String get weekdayShort6 => '六';

  @override
  String get weekdayShort7 => '日';

  @override
  String weekdaySummaryItem(String day) {
    return '週$day';
  }

  @override
  String get appearanceSection => '外觀';

  @override
  String get themeModeLabel => '主題';

  @override
  String get themeSystem => '系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColorLabel => '主題色';

  @override
  String get accentBlue => '藍色';

  @override
  String get accentGreen => '綠色';

  @override
  String get accentOrange => '橘色';

  @override
  String get accentPurple => '紫色';

  @override
  String get accentPink => '粉紅色';

  @override
  String get languageLabel => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get reminderNotificationBody => '該打卡了。';

  @override
  String get reminderChannelName => '習慣提醒';

  @override
  String get notificationsSection => '通知';

  @override
  String get notificationsPermissionLabel => '提醒通知';

  @override
  String get notificationsEnabled => '已開啟';

  @override
  String get notificationsDisabled => '已關閉';

  @override
  String get notificationsUnavailable => '桌面版不支援';

  @override
  String get notificationsOpenSettings => '開啟設定';

  @override
  String get notificationPermissionDeniedTitle => '通知未開啟';

  @override
  String get notificationPermissionDeniedMessage =>
      '習慣已儲存，但要到系統設定允許日痕的通知，提醒才會出現。';

  @override
  String get ok => '好';

  @override
  String get edit => '編輯';

  @override
  String get done => '完成';

  @override
  String get reorderAction => '重新排序';

  @override
  String get reorderFailedTitle => '無法儲存新的排序';

  @override
  String get reorderFailedMessage => '習慣已回到原本的順序。';

  @override
  String get statisticsSection => '統計';

  @override
  String get completionRateLabel => '完成率';

  @override
  String get last30DaysLabel => '最近 30 天';

  @override
  String get allTimeLabel => '全部期間';

  @override
  String get completedDaysLabel => '完成天數';

  @override
  String get totalCheckInsLabel => '總打卡次數';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get dayStatusCompleted => '已完成';

  @override
  String get dayStatusPartial => '進行中';

  @override
  String get dayStatusMissed => '未完成';

  @override
  String get dayStatusRest => '休息日';

  @override
  String get dayStatusTodayPending => '今天還沒打卡';

  @override
  String get dayStatusFuture => '尚未到來';

  @override
  String get dayStatusBeforeCreation => '習慣建立之前';

  @override
  String get backupSection => '備份';

  @override
  String get exportBackup => '匯出備份';

  @override
  String get importBackup => '匯入備份';

  @override
  String get backupFooter => '匯出會把所有習慣、打卡紀錄與設定存成 JSON 檔案。匯入會以備份內容取代目前的全部資料。';

  @override
  String get importConfirmTitle => '取代全部資料？';

  @override
  String importConfirmMessage(
    String date,
    int habitCount,
    int checkInCount,
    int todoCount,
    int countdownCount,
    int noteCount,
  ) {
    return '這份備份匯出於 $date，包含 $habitCount 個習慣、$checkInCount 筆打卡、$todoCount 個待辦、$countdownCount 個倒數日與 $noteCount 則每日一痕。\n\n匯入會永久取代目前所有資料，無法復原。';
  }

  @override
  String get importReplaceAction => '取代';

  @override
  String get importSuccessTitle => '備份已還原';

  @override
  String get importSuccessMessage => '習慣、打卡紀錄與設定已還原為備份內容。';

  @override
  String get backupFailedTitle => '發生問題';

  @override
  String get exportFailedMessage => '無法建立或分享備份檔案。';

  @override
  String get importInvalidMessage => '這個檔案不是有效的日痕備份，目前的資料未被更動。';

  @override
  String importUnsupportedVersionMessage(int version) {
    return '這份備份的格式版本為 $version，目前的 App 版本不支援。目前的資料未被更動。';
  }

  @override
  String get importUnreadableMessage => '無法讀取所選檔案，目前的資料未被更動。';

  @override
  String get importFailedMessage => '無法匯入這份備份，目前的資料未被更動。';

  @override
  String get selectHabitTitle => '尚未選擇習慣';

  @override
  String get selectHabitMessage => '從左邊列表選擇一個習慣，查看它的統計與月曆。';

  @override
  String get desktopSection => '桌面';

  @override
  String get closeToTrayLabel => '關閉時縮到系統匣';

  @override
  String get closeToTrayFooter =>
      '開啟時，關閉視窗會讓日痕繼續在系統匣執行，提醒才能跳出。要完全結束請從系統匣圖示選「結束」。';

  @override
  String get launchAtStartupLabel => '登入時自動啟動';

  @override
  String get notificationsDesktopFooter =>
      'Windows 版提醒在 App 執行中（包含縮在系統匣）才會跳出，完全結束 App 後不會提醒，建議保持「關閉時縮到系統匣」或「登入時自動啟動」開啟。若通知一直沒出現，請檢查 Windows 設定 → 系統 → 通知。';

  @override
  String get trayOpen => '開啟日痕';

  @override
  String get trayQuit => '結束';

  @override
  String get trayAllDone => '今天全部完成';

  @override
  String trayRemaining(int count) {
    return '今天還剩 $count 個';
  }

  @override
  String todayCompletedSummary(int completed, int total) {
    return '已完成 $completed/$total';
  }

  @override
  String get todayAllDoneSummary => '今天的都完成了';

  @override
  String get addFirstHabit => '新增第一個習慣';

  @override
  String get exampleHabitWater => '喝水';

  @override
  String get exampleHabitExercise => '運動';

  @override
  String get exampleHabitReading => '閱讀';

  @override
  String get viewAllHabits => '查看全部習慣';

  @override
  String reminderProgressBody(int remaining, int count, int target) {
    return '今天還差 $remaining 次（$count/$target）';
  }

  @override
  String get last7DaysLabel => '最近 7 天';

  @override
  String get weekdayDistributionLabel => '星期分布';

  @override
  String vsPrevious30Days(String delta) {
    return '與前 30 天相比 $delta';
  }

  @override
  String get aboutSection => '關於';

  @override
  String get versionLabel => '版本';

  @override
  String get keyboardShortcutsLabel => '鍵盤快捷鍵';

  @override
  String get shortcutNewHabit => '新增習慣';

  @override
  String get shortcutSwitchTab => '切換分頁';

  @override
  String get shortcutMoveSelection => '移動選取';

  @override
  String get shortcutCheckIn => '打卡';

  @override
  String get shortcutDecrement => '減少一次';

  @override
  String get shortcutBack => '返回／關閉';

  @override
  String get trayNewHabit => '新增習慣';

  @override
  String trayCheckInHabit(String name) {
    return '打卡：$name';
  }

  @override
  String get focusTab => '專注';

  @override
  String get focusSection => '專注計時';

  @override
  String get focusPresetsLabel => '時長';

  @override
  String focusMinutesUnit(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get focusCustom => '自訂';

  @override
  String get focusCustomTitle => '自訂時長';

  @override
  String get focusCustomHint => '分鐘（1–480）';

  @override
  String get focusStart => '開始專注';

  @override
  String get focusPause => '暫停';

  @override
  String get focusResume => '繼續';

  @override
  String get focusCancel => '結束';

  @override
  String get focusExtend => '+5 分鐘';

  @override
  String get focusLinkedHabit => '綁定習慣';

  @override
  String get focusNoHabit => '不綁定（休息／自由）';

  @override
  String get focusRunning => '專注中';

  @override
  String get focusPaused => '已暫停';

  @override
  String focusRemaining(String time) {
    return '剩 $time';
  }

  @override
  String get focusCompleteTitle => '專注完成';

  @override
  String focusCompleteBody(int minutes) {
    return '$minutes 分鐘完成，穩穩的。';
  }

  @override
  String focusTodayTotal(int minutes) {
    return '今天已專注 $minutes 分鐘';
  }

  @override
  String get focusRecent => '最近的專注';

  @override
  String get focusEmptyHint => '選一個時長開始。綁定習慣的話，完成會自動打卡。';

  @override
  String get startFocusForHabit => '開始專注';

  @override
  String get todosSection => '今日待辦';

  @override
  String get todoAddPlaceholder => '新增今天的待辦…';

  @override
  String get todoAdd => '新增待辦';

  @override
  String get todoEditTitle => '編輯待辦';

  @override
  String get todoTitleLabel => '待辦';

  @override
  String get todoPriorityLabel => '優先程度';

  @override
  String get todoPriorityLow => '低';

  @override
  String get todoPriorityNormal => '一般';

  @override
  String get todoPriorityHigh => '高';

  @override
  String get todoDueLabel => '日期';

  @override
  String get todoDueToday => '今天';

  @override
  String get todoDueTomorrow => '明天';

  @override
  String get todoOverdue => '已逾期';

  @override
  String get todoEmptyHint => '今天沒有待辦，在上方新增。';

  @override
  String get todoDeleteConfirmTitle => '刪除這個待辦？';

  @override
  String get countdownsSection => '倒數日';

  @override
  String get countdownAdd => '新增倒數日';

  @override
  String get countdownEditTitle => '編輯倒數日';

  @override
  String get countdownNewTitle => '新增倒數日';

  @override
  String get countdownTitleLabel => '標題';

  @override
  String get countdownTitlePlaceholder => '例如：考試日';

  @override
  String get countdownDateLabel => '日期';

  @override
  String get countdownAllDay => '全天';

  @override
  String get countdownTimeLabel => '時間';

  @override
  String get countdownRepeatYearly => '每年重複';

  @override
  String countdownDaysLeft(int days) {
    return '還有 $days 天';
  }

  @override
  String get countdownToday => '就是今天';

  @override
  String get countdownTomorrow => '明天';

  @override
  String countdownDaysAgo(int days) {
    return '已過 $days 天';
  }

  @override
  String get countdownEmptyHint => '還沒有倒數日，新增一個重要日期。';

  @override
  String get countdownArchive => '封存';

  @override
  String get countdownUnarchive => '取消封存';

  @override
  String get countdownDeleteConfirmTitle => '刪除這個倒數日？';

  @override
  String get shortcutNewTodo => '新增待辦（專注頁）';

  @override
  String get shortcutStartFocus => '前往專注頁';

  @override
  String trayFocusRemaining(String time) {
    return '專注中：剩 $time';
  }

  @override
  String trayFocusPaused(String time) {
    return '專注已暫停：剩 $time';
  }

  @override
  String get trayStartFocus25 => '開始 25 分鐘專注';

  @override
  String get reviewTab => '回顧';

  @override
  String get shortcutReview => '前往回顧';

  @override
  String get dailyNoteSection => '今日一痕';

  @override
  String get dailyNotePlaceholder => '為今天留一句話…';

  @override
  String get dailyNoteEmptyHint => '留一句話、選一個心情，三十秒就夠。';

  @override
  String get moodLabel => '心情';

  @override
  String get moodLow => '低落';

  @override
  String get moodTired => '疲累';

  @override
  String get moodCalm => '平穩';

  @override
  String get moodFocused => '專注';

  @override
  String get moodBright => '開心';

  @override
  String get energyLabel => '精力';

  @override
  String get dailyNoteHistory => '最近的日痕';

  @override
  String get dailyNoteEditTitle => '編輯日痕';

  @override
  String get dailyNoteDeleteConfirmTitle => '刪除這則日痕？';

  @override
  String reviewWeekOf(String date) {
    return '$date 那一週';
  }

  @override
  String get reviewPreviousWeek => '上一週';

  @override
  String get reviewNextWeek => '下一週';

  @override
  String get reviewCompletion => '習慣完成率';

  @override
  String get reviewFocusTime => '專注時間';

  @override
  String get reviewTodosDone => '完成待辦';

  @override
  String get reviewMarks => '每日一痕';

  @override
  String reviewVsPrevious(String delta) {
    return '與上一週相比 $delta';
  }

  @override
  String get reviewMoodDistribution => '本週心情';

  @override
  String get reviewNotesThisWeek => '本週的日痕';

  @override
  String get reviewReflectionLabel => '本週反思';

  @override
  String get reviewReflectionPlaceholder => '為這一週留幾句話…';

  @override
  String get reviewOverviewTitle => '各習慣近 30 天';

  @override
  String get reviewWeekdayTitle => '星期分布（近 90 天）';

  @override
  String get reviewYearPixels => '年度像素圖';

  @override
  String get reviewModeMood => '心情';

  @override
  String get reviewModeCompletion => '完成率';

  @override
  String get reviewModeFocus => '專注';

  @override
  String get reviewPreviousYear => '上一年';

  @override
  String get reviewNextYear => '下一年';

  @override
  String reviewDayHabits(int completed, int scheduled) {
    return '習慣 $completed/$scheduled';
  }

  @override
  String reviewDayFocus(int minutes) {
    return '專注 $minutes 分鐘';
  }

  @override
  String reviewDayTodos(int count) {
    return '完成待辦 $count';
  }

  @override
  String get reviewNoData => '還沒有資料，日子過去就會慢慢累積。';

  @override
  String get exportSection => '匯出資料';

  @override
  String get exportCheckInsCsv => '打卡紀錄（CSV）';

  @override
  String get exportFocusCsv => '專注紀錄（CSV）';

  @override
  String get exportTodosCsv => '待辦（CSV）';

  @override
  String get exportDailyNotesCsv => '每日一痕（CSV）';

  @override
  String get exportWeekMarkdown => '本週回顧（Markdown）';

  @override
  String get exportDailyNotesMarkdown => '每日一痕（Markdown）';

  @override
  String get exportFooter =>
      'CSV 與 Markdown 是給閱讀與分析用的，無法匯入還原；還原請保留上方的 JSON 備份。';

  @override
  String get exportDataFailedMessage => '匯出檔案無法建立或分享。';

  @override
  String get backupFooterV3 =>
      '匯出會把習慣、打卡、專注紀錄、待辦、倒數日、每日一痕與設定存成 JSON 檔（格式 v3）。匯入會整包取代目前資料；v1、v2 備份仍可匯入。';

  @override
  String get hotkeyLabel => '全域快速記錄快捷鍵';

  @override
  String get hotkeyFooter => '在任何程式按下快捷鍵，開啟快速記錄（待辦、每日一痕、打卡、專注）。';

  @override
  String get hotkeyRecord => '錄製快捷鍵';

  @override
  String get hotkeyRecordHint => '按下新的組合鍵（需含 Ctrl、Alt 或 Win），Esc 取消。';

  @override
  String get hotkeyConflict => '這個組合已被其他程式占用，請換一個。';

  @override
  String get hotkeyRegistered => '已啟用';

  @override
  String get hotkeyDisabledStatus => '已停用';

  @override
  String get quickCaptureTitle => '快速記錄';

  @override
  String get quickCaptureTodo => '待辦';

  @override
  String get quickCaptureMark => '每日一痕';

  @override
  String get quickCaptureCheckIn => '打卡';

  @override
  String get quickCaptureFocus => '專注';

  @override
  String get quickCaptureTodoHint => '輸入待辦，按 Enter 儲存';

  @override
  String get quickCaptureMarkHint => '今天留一句，按 Enter 儲存';

  @override
  String get quickCaptureAllDone => '今天的習慣都完成了。';

  @override
  String quickCaptureStartFocus(int minutes) {
    return '開始 $minutes 分鐘專注';
  }

  @override
  String get trayMiniPanel => '迷你面板';

  @override
  String get trayQuickCapture => '快速記錄';

  @override
  String get miniPanelOpenApp => '開啟 Daymark';

  @override
  String get miniPanelToday => '今天';

  @override
  String get miniPanelNoTodos => '沒有待辦';

  @override
  String get autoBackupSection => '自動備份與資料夾同步';

  @override
  String get autoBackupLabel => '自動備份';

  @override
  String get autoBackupFolder => '備份資料夾';

  @override
  String get autoBackupChooseFolder => '選擇資料夾';

  @override
  String get autoBackupNoFolder => '尚未選擇';

  @override
  String get autoBackupFrequencyLabel => '頻率';

  @override
  String get autoBackupDaily => '每天';

  @override
  String get autoBackupWeekly => '每週';

  @override
  String get autoBackupRetentionLabel => '保留份數';

  @override
  String get autoBackupNow => '立即備份';

  @override
  String autoBackupLast(String time) {
    return '上次備份 $time';
  }

  @override
  String get autoBackupNever => '尚未備份';

  @override
  String autoBackupFailed(String error) {
    return '上次備份失敗：$error';
  }

  @override
  String get autoBackupFooter =>
      '備份寫入你選的資料夾（可用 OneDrive／Google Drive 同步資料夾）。若資料夾出現其他裝置較新的備份，Daymark 只會提示，絕不自動覆蓋。';

  @override
  String get syncPromptTitle => '發現較新的備份';

  @override
  String syncPromptBody(String file, String date, int habits) {
    return '資料夾中有 $file（$date 匯出，含 $habits 個習慣）。匯入會整包取代目前資料，要匯入嗎？';
  }

  @override
  String get syncPromptImport => '匯入';

  @override
  String get syncPromptLater => '稍後';

  @override
  String get syncPromptDismiss => '不要再提示這個檔案';

  @override
  String get syncImported => '已匯入資料夾備份。';

  @override
  String get syncImportFailed => '匯入失敗，目前資料未被更動。';

  @override
  String get shortcutQuickCapture => '快速記錄（全域）';

  @override
  String checkInSemanticLabel(String name, int count, int target) {
    return '$name，打卡，目前 $count/$target';
  }

  @override
  String decrementSemanticLabel(String name) {
    return '$name，減少一次打卡';
  }

  @override
  String get colorNameBlue => '藍色';

  @override
  String get colorNameGreen => '綠色';

  @override
  String get colorNameTeal => '青色';

  @override
  String get colorNameOrange => '橘色';

  @override
  String get colorNamePink => '粉紅色';

  @override
  String get colorNamePurple => '紫色';

  @override
  String get colorNameIndigo => '靛色';

  @override
  String get colorNameBrown => '棕色';

  @override
  String get weekdayFull1 => '星期一';

  @override
  String get weekdayFull2 => '星期二';

  @override
  String get weekdayFull3 => '星期三';

  @override
  String get weekdayFull4 => '星期四';

  @override
  String get weekdayFull5 => '星期五';

  @override
  String get weekdayFull6 => '星期六';

  @override
  String get weekdayFull7 => '星期日';

  @override
  String get weekdayMedium1 => '一';

  @override
  String get weekdayMedium2 => '二';

  @override
  String get weekdayMedium3 => '三';

  @override
  String get weekdayMedium4 => '四';

  @override
  String get weekdayMedium5 => '五';

  @override
  String get weekdayMedium6 => '六';

  @override
  String get weekdayMedium7 => '日';

  @override
  String get stepperDecreaseLabel => '減少每日目標';

  @override
  String get stepperIncreaseLabel => '增加每日目標';

  @override
  String dailyTargetSemanticLabel(int count) {
    return '每日目標，$count';
  }

  @override
  String calendarDaySemanticLabel(String date, String status) {
    return '$date，$status';
  }

  @override
  String get habitNameRequiredHint => '請輸入習慣名稱。';

  @override
  String reminderExplanation(String time) {
    return '開啟後每天 $time 提醒你。';
  }

  @override
  String get addNoteLabel => '加入備註';

  @override
  String get exportSuccessTitle => '匯出完成';

  @override
  String exportSuccessMessage(String fileName) {
    return '已匯出到 $fileName。';
  }

  @override
  String lastExportLabel(String date) {
    return '上次匯出 $date';
  }

  @override
  String get lastExportNever => '尚未匯出過';

  @override
  String get moveToTopLabel => '移到最上';

  @override
  String allHabitRate30(int percent) {
    return '近 30 天 $percent%';
  }

  @override
  String dayDetailTarget(int target) {
    return '當天目標 $target 次';
  }

  @override
  String get onboardingWelcomeTitle => '歡迎使用日痕';

  @override
  String get onboardingWelcomeMessage => '一天一痕，慢慢累積。先建立你的第一個習慣。';

  @override
  String get onboardingSkip => '略過';

  @override
  String get calendarLegendCompleted => '完成';

  @override
  String get calendarLegendPartial => '部分完成';

  @override
  String get calendarLegendMissed => '未完成';

  @override
  String get calendarLegendRest => '休息';

  @override
  String get commandPaletteTitle => '命令面板';

  @override
  String get commandPaletteHint => '搜尋命令…';

  @override
  String get commandPaletteEmpty => '沒有符合的命令';

  @override
  String get commandGoTo => '前往';

  @override
  String get commandCheckIn => '打卡';

  @override
  String get commandOpenHabit => '開啟習慣';

  @override
  String get commandNewTodo => '新增待辦…';

  @override
  String get commandTodoHint => '輸入待辦內容，Enter 新增';

  @override
  String get commandStartFocus => '開始專注';

  @override
  String get commandMinutes => '分鐘';

  @override
  String get commandExportBackup => '匯出備份';

  @override
  String get commandToggleTheme => '切換主題';

  @override
  String get commandToggleLanguage => '切換語言';

  @override
  String get shortcutCommandPalette => '命令面板';

  @override
  String get commandPaletteSettingsHint => 'Ctrl+K 開啟命令面板';
}
