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

abstract interface class ReminderScheduler {
  /// Initializes the underlying plugin. [onTap] receives the habit id
  /// payload when the user taps a notification. Must not request
  /// permission — that happens only when the user enables a reminder.
  Future<void> initialize({void Function(String habitId)? onTap});

  /// Requests notification permission from the OS. Returns whether
  /// notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// Whether notifications are currently allowed, without prompting.
  Future<bool> areNotificationsEnabled();

  /// Schedules (or replaces) the notification with [id] for local time
  /// [when]. Timing may drift slightly on Android, where inexact
  /// scheduling is used to avoid exact-alarm permission requirements.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required DateTime when,
    required String payload,
  });

  /// Cancels the pending notification with [id], if any.
  Future<void> cancel(int id);

  /// Opens the OS notification settings for this app, if supported.
  Future<void> openNotificationSettings();
}
