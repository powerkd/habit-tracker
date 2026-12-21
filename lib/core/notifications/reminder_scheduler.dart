import 'package:flutter/foundation.dart';

/// Platform boundary for local reminder notifications.
///
/// The application layer depends only on this interface; the concrete
/// implementation wraps flutter_local_notifications. Tests substitute a
/// fake. All methods are best-effort: implementations should not throw
/// for ordinary platform failures (permission denied, missing plugin),
/// because a reminder problem must never break habit tracking.
/// Supported on Android, iOS, and Windows. On Windows reminders
/// fire while the app is running (including minimized to the
/// system tray); they do not fire after quitting the app.
bool get remindersSupportedOnThisPlatform =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.windows;

bool get isWindowsPlatform => defaultTargetPlatform == TargetPlatform.windows;

/// Action id of the notification "Check in" button (Android/iOS).
/// On Windows the toast action's arguments carry
/// `check_in:<habitId>` instead, because the Windows plugin
/// reports the arguments as the response payload.
const String checkInNotificationActionId = 'check_in';

/// iOS notification category carrying the check-in action.
const String reminderNotificationCategoryId = 'habit_reminder';

abstract interface class ReminderScheduler {
  /// Initializes the underlying plugin. [onTap] receives the habit
  /// id when the user taps a notification body; [onCheckIn]
  /// receives it when they press the notification's check-in
  /// action button. [checkInActionLabel] is that button's
  /// localized title (iOS registers it at initialize time). Must
  /// not request permission — that happens only when the user
  /// enables a reminder.
  Future<void> initialize({
    void Function(String habitId)? onTap,
    void Function(String habitId)? onCheckIn,
    String? checkInActionLabel,
  });

  /// Requests notification permission from the OS. Returns whether
  /// notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// Whether notifications are currently allowed, without prompting.
  Future<bool> areNotificationsEnabled();

  /// Schedules (or replaces) the notification with [id] for local time
  /// [when]. Timing may drift slightly on Android, where inexact
  /// scheduling is used to avoid exact-alarm permission requirements.
  /// [showCheckInAction] adds the habit check-in button; todo and
  /// countdown reminders pass false (tap just opens the app).
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required DateTime when,
    required String payload,
    required String checkInActionLabel,
    bool showCheckInAction = true,
  });

  /// Cancels the pending notification with [id], if any.
  Future<void> cancel(int id);

  /// Shows a notification immediately (focus-timer completion).
  /// No payload routing: tapping just opens the app.
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    required String channelName,
  });

  /// Opens the OS notification settings for this app, if supported.
  Future<void> openNotificationSettings();
}
