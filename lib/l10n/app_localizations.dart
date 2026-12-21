import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Daymark'**
  String get appTitle;

  /// No description provided for @habitsTab.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @habitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get habitsEmptyTitle;

  /// No description provided for @habitsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first habit with the + button.'**
  String get habitsEmptyMessage;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled today'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your rest day. Your habits are in the All list.'**
  String get todayEmptyMessage;

  /// No description provided for @todaySegment.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySegment;

  /// No description provided for @allSegment.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allSegment;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @newHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'New Habit'**
  String get newHabitTitle;

  /// No description provided for @editHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Habit'**
  String get editHabitTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get habitNameLabel;

  /// No description provided for @habitNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read 10 pages'**
  String get habitNamePlaceholder;

  /// No description provided for @habitNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get habitNoteLabel;

  /// No description provided for @habitNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get habitNotePlaceholder;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @dailyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get dailyTargetLabel;

  /// No description provided for @targetPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count}× a day'**
  String targetPerDay(int count);

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @scheduleRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day.'**
  String get scheduleRequiredHint;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @weekdaysPreset.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get weekdaysPreset;

  /// No description provided for @weekendsPreset.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get weekendsPreset;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTimeLabel;

  /// No description provided for @deleteHabit.
  ///
  /// In en, this message translates to:
  /// **'Delete Habit'**
  String get deleteHabit;

  /// No description provided for @deleteHabitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get deleteHabitConfirmTitle;

  /// No description provided for @deleteHabitConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The habit and all of its check-in records will be permanently deleted. This cannot be undone.'**
  String get deleteHabitConfirmMessage;

  /// No description provided for @checkInAction.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkInAction;

  /// No description provided for @decrementAction.
  ///
  /// In en, this message translates to:
  /// **'Remove one check-in'**
  String get decrementAction;

  /// No description provided for @loadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your habits.'**
  String get loadErrorMessage;

  /// No description provided for @weekdayShort1.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdayShort7;

  /// No description provided for @weekdaySummaryItem.
  ///
  /// In en, this message translates to:
  /// **'{day}'**
  String weekdaySummaryItem(String day);

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeModeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accentColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColorLabel;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @accentPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// No description provided for @accentPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageTraditionalChinese.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageTraditionalChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Time to check in.'**
  String get reminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get reminderChannelName;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @notificationsPermissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder notifications'**
  String get notificationsPermissionLabel;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationsDisabled;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable on desktop'**
  String get notificationsUnavailable;

  /// No description provided for @notificationsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notificationsOpenSettings;

  /// No description provided for @notificationPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationPermissionDeniedTitle;

  /// No description provided for @notificationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your habit was saved, but reminders will not appear until notifications are allowed for Daymark in system Settings.'**
  String get notificationPermissionDeniedMessage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @reorderAction.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorderAction;

  /// No description provided for @reorderFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the new order'**
  String get reorderFailedTitle;

  /// No description provided for @reorderFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your habits are back in their previous order.'**
  String get reorderFailedMessage;

  /// No description provided for @statisticsSection.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsSection;

  /// No description provided for @completionRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRateLabel;

  /// No description provided for @last30DaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30DaysLabel;

  /// No description provided for @allTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTimeLabel;

  /// No description provided for @completedDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed days'**
  String get completedDaysLabel;

  /// No description provided for @totalCheckInsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total check-ins'**
  String get totalCheckInsLabel;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dayStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dayStatusCompleted;

  /// No description provided for @dayStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get dayStatusPartial;

  /// No description provided for @dayStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get dayStatusMissed;

  /// No description provided for @dayStatusRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get dayStatusRest;

  /// No description provided for @dayStatusTodayPending.
  ///
  /// In en, this message translates to:
  /// **'Not yet today'**
  String get dayStatusTodayPending;

  /// No description provided for @dayStatusFuture.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get dayStatusFuture;

  /// No description provided for @dayStatusBeforeCreation.
  ///
  /// In en, this message translates to:
  /// **'Before this habit started'**
  String get dayStatusBeforeCreation;

  /// No description provided for @backupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSection;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackup;

  /// No description provided for @backupFooter.
  ///
  /// In en, this message translates to:
  /// **'Export saves all habits, check-ins, and settings as a JSON file. Importing replaces all current data with the backup.'**
  String get backupFooter;

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup was exported on {date} and contains {habitCount} habits, {checkInCount} check-in records, {todoCount} to-dos, {countdownCount} countdowns, and {noteCount} daily marks.\n\nImporting will permanently replace all current data. This cannot be undone.'**
  String importConfirmMessage(
    String date,
    int habitCount,
    int checkInCount,
    int todoCount,
    int countdownCount,
    int noteCount,
  );

  /// No description provided for @importReplaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get importReplaceAction;

  /// No description provided for @importSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get importSuccessTitle;

  /// No description provided for @importSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your habits, check-ins, and settings now match the backup.'**
  String get importSuccessMessage;

  /// No description provided for @backupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get backupFailedTitle;

  /// No description provided for @exportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup file could not be created or shared.'**
  String get exportFailedMessage;

  /// No description provided for @importInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid Daymark backup. Your current data was not changed.'**
  String get importInvalidMessage;

  /// No description provided for @importUnsupportedVersionMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup uses format version {version}, which this version of the app does not support. Your current data was not changed.'**
  String importUnsupportedVersionMessage(int version);

  /// No description provided for @importUnreadableMessage.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be read. Your current data was not changed.'**
  String get importUnreadableMessage;

  /// No description provided for @importFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be imported. Your current data was not changed.'**
  String get importFailedMessage;

  /// No description provided for @selectHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'No habit selected'**
  String get selectHabitTitle;

  /// No description provided for @selectHabitMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a habit from the list to see its statistics and calendar.'**
  String get selectHabitMessage;

  /// No description provided for @desktopSection.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get desktopSection;

  /// No description provided for @closeToTrayLabel.
  ///
  /// In en, this message translates to:
  /// **'Close to system tray'**
  String get closeToTrayLabel;

  /// No description provided for @closeToTrayFooter.
  ///
  /// In en, this message translates to:
  /// **'When on, closing the window keeps Daymark running in the system tray so reminders can fire. Quit from the tray icon to exit.'**
  String get closeToTrayFooter;

  /// No description provided for @launchAtStartupLabel.
  ///
  /// In en, this message translates to:
  /// **'Launch at sign-in'**
  String get launchAtStartupLabel;

  /// No description provided for @notificationsDesktopFooter.
  ///
  /// In en, this message translates to:
  /// **'On Windows, reminders fire while Daymark is running, including in the system tray. They do not fire after quitting the app, so keep close-to-tray or launch-at-sign-in on. If toasts never appear, check Windows Settings → System → Notifications.'**
  String get notificationsDesktopFooter;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Daymark'**
  String get trayOpen;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done today'**
  String get trayAllDone;

  /// No description provided for @trayRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining today'**
  String trayRemaining(int count);

  /// No description provided for @todayCompletedSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} done'**
  String todayCompletedSummary(int completed, int total);

  /// No description provided for @todayAllDoneSummary.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get todayAllDoneSummary;

  /// No description provided for @addFirstHabit.
  ///
  /// In en, this message translates to:
  /// **'Add your first habit'**
  String get addFirstHabit;

  /// No description provided for @exampleHabitWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get exampleHabitWater;

  /// No description provided for @exampleHabitExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exampleHabitExercise;

  /// No description provided for @exampleHabitReading.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get exampleHabitReading;

  /// No description provided for @viewAllHabits.
  ///
  /// In en, this message translates to:
  /// **'View all habits'**
  String get viewAllHabits;

  /// No description provided for @reminderProgressBody.
  ///
  /// In en, this message translates to:
  /// **'{remaining} to go today ({count}/{target})'**
  String reminderProgressBody(int remaining, int count, int target);

  /// No description provided for @last7DaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7DaysLabel;

  /// No description provided for @weekdayDistributionLabel.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get weekdayDistributionLabel;

  /// No description provided for @vsPrevious30Days.
  ///
  /// In en, this message translates to:
  /// **'{delta} vs previous 30 days'**
  String vsPrevious30Days(String delta);

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @keyboardShortcutsLabel.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keyboardShortcutsLabel;

  /// No description provided for @shortcutNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get shortcutNewHabit;

  /// No description provided for @shortcutSwitchTab.
  ///
  /// In en, this message translates to:
  /// **'Switch tab'**
  String get shortcutSwitchTab;

  /// No description provided for @shortcutMoveSelection.
  ///
  /// In en, this message translates to:
  /// **'Move selection'**
  String get shortcutMoveSelection;

  /// No description provided for @shortcutCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get shortcutCheckIn;

  /// No description provided for @shortcutDecrement.
  ///
  /// In en, this message translates to:
  /// **'Remove one check-in'**
  String get shortcutDecrement;

  /// No description provided for @shortcutBack.
  ///
  /// In en, this message translates to:
  /// **'Back / close'**
  String get shortcutBack;

  /// No description provided for @trayNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get trayNewHabit;

  /// No description provided for @trayCheckInHabit.
  ///
  /// In en, this message translates to:
  /// **'Check in: {name}'**
  String trayCheckInHabit(String name);

  /// No description provided for @focusTab.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusTab;

  /// No description provided for @focusSection.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusSection;

  /// No description provided for @focusPresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get focusPresetsLabel;

  /// No description provided for @focusMinutesUnit.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusMinutesUnit(int minutes);

  /// No description provided for @focusCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get focusCustom;

  /// No description provided for @focusCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom duration'**
  String get focusCustomTitle;

  /// No description provided for @focusCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes (1–480)'**
  String get focusCustomHint;

  /// No description provided for @focusStart.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get focusStart;

  /// No description provided for @focusPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get focusPause;

  /// No description provided for @focusResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get focusResume;

  /// No description provided for @focusCancel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get focusCancel;

  /// No description provided for @focusExtend.
  ///
  /// In en, this message translates to:
  /// **'+5 min'**
  String get focusExtend;

  /// No description provided for @focusLinkedHabit.
  ///
  /// In en, this message translates to:
  /// **'Linked habit'**
  String get focusLinkedHabit;

  /// No description provided for @focusNoHabit.
  ///
  /// In en, this message translates to:
  /// **'No habit (break / free)'**
  String get focusNoHabit;

  /// No description provided for @focusRunning.
  ///
  /// In en, this message translates to:
  /// **'Focusing'**
  String get focusRunning;

  /// No description provided for @focusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get focusPaused;

  /// No description provided for @focusRemaining.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String focusRemaining(String time);

  /// No description provided for @focusCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus complete'**
  String get focusCompleteTitle;

  /// No description provided for @focusCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes done. Nice and steady.'**
  String focusCompleteBody(int minutes);

  /// No description provided for @focusTodayTotal.
  ///
  /// In en, this message translates to:
  /// **'Focused today: {minutes} min'**
  String focusTodayTotal(int minutes);

  /// No description provided for @focusRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get focusRecent;

  /// No description provided for @focusEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a duration and start. Link a habit and finishing checks it in.'**
  String get focusEmptyHint;

  /// No description provided for @startFocusForHabit.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocusForHabit;

  /// No description provided for @todosSection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get todosSection;

  /// No description provided for @todoAddPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a task for today…'**
  String get todoAddPlaceholder;

  /// No description provided for @todoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get todoAdd;

  /// No description provided for @todoEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get todoEditTitle;

  /// No description provided for @todoTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get todoTitleLabel;

  /// No description provided for @todoPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get todoPriorityLabel;

  /// No description provided for @todoPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get todoPriorityLow;

  /// No description provided for @todoPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get todoPriorityNormal;

  /// No description provided for @todoPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get todoPriorityHigh;

  /// No description provided for @todoDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get todoDueLabel;

  /// No description provided for @todoDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todoDueToday;

  /// No description provided for @todoDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get todoDueTomorrow;

  /// No description provided for @todoOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get todoOverdue;

  /// No description provided for @todoEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No tasks today. Add one above.'**
  String get todoEmptyHint;

  /// No description provided for @todoDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get todoDeleteConfirmTitle;

  /// No description provided for @countdownsSection.
  ///
  /// In en, this message translates to:
  /// **'Countdowns'**
  String get countdownsSection;

  /// No description provided for @countdownAdd.
  ///
  /// In en, this message translates to:
  /// **'Add countdown'**
  String get countdownAdd;

  /// No description provided for @countdownEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit countdown'**
  String get countdownEditTitle;

  /// No description provided for @countdownNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New countdown'**
  String get countdownNewTitle;

  /// No description provided for @countdownTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get countdownTitleLabel;

  /// No description provided for @countdownTitlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Exam day'**
  String get countdownTitlePlaceholder;

  /// No description provided for @countdownDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get countdownDateLabel;

  /// No description provided for @countdownAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get countdownAllDay;

  /// No description provided for @countdownTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get countdownTimeLabel;

  /// No description provided for @countdownRepeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Repeat yearly'**
  String get countdownRepeatYearly;

  /// No description provided for @countdownDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String countdownDaysLeft(int days);

  /// No description provided for @countdownToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get countdownToday;

  /// No description provided for @countdownTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get countdownTomorrow;

  /// No description provided for @countdownDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String countdownDaysAgo(int days);

  /// No description provided for @countdownEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No countdowns yet. Add an important date.'**
  String get countdownEmptyHint;

  /// No description provided for @countdownArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get countdownArchive;

  /// No description provided for @countdownUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get countdownUnarchive;

  /// No description provided for @countdownDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this countdown?'**
  String get countdownDeleteConfirmTitle;

  /// No description provided for @shortcutNewTodo.
  ///
  /// In en, this message translates to:
  /// **'New task (Focus tab)'**
  String get shortcutNewTodo;

  /// No description provided for @shortcutStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Go to Focus / start timer'**
  String get shortcutStartFocus;

  /// No description provided for @trayFocusRemaining.
  ///
  /// In en, this message translates to:
  /// **'Focus: {time} left'**
  String trayFocusRemaining(String time);

  /// No description provided for @trayFocusPaused.
  ///
  /// In en, this message translates to:
  /// **'Focus paused: {time} left'**
  String trayFocusPaused(String time);

  /// No description provided for @trayStartFocus25.
  ///
  /// In en, this message translates to:
  /// **'Start 25 min focus'**
  String get trayStartFocus25;

  /// No description provided for @reviewTab.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTab;

  /// No description provided for @shortcutReview.
  ///
  /// In en, this message translates to:
  /// **'Go to Review'**
  String get shortcutReview;

  /// No description provided for @dailyNoteSection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mark'**
  String get dailyNoteSection;

  /// No description provided for @dailyNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'One sentence for today…'**
  String get dailyNotePlaceholder;

  /// No description provided for @dailyNoteEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Leave one sentence and a mood. Thirty seconds is enough.'**
  String get dailyNoteEmptyHint;

  /// No description provided for @moodLabel.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get moodLabel;

  /// No description provided for @moodLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get moodLow;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get moodFocused;

  /// No description provided for @moodBright.
  ///
  /// In en, this message translates to:
  /// **'Bright'**
  String get moodBright;

  /// No description provided for @energyLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energyLabel;

  /// No description provided for @dailyNoteHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent marks'**
  String get dailyNoteHistory;

  /// No description provided for @dailyNoteEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit mark'**
  String get dailyNoteEditTitle;

  /// No description provided for @dailyNoteDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this mark?'**
  String get dailyNoteDeleteConfirmTitle;

  /// No description provided for @reviewWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String reviewWeekOf(String date);

  /// No description provided for @reviewPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get reviewPreviousWeek;

  /// No description provided for @reviewNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get reviewNextWeek;

  /// No description provided for @reviewCompletion.
  ///
  /// In en, this message translates to:
  /// **'Habit completion'**
  String get reviewCompletion;

  /// No description provided for @reviewFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get reviewFocusTime;

  /// No description provided for @reviewTodosDone.
  ///
  /// In en, this message translates to:
  /// **'Tasks done'**
  String get reviewTodosDone;

  /// No description provided for @reviewMarks.
  ///
  /// In en, this message translates to:
  /// **'Daily marks'**
  String get reviewMarks;

  /// No description provided for @reviewVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'{delta} vs previous week'**
  String reviewVsPrevious(String delta);

  /// No description provided for @reviewMoodDistribution.
  ///
  /// In en, this message translates to:
  /// **'Mood this week'**
  String get reviewMoodDistribution;

  /// No description provided for @reviewNotesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week\'s marks'**
  String get reviewNotesThisWeek;

  /// No description provided for @reviewReflectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Week reflection'**
  String get reviewReflectionLabel;

  /// No description provided for @reviewReflectionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'A few words about this week…'**
  String get reviewReflectionPlaceholder;

  /// No description provided for @reviewOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits, last 30 days'**
  String get reviewOverviewTitle;

  /// No description provided for @reviewWeekdayTitle.
  ///
  /// In en, this message translates to:
  /// **'By weekday, last 90 days'**
  String get reviewWeekdayTitle;

  /// No description provided for @reviewYearPixels.
  ///
  /// In en, this message translates to:
  /// **'Year in Pixels'**
  String get reviewYearPixels;

  /// No description provided for @reviewModeMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get reviewModeMood;

  /// No description provided for @reviewModeCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get reviewModeCompletion;

  /// No description provided for @reviewModeFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get reviewModeFocus;

  /// No description provided for @reviewPreviousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get reviewPreviousYear;

  /// No description provided for @reviewNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get reviewNextYear;

  /// No description provided for @reviewDayHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits {completed}/{scheduled}'**
  String reviewDayHabits(int completed, int scheduled);

  /// No description provided for @reviewDayFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus {minutes} min'**
  String reviewDayFocus(int minutes);

  /// No description provided for @reviewDayTodos.
  ///
  /// In en, this message translates to:
  /// **'Tasks done {count}'**
  String reviewDayTodos(int count);

  /// No description provided for @reviewNoData.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Marks will gather as days pass.'**
  String get reviewNoData;

  /// No description provided for @exportSection.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportSection;

  /// No description provided for @exportCheckInsCsv.
  ///
  /// In en, this message translates to:
  /// **'Check-ins (CSV)'**
  String get exportCheckInsCsv;

  /// No description provided for @exportFocusCsv.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions (CSV)'**
  String get exportFocusCsv;

  /// No description provided for @exportTodosCsv.
  ///
  /// In en, this message translates to:
  /// **'Tasks (CSV)'**
  String get exportTodosCsv;

  /// No description provided for @exportDailyNotesCsv.
  ///
  /// In en, this message translates to:
  /// **'Daily marks (CSV)'**
  String get exportDailyNotesCsv;

  /// No description provided for @exportWeekMarkdown.
  ///
  /// In en, this message translates to:
  /// **'This week (Markdown)'**
  String get exportWeekMarkdown;

  /// No description provided for @exportDailyNotesMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Daily marks (Markdown)'**
  String get exportDailyNotesMarkdown;

  /// No description provided for @exportFooter.
  ///
  /// In en, this message translates to:
  /// **'CSV and Markdown are for reading and analysis; they cannot be imported back. Keep the JSON backup above for restore.'**
  String get exportFooter;

  /// No description provided for @exportDataFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The export file could not be created or shared.'**
  String get exportDataFailedMessage;

  /// No description provided for @backupFooterV3.
  ///
  /// In en, this message translates to:
  /// **'Export saves habits, check-ins, focus sessions, tasks, countdowns, daily marks, and settings as a JSON file (format v3). Importing replaces all current data; v1 and v2 backups still import.'**
  String get backupFooterV3;

  /// No description provided for @hotkeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Global quick-capture hotkey'**
  String get hotkeyLabel;

  /// No description provided for @hotkeyFooter.
  ///
  /// In en, this message translates to:
  /// **'Press the hotkey in any app to open quick capture (todo, daily mark, check-in, focus).'**
  String get hotkeyFooter;

  /// No description provided for @hotkeyRecord.
  ///
  /// In en, this message translates to:
  /// **'Record hotkey'**
  String get hotkeyRecord;

  /// No description provided for @hotkeyRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Press a new combination (must include Ctrl, Alt, or Win). Esc cancels.'**
  String get hotkeyRecordHint;

  /// No description provided for @hotkeyConflict.
  ///
  /// In en, this message translates to:
  /// **'This combination is already used by another app. Pick another.'**
  String get hotkeyConflict;

  /// No description provided for @hotkeyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get hotkeyRegistered;

  /// No description provided for @hotkeyDisabledStatus.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get hotkeyDisabledStatus;

  /// No description provided for @quickCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick capture'**
  String get quickCaptureTitle;

  /// No description provided for @quickCaptureTodo.
  ///
  /// In en, this message translates to:
  /// **'Todo'**
  String get quickCaptureTodo;

  /// No description provided for @quickCaptureMark.
  ///
  /// In en, this message translates to:
  /// **'Daily mark'**
  String get quickCaptureMark;

  /// No description provided for @quickCaptureCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get quickCaptureCheckIn;

  /// No description provided for @quickCaptureFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get quickCaptureFocus;

  /// No description provided for @quickCaptureTodoHint.
  ///
  /// In en, this message translates to:
  /// **'Type a todo, Enter to save'**
  String get quickCaptureTodoHint;

  /// No description provided for @quickCaptureMarkHint.
  ///
  /// In en, this message translates to:
  /// **'One line for today, Enter to save'**
  String get quickCaptureMarkHint;

  /// No description provided for @quickCaptureAllDone.
  ///
  /// In en, this message translates to:
  /// **'All of today\'s habits are done.'**
  String get quickCaptureAllDone;

  /// No description provided for @quickCaptureStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start {minutes} min focus'**
  String quickCaptureStartFocus(int minutes);

  /// No description provided for @trayMiniPanel.
  ///
  /// In en, this message translates to:
  /// **'Mini panel'**
  String get trayMiniPanel;

  /// No description provided for @trayQuickCapture.
  ///
  /// In en, this message translates to:
  /// **'Quick capture'**
  String get trayQuickCapture;

  /// No description provided for @miniPanelOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open Daymark'**
  String get miniPanelOpenApp;

  /// No description provided for @miniPanelToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get miniPanelToday;

  /// No description provided for @miniPanelNoTodos.
  ///
  /// In en, this message translates to:
  /// **'No todos'**
  String get miniPanelNoTodos;

  /// No description provided for @autoBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Auto backup & folder sync'**
  String get autoBackupSection;

  /// No description provided for @autoBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto backup'**
  String get autoBackupLabel;

  /// No description provided for @autoBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get autoBackupFolder;

  /// No description provided for @autoBackupChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get autoBackupChooseFolder;

  /// No description provided for @autoBackupNoFolder.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get autoBackupNoFolder;

  /// No description provided for @autoBackupFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get autoBackupFrequencyLabel;

  /// No description provided for @autoBackupDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get autoBackupDaily;

  /// No description provided for @autoBackupWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get autoBackupWeekly;

  /// No description provided for @autoBackupRetentionLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep backups'**
  String get autoBackupRetentionLabel;

  /// No description provided for @autoBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get autoBackupNow;

  /// No description provided for @autoBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup {time}'**
  String autoBackupLast(String time);

  /// No description provided for @autoBackupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get autoBackupNever;

  /// No description provided for @autoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Last backup failed: {error}'**
  String autoBackupFailed(String error);

  /// No description provided for @autoBackupFooter.
  ///
  /// In en, this message translates to:
  /// **'Backups go to your chosen folder (a OneDrive/Google Drive sync folder works). If a newer backup from another device appears, Daymark only prompts — it never overwrites automatically.'**
  String get autoBackupFooter;

  /// No description provided for @syncPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Newer backup found'**
  String get syncPromptTitle;

  /// No description provided for @syncPromptBody.
  ///
  /// In en, this message translates to:
  /// **'The folder contains {file} (exported {date}, {habits} habits). Importing replaces all current data. Import it?'**
  String syncPromptBody(String file, String date, int habits);

  /// No description provided for @syncPromptImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get syncPromptImport;

  /// No description provided for @syncPromptLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get syncPromptLater;

  /// No description provided for @syncPromptDismiss.
  ///
  /// In en, this message translates to:
  /// **'Don\'t prompt for this file again'**
  String get syncPromptDismiss;

  /// No description provided for @syncImported.
  ///
  /// In en, this message translates to:
  /// **'Folder backup imported.'**
  String get syncImported;

  /// No description provided for @syncImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed; current data was not changed.'**
  String get syncImportFailed;

  /// No description provided for @shortcutQuickCapture.
  ///
  /// In en, this message translates to:
  /// **'Quick capture (global)'**
  String get shortcutQuickCapture;

  /// No description provided for @checkInSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, check in, currently {count} of {target}'**
  String checkInSemanticLabel(String name, int count, int target);

  /// No description provided for @decrementSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, remove one check-in'**
  String decrementSemanticLabel(String name);

  /// No description provided for @colorNameBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorNameBlue;

  /// No description provided for @colorNameGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorNameGreen;

  /// No description provided for @colorNameTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorNameTeal;

  /// No description provided for @colorNameOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorNameOrange;

  /// No description provided for @colorNamePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorNamePink;

  /// No description provided for @colorNamePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorNamePurple;

  /// No description provided for @colorNameIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorNameIndigo;

  /// No description provided for @colorNameBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorNameBrown;

  /// No description provided for @weekdayFull1.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayFull1;

  /// No description provided for @weekdayFull2.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayFull2;

  /// No description provided for @weekdayFull3.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayFull3;

  /// No description provided for @weekdayFull4.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayFull4;

  /// No description provided for @weekdayFull5.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFull5;

  /// No description provided for @weekdayFull6.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdayFull6;

  /// No description provided for @weekdayFull7.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdayFull7;

  /// No description provided for @weekdayMedium1.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMedium1;

  /// No description provided for @weekdayMedium2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayMedium2;

  /// No description provided for @weekdayMedium3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayMedium3;

  /// No description provided for @weekdayMedium4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayMedium4;

  /// No description provided for @weekdayMedium5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayMedium5;

  /// No description provided for @weekdayMedium6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayMedium6;

  /// No description provided for @weekdayMedium7.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdayMedium7;

  /// No description provided for @stepperDecreaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Decrease daily target'**
  String get stepperDecreaseLabel;

  /// No description provided for @stepperIncreaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Increase daily target'**
  String get stepperIncreaseLabel;

  /// No description provided for @dailyTargetSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily target, {count}'**
  String dailyTargetSemanticLabel(int count);

  /// No description provided for @calendarDaySemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}, {status}'**
  String calendarDaySemanticLabel(String date, String status);

  /// No description provided for @habitNameRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a habit name.'**
  String get habitNameRequiredHint;

  /// No description provided for @reminderExplanation.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be reminded every day at {time}.'**
  String reminderExplanation(String time);

  /// No description provided for @addNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addNoteLabel;

  /// No description provided for @exportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Export complete'**
  String get exportSuccessTitle;

  /// No description provided for @exportSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Exported to {fileName}.'**
  String exportSuccessMessage(String fileName);

  /// No description provided for @lastExportLabel.
  ///
  /// In en, this message translates to:
  /// **'Last export {date}'**
  String lastExportLabel(String date);

  /// No description provided for @lastExportNever.
  ///
  /// In en, this message translates to:
  /// **'Not exported yet'**
  String get lastExportNever;

  /// No description provided for @moveToTopLabel.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get moveToTopLabel;

  /// No description provided for @allHabitRate30.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · 30 days'**
  String allHabitRate30(int percent);

  /// No description provided for @dayDetailTarget.
  ///
  /// In en, this message translates to:
  /// **'Target that day: {target}'**
  String dayDetailTarget(int target);

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Daymark'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'One quiet mark a day, gathered slowly. Create your first habit to begin.'**
  String get onboardingWelcomeMessage;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @calendarLegendCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get calendarLegendCompleted;

  /// No description provided for @calendarLegendPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get calendarLegendPartial;

  /// No description provided for @calendarLegendMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get calendarLegendMissed;

  /// No description provided for @calendarLegendRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get calendarLegendRest;

  /// No description provided for @commandPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get commandPaletteTitle;

  /// No description provided for @commandPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search commands…'**
  String get commandPaletteHint;

  /// No description provided for @commandPaletteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching commands'**
  String get commandPaletteEmpty;

  /// No description provided for @commandGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get commandGoTo;

  /// No description provided for @commandCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get commandCheckIn;

  /// No description provided for @commandOpenHabit.
  ///
  /// In en, this message translates to:
  /// **'Open habit'**
  String get commandOpenHabit;

  /// No description provided for @commandNewTodo.
  ///
  /// In en, this message translates to:
  /// **'New task…'**
  String get commandNewTodo;

  /// No description provided for @commandTodoHint.
  ///
  /// In en, this message translates to:
  /// **'Type a task, Enter to add'**
  String get commandTodoHint;

  /// No description provided for @commandStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get commandStartFocus;

  /// No description provided for @commandMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get commandMinutes;

  /// No description provided for @commandExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get commandExportBackup;

  /// No description provided for @commandToggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get commandToggleTheme;

  /// No description provided for @commandToggleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Toggle language'**
  String get commandToggleLanguage;

  /// No description provided for @shortcutCommandPalette.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get shortcutCommandPalette;

  /// No description provided for @commandPaletteSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Ctrl+K opens the command palette'**
  String get commandPaletteSettingsHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
