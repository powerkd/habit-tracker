// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Daymark';

  @override
  String get habitsTab => 'Habits';

  @override
  String get settingsTab => 'Settings';

  @override
  String get habitsEmptyTitle => 'No habits yet';

  @override
  String get habitsEmptyMessage => 'Add your first habit with the + button.';

  @override
  String get todayEmptyTitle => 'Nothing scheduled today';

  @override
  String get todayEmptyMessage =>
      'Enjoy your rest day. Your habits are in the All list.';

  @override
  String get todaySegment => 'Today';

  @override
  String get allSegment => 'All';

  @override
  String get addHabit => 'Add habit';

  @override
  String get newHabitTitle => 'New Habit';

  @override
  String get editHabitTitle => 'Edit Habit';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get habitNameLabel => 'Name';

  @override
  String get habitNamePlaceholder => 'e.g. Read 10 pages';

  @override
  String get habitNoteLabel => 'Note';

  @override
  String get habitNotePlaceholder => 'Optional';

  @override
  String get colorLabel => 'Color';

  @override
  String get dailyTargetLabel => 'Daily target';

  @override
  String targetPerDay(int count) {
    return '$count× a day';
  }

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get scheduleRequiredHint => 'Pick at least one day.';

  @override
  String get everyDay => 'Every day';

  @override
  String get weekdaysPreset => 'Weekdays';

  @override
  String get weekendsPreset => 'Weekends';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderTimeLabel => 'Time';

  @override
  String get deleteHabit => 'Delete Habit';

  @override
  String get deleteHabitConfirmTitle => 'Delete this habit?';

  @override
  String get deleteHabitConfirmMessage =>
      'The habit and all of its check-in records will be permanently deleted. This cannot be undone.';

  @override
  String get checkInAction => 'Check in';

  @override
  String get decrementAction => 'Remove one check-in';

  @override
  String get loadErrorMessage => 'Something went wrong loading your habits.';

  @override
  String get weekdayShort1 => 'M';

  @override
  String get weekdayShort2 => 'T';

  @override
  String get weekdayShort3 => 'W';

  @override
  String get weekdayShort4 => 'T';

  @override
  String get weekdayShort5 => 'F';

  @override
  String get weekdayShort6 => 'S';

  @override
  String get weekdayShort7 => 'S';

  @override
  String weekdaySummaryItem(String day) {
    return '$day';
  }

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeModeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accentColorLabel => 'Accent color';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentPurple => 'Purple';

  @override
  String get accentPink => 'Pink';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get reminderNotificationBody => 'Time to check in.';

  @override
  String get reminderChannelName => 'Habit reminders';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsPermissionLabel => 'Reminder notifications';

  @override
  String get notificationsEnabled => 'On';

  @override
  String get notificationsDisabled => 'Off';

  @override
  String get notificationsUnavailable => 'Unavailable on desktop';

  @override
  String get notificationsOpenSettings => 'Open Settings';

  @override
  String get notificationPermissionDeniedTitle => 'Notifications are off';

  @override
  String get notificationPermissionDeniedMessage =>
      'Your habit was saved, but reminders will not appear until notifications are allowed for Daymark in system Settings.';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get reorderAction => 'Reorder';

  @override
  String get reorderFailedTitle => 'Couldn\'t save the new order';

  @override
  String get reorderFailedMessage =>
      'Your habits are back in their previous order.';

  @override
  String get statisticsSection => 'Statistics';

  @override
  String get completionRateLabel => 'Completion rate';

  @override
  String get last30DaysLabel => 'Last 30 days';

  @override
  String get allTimeLabel => 'All time';

  @override
  String get completedDaysLabel => 'Completed days';

  @override
  String get totalCheckInsLabel => 'Total check-ins';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get dayStatusCompleted => 'Completed';

  @override
  String get dayStatusPartial => 'In progress';

  @override
  String get dayStatusMissed => 'Missed';

  @override
  String get dayStatusRest => 'Rest day';

  @override
  String get dayStatusTodayPending => 'Not yet today';

  @override
  String get dayStatusFuture => 'Upcoming';

  @override
  String get dayStatusBeforeCreation => 'Before this habit started';

  @override
  String get backupSection => 'Backup';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get importBackup => 'Import backup';

  @override
  String get backupFooter =>
      'Export saves all habits, check-ins, and settings as a JSON file. Importing replaces all current data with the backup.';

  @override
  String get importConfirmTitle => 'Replace all data?';

  @override
  String importConfirmMessage(
    String date,
    int habitCount,
    int checkInCount,
    int todoCount,
    int countdownCount,
    int noteCount,
  ) {
    return 'This backup was exported on $date and contains $habitCount habits, $checkInCount check-in records, $todoCount to-dos, $countdownCount countdowns, and $noteCount daily marks.\n\nImporting will permanently replace all current data. This cannot be undone.';
  }

  @override
  String get importReplaceAction => 'Replace';

  @override
  String get importSuccessTitle => 'Backup restored';

  @override
  String get importSuccessMessage =>
      'Your habits, check-ins, and settings now match the backup.';

  @override
  String get backupFailedTitle => 'Something went wrong';

  @override
  String get exportFailedMessage =>
      'The backup file could not be created or shared.';

  @override
  String get importInvalidMessage =>
      'This file is not a valid Daymark backup. Your current data was not changed.';

  @override
  String importUnsupportedVersionMessage(int version) {
    return 'This backup uses format version $version, which this version of the app does not support. Your current data was not changed.';
  }

  @override
  String get importUnreadableMessage =>
      'The selected file could not be read. Your current data was not changed.';

  @override
  String get importFailedMessage =>
      'The backup could not be imported. Your current data was not changed.';

  @override
  String get selectHabitTitle => 'No habit selected';

  @override
  String get selectHabitMessage =>
      'Select a habit from the list to see its statistics and calendar.';

  @override
  String get desktopSection => 'Desktop';

  @override
  String get closeToTrayLabel => 'Close to system tray';

  @override
  String get closeToTrayFooter =>
      'When on, closing the window keeps Daymark running in the system tray so reminders can fire. Quit from the tray icon to exit.';

  @override
  String get launchAtStartupLabel => 'Launch at sign-in';

  @override
  String get notificationsDesktopFooter =>
      'On Windows, reminders fire while Daymark is running, including in the system tray. They do not fire after quitting the app, so keep close-to-tray or launch-at-sign-in on. If toasts never appear, check Windows Settings → System → Notifications.';

  @override
  String get trayOpen => 'Open Daymark';

  @override
  String get trayQuit => 'Quit';

  @override
  String get trayAllDone => 'All done today';

  @override
  String trayRemaining(int count) {
    return '$count remaining today';
  }

  @override
  String todayCompletedSummary(int completed, int total) {
    return '$completed of $total done';
  }

  @override
  String get todayAllDoneSummary => 'All done for today';

  @override
  String get addFirstHabit => 'Add your first habit';

  @override
  String get exampleHabitWater => 'Drink water';

  @override
  String get exampleHabitExercise => 'Exercise';

  @override
  String get exampleHabitReading => 'Read';

  @override
  String get viewAllHabits => 'View all habits';

  @override
  String reminderProgressBody(int remaining, int count, int target) {
    return '$remaining to go today ($count/$target)';
  }

  @override
  String get last7DaysLabel => 'Last 7 days';

  @override
  String get weekdayDistributionLabel => 'By weekday';

  @override
  String vsPrevious30Days(String delta) {
    return '$delta vs previous 30 days';
  }

  @override
  String get aboutSection => 'About';

  @override
  String get versionLabel => 'Version';

  @override
  String get keyboardShortcutsLabel => 'Keyboard shortcuts';

  @override
  String get shortcutNewHabit => 'New habit';

  @override
  String get shortcutSwitchTab => 'Switch tab';

  @override
  String get shortcutMoveSelection => 'Move selection';

  @override
  String get shortcutCheckIn => 'Check in';

  @override
  String get shortcutDecrement => 'Remove one check-in';

  @override
  String get shortcutBack => 'Back / close';

  @override
  String get trayNewHabit => 'New habit';

  @override
  String trayCheckInHabit(String name) {
    return 'Check in: $name';
  }

  @override
  String get focusTab => 'Focus';

  @override
  String get focusSection => 'Focus';

  @override
  String get focusPresetsLabel => 'Duration';

  @override
  String focusMinutesUnit(int minutes) {
    return '$minutes min';
  }

  @override
  String get focusCustom => 'Custom';

  @override
  String get focusCustomTitle => 'Custom duration';

  @override
  String get focusCustomHint => 'Minutes (1–480)';

  @override
  String get focusStart => 'Start focus';

  @override
  String get focusPause => 'Pause';

  @override
  String get focusResume => 'Resume';

  @override
  String get focusCancel => 'End';

  @override
  String get focusExtend => '+5 min';

  @override
  String get focusLinkedHabit => 'Linked habit';

  @override
  String get focusNoHabit => 'No habit (break / free)';

  @override
  String get focusRunning => 'Focusing';

  @override
  String get focusPaused => 'Paused';

  @override
  String focusRemaining(String time) {
    return '$time left';
  }

  @override
  String get focusCompleteTitle => 'Focus complete';

  @override
  String focusCompleteBody(int minutes) {
    return '$minutes minutes done. Nice and steady.';
  }

  @override
  String focusTodayTotal(int minutes) {
    return 'Focused today: $minutes min';
  }

  @override
  String get focusRecent => 'Recent sessions';

  @override
  String get focusEmptyHint =>
      'Pick a duration and start. Link a habit and finishing checks it in.';

  @override
  String get startFocusForHabit => 'Start focus';

  @override
  String get todosSection => 'Today\'s tasks';

  @override
  String get todoAddPlaceholder => 'Add a task for today…';

  @override
  String get todoAdd => 'Add task';

  @override
  String get todoEditTitle => 'Edit task';

  @override
  String get todoTitleLabel => 'Task';

  @override
  String get todoPriorityLabel => 'Priority';

  @override
  String get todoPriorityLow => 'Low';

  @override
  String get todoPriorityNormal => 'Normal';

  @override
  String get todoPriorityHigh => 'High';

  @override
  String get todoDueLabel => 'Due';

  @override
  String get todoDueToday => 'Today';

  @override
  String get todoDueTomorrow => 'Tomorrow';

  @override
  String get todoOverdue => 'Overdue';

  @override
  String get todoEmptyHint => 'No tasks today. Add one above.';

  @override
  String get todoDeleteConfirmTitle => 'Delete this task?';

  @override
  String get countdownsSection => 'Countdowns';

  @override
  String get countdownAdd => 'Add countdown';

  @override
  String get countdownEditTitle => 'Edit countdown';

  @override
  String get countdownNewTitle => 'New countdown';

  @override
  String get countdownTitleLabel => 'Title';

  @override
  String get countdownTitlePlaceholder => 'e.g. Exam day';

  @override
  String get countdownDateLabel => 'Date';

  @override
  String get countdownAllDay => 'All day';

  @override
  String get countdownTimeLabel => 'Time';

  @override
  String get countdownRepeatYearly => 'Repeat yearly';

  @override
  String countdownDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get countdownToday => 'Today';

  @override
  String get countdownTomorrow => 'Tomorrow';

  @override
  String countdownDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get countdownEmptyHint => 'No countdowns yet. Add an important date.';

  @override
  String get countdownArchive => 'Archive';

  @override
  String get countdownUnarchive => 'Unarchive';

  @override
  String get countdownDeleteConfirmTitle => 'Delete this countdown?';

  @override
  String get shortcutNewTodo => 'New task (Focus tab)';

  @override
  String get shortcutStartFocus => 'Go to Focus / start timer';

  @override
  String trayFocusRemaining(String time) {
    return 'Focus: $time left';
  }

  @override
  String trayFocusPaused(String time) {
    return 'Focus paused: $time left';
  }

  @override
  String get trayStartFocus25 => 'Start 25 min focus';

  @override
  String get reviewTab => 'Review';

  @override
  String get shortcutReview => 'Go to Review';

  @override
  String get dailyNoteSection => 'Today\'s mark';

  @override
  String get dailyNotePlaceholder => 'One sentence for today…';

  @override
  String get dailyNoteEmptyHint =>
      'Leave one sentence and a mood. Thirty seconds is enough.';

  @override
  String get moodLabel => 'Mood';

  @override
  String get moodLow => 'Low';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodFocused => 'Focused';

  @override
  String get moodBright => 'Bright';

  @override
  String get energyLabel => 'Energy';

  @override
  String get dailyNoteHistory => 'Recent marks';

  @override
  String get dailyNoteEditTitle => 'Edit mark';

  @override
  String get dailyNoteDeleteConfirmTitle => 'Delete this mark?';

  @override
  String reviewWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get reviewPreviousWeek => 'Previous week';

  @override
  String get reviewNextWeek => 'Next week';

  @override
  String get reviewCompletion => 'Habit completion';

  @override
  String get reviewFocusTime => 'Focus time';

  @override
  String get reviewTodosDone => 'Tasks done';

  @override
  String get reviewMarks => 'Daily marks';

  @override
  String reviewVsPrevious(String delta) {
    return '$delta vs previous week';
  }

  @override
  String get reviewMoodDistribution => 'Mood this week';

  @override
  String get reviewNotesThisWeek => 'This week\'s marks';

  @override
  String get reviewReflectionLabel => 'Week reflection';

  @override
  String get reviewReflectionPlaceholder => 'A few words about this week…';

  @override
  String get reviewOverviewTitle => 'Habits, last 30 days';

  @override
  String get reviewWeekdayTitle => 'By weekday, last 90 days';

  @override
  String get reviewYearPixels => 'Year in Pixels';

  @override
  String get reviewModeMood => 'Mood';

  @override
  String get reviewModeCompletion => 'Completion';

  @override
  String get reviewModeFocus => 'Focus';

  @override
  String get reviewPreviousYear => 'Previous year';

  @override
  String get reviewNextYear => 'Next year';

  @override
  String reviewDayHabits(int completed, int scheduled) {
    return 'Habits $completed/$scheduled';
  }

  @override
  String reviewDayFocus(int minutes) {
    return 'Focus $minutes min';
  }

  @override
  String reviewDayTodos(int count) {
    return 'Tasks done $count';
  }

  @override
  String get reviewNoData =>
      'Nothing here yet. Marks will gather as days pass.';

  @override
  String get exportSection => 'Export data';

  @override
  String get exportCheckInsCsv => 'Check-ins (CSV)';

  @override
  String get exportFocusCsv => 'Focus sessions (CSV)';

  @override
  String get exportTodosCsv => 'Tasks (CSV)';

  @override
  String get exportDailyNotesCsv => 'Daily marks (CSV)';

  @override
  String get exportWeekMarkdown => 'This week (Markdown)';

  @override
  String get exportDailyNotesMarkdown => 'Daily marks (Markdown)';

  @override
  String get exportFooter =>
      'CSV and Markdown are for reading and analysis; they cannot be imported back. Keep the JSON backup above for restore.';

  @override
  String get exportDataFailedMessage =>
      'The export file could not be created or shared.';

  @override
  String get backupFooterV3 =>
      'Export saves habits, check-ins, focus sessions, tasks, countdowns, daily marks, and settings as a JSON file (format v3). Importing replaces all current data; v1 and v2 backups still import.';

  @override
  String get hotkeyLabel => 'Global quick-capture hotkey';

  @override
  String get hotkeyFooter =>
      'Press the hotkey in any app to open quick capture (todo, daily mark, check-in, focus).';

  @override
  String get hotkeyRecord => 'Record hotkey';

  @override
  String get hotkeyRecordHint =>
      'Press a new combination (must include Ctrl, Alt, or Win). Esc cancels.';

  @override
  String get hotkeyConflict =>
      'This combination is already used by another app. Pick another.';

  @override
  String get hotkeyRegistered => 'Active';

  @override
  String get hotkeyDisabledStatus => 'Off';

  @override
  String get quickCaptureTitle => 'Quick capture';

  @override
  String get quickCaptureTodo => 'Todo';

  @override
  String get quickCaptureMark => 'Daily mark';

  @override
  String get quickCaptureCheckIn => 'Check in';

  @override
  String get quickCaptureFocus => 'Focus';

  @override
  String get quickCaptureTodoHint => 'Type a todo, Enter to save';

  @override
  String get quickCaptureMarkHint => 'One line for today, Enter to save';

  @override
  String get quickCaptureAllDone => 'All of today\'s habits are done.';

  @override
  String quickCaptureStartFocus(int minutes) {
    return 'Start $minutes min focus';
  }

  @override
  String get trayMiniPanel => 'Mini panel';

  @override
  String get trayQuickCapture => 'Quick capture';

  @override
  String get miniPanelOpenApp => 'Open Daymark';

  @override
  String get miniPanelToday => 'Today';

  @override
  String get miniPanelNoTodos => 'No todos';

  @override
  String get autoBackupSection => 'Auto backup & folder sync';

  @override
  String get autoBackupLabel => 'Auto backup';

  @override
  String get autoBackupFolder => 'Backup folder';

  @override
  String get autoBackupChooseFolder => 'Choose folder';

  @override
  String get autoBackupNoFolder => 'Not chosen';

  @override
  String get autoBackupFrequencyLabel => 'Frequency';

  @override
  String get autoBackupDaily => 'Daily';

  @override
  String get autoBackupWeekly => 'Weekly';

  @override
  String get autoBackupRetentionLabel => 'Keep backups';

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String autoBackupLast(String time) {
    return 'Last backup $time';
  }

  @override
  String get autoBackupNever => 'No backup yet';

  @override
  String autoBackupFailed(String error) {
    return 'Last backup failed: $error';
  }

  @override
  String get autoBackupFooter =>
      'Backups go to your chosen folder (a OneDrive/Google Drive sync folder works). If a newer backup from another device appears, Daymark only prompts — it never overwrites automatically.';

  @override
  String get syncPromptTitle => 'Newer backup found';

  @override
  String syncPromptBody(String file, String date, int habits) {
    return 'The folder contains $file (exported $date, $habits habits). Importing replaces all current data. Import it?';
  }

  @override
  String get syncPromptImport => 'Import';

  @override
  String get syncPromptLater => 'Later';

  @override
  String get syncPromptDismiss => 'Don\'t prompt for this file again';

  @override
  String get syncImported => 'Folder backup imported.';

  @override
  String get syncImportFailed => 'Import failed; current data was not changed.';

  @override
  String get shortcutQuickCapture => 'Quick capture (global)';

  @override
  String checkInSemanticLabel(String name, int count, int target) {
    return '$name, check in, currently $count of $target';
  }

  @override
  String decrementSemanticLabel(String name) {
    return '$name, remove one check-in';
  }

  @override
  String get colorNameBlue => 'Blue';

  @override
  String get colorNameGreen => 'Green';

  @override
  String get colorNameTeal => 'Teal';

  @override
  String get colorNameOrange => 'Orange';

  @override
  String get colorNamePink => 'Pink';

  @override
  String get colorNamePurple => 'Purple';

  @override
  String get colorNameIndigo => 'Indigo';

  @override
  String get colorNameBrown => 'Brown';

  @override
  String get weekdayFull1 => 'Monday';

  @override
  String get weekdayFull2 => 'Tuesday';

  @override
  String get weekdayFull3 => 'Wednesday';

  @override
  String get weekdayFull4 => 'Thursday';

  @override
  String get weekdayFull5 => 'Friday';

  @override
  String get weekdayFull6 => 'Saturday';

  @override
  String get weekdayFull7 => 'Sunday';

  @override
  String get weekdayMedium1 => 'Mon';

  @override
  String get weekdayMedium2 => 'Tue';

  @override
  String get weekdayMedium3 => 'Wed';

  @override
  String get weekdayMedium4 => 'Thu';

  @override
  String get weekdayMedium5 => 'Fri';

  @override
  String get weekdayMedium6 => 'Sat';

  @override
  String get weekdayMedium7 => 'Sun';

  @override
  String get stepperDecreaseLabel => 'Decrease daily target';

  @override
  String get stepperIncreaseLabel => 'Increase daily target';

  @override
  String dailyTargetSemanticLabel(int count) {
    return 'Daily target, $count';
  }

  @override
  String calendarDaySemanticLabel(String date, String status) {
    return '$date, $status';
  }

  @override
  String get habitNameRequiredHint => 'Enter a habit name.';

  @override
  String reminderExplanation(String time) {
    return 'You\'ll be reminded every day at $time.';
  }

  @override
  String get addNoteLabel => 'Add a note';

  @override
  String get exportSuccessTitle => 'Export complete';

  @override
  String exportSuccessMessage(String fileName) {
    return 'Exported to $fileName.';
  }

  @override
  String lastExportLabel(String date) {
    return 'Last export $date';
  }

  @override
  String get lastExportNever => 'Not exported yet';

  @override
  String get moveToTopLabel => 'Move to top';

  @override
  String allHabitRate30(int percent) {
    return '$percent% · 30 days';
  }

  @override
  String dayDetailTarget(int target) {
    return 'Target that day: $target';
  }

  @override
  String get onboardingWelcomeTitle => 'Welcome to Daymark';

  @override
  String get onboardingWelcomeMessage =>
      'One quiet mark a day, gathered slowly. Create your first habit to begin.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get calendarLegendCompleted => 'Completed';

  @override
  String get calendarLegendPartial => 'Partial';

  @override
  String get calendarLegendMissed => 'Missed';

  @override
  String get calendarLegendRest => 'Rest';

  @override
  String get commandPaletteTitle => 'Command palette';

  @override
  String get commandPaletteHint => 'Search commands…';

  @override
  String get commandPaletteEmpty => 'No matching commands';

  @override
  String get commandGoTo => 'Go to';

  @override
  String get commandCheckIn => 'Check in';

  @override
  String get commandOpenHabit => 'Open habit';

  @override
  String get commandNewTodo => 'New task…';

  @override
  String get commandTodoHint => 'Type a task, Enter to add';

  @override
  String get commandStartFocus => 'Start focus';

  @override
  String get commandMinutes => 'min';

  @override
  String get commandExportBackup => 'Export backup';

  @override
  String get commandToggleTheme => 'Toggle theme';

  @override
  String get commandToggleLanguage => 'Toggle language';

  @override
  String get shortcutCommandPalette => 'Command palette';

  @override
  String get commandPaletteSettingsHint => 'Ctrl+K opens the command palette';
}
