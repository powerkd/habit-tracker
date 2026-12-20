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
  /// **'Mon'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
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
  /// **'This backup was exported on {date} and contains {habitCount, plural, =1{1 habit} other{{habitCount} habits}} and {checkInCount, plural, =1{1 check-in record} other{{checkInCount} check-in records}}.\n\nImporting will permanently replace all current habits, check-ins, and settings. This cannot be undone.'**
  String importConfirmMessage(String date, int habitCount, int checkInCount);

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
