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
  String importConfirmMessage(String date, int habitCount, int checkInCount) {
    return '這份備份匯出於 $date，包含 $habitCount 個習慣與 $checkInCount 筆打卡紀錄。\n\n匯入後，目前的習慣、打卡紀錄與設定都會被永久取代，無法復原。';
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
  String importConfirmMessage(String date, int habitCount, int checkInCount) {
    return '這份備份匯出於 $date，包含 $habitCount 個習慣與 $checkInCount 筆打卡紀錄。\n\n匯入後，目前的習慣、打卡紀錄與設定都會被永久取代，無法復原。';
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
}
