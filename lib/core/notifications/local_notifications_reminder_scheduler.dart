import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// [ReminderScheduler] backed by flutter_local_notifications.
///
/// Android uses inexact scheduling (inexactAllowWhileIdle) so the app
/// needs no exact-alarm permission; reminders may drift by a few
/// minutes under battery optimization. iOS schedules a one-shot
/// calendar trigger for the next occurrence computed by the
/// application layer.
class LocalNotificationsReminderScheduler implements ReminderScheduler {
  LocalNotificationsReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  /// Windows has no package identity in our unpackaged/Inno build,
  /// so OS-scheduled toasts cannot be cancelled reliably
  /// (flutter_local_notifications documents cancel as a no-op
  /// without MSIX). Windows reminders therefore use in-app timers
  /// that show the toast at fire time; cancelling and rescheduling
  /// stay exact, at the cost of requiring the app to be running
  /// (tray counts).
  final Map<int, Timer> _windowsTimers = {};

  static const _channelId = 'habit_reminders';

  @override
  Future<void> initialize({void Function(String habitId)? onTap}) async {
    if (_initialized || !remindersSupportedOnThisPlatform) return;
    try {
      tz_data.initializeTimeZones();
      try {
        final local = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(local.identifier));
      } on Object {
        // Fall back to the timezone package default (UTC); scheduling
        // converts from local DateTime, so this only affects DST edge
        // cases until the next refresh.
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          windows: WindowsInitializationSettings(
            appName: 'Habit Tracker',
            appUserModelId: 'com.powerkd.HabitTracker',
            guid: '8F3A2C41-6B7D-4E9A-A1C2-5D4E6F7A8B90',
          ),
          iOS: DarwinInitializationSettings(
            // Permission is requested only when the user enables a
            // reminder, never on launch.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) onTap?.call(payload);
        },
      );
      _initialized = true;
      // Cold start from a tapped notification: deliver its payload
      // the same way as a tap while running.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final payload = launch?.notificationResponse?.payload;
      if ((launch?.didNotificationLaunchApp ?? false) &&
          payload != null &&
          payload.isNotEmpty) {
        onTap?.call(payload);
      }
    } on Object catch (error) {
      debugPrint('Reminder initialization failed: $error');
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    // Windows has no notification permission prompt; toasts are
    // allowed unless disabled in system Settings.
    if (isWindowsPlatform) return true;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } on Object catch (error) {
      debugPrint('Reminder permission request failed: $error');
    }
    return false;
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    await initialize();
    if (isWindowsPlatform) return _initialized;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.areNotificationsEnabled() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final options = await ios?.checkPermissions();
        return options?.isEnabled ?? false;
      }
    } on Object catch (error) {
      debugPrint('Reminder permission check failed: $error');
    }
    return false;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required DateTime when,
    required String payload,
  }) async {
    await initialize();
    if (!_initialized) return;
    if (isWindowsPlatform) {
      _windowsTimers.remove(id)?.cancel();
      final delay = when.difference(DateTime.now());
      if (delay.isNegative) return;
      _windowsTimers[id] = Timer(delay, () {
        _windowsTimers.remove(id);
        unawaited(_showWindows(id, title, body, payload));
      });
      return;
    }
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(when, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
          windows: const WindowsNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } on Object catch (error) {
      debugPrint('Reminder scheduling failed: $error');
    }
  }

  @override
  Future<void> cancel(int id) async {
    _windowsTimers.remove(id)?.cancel();
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: id);
    } on Object catch (error) {
      debugPrint('Reminder cancellation failed: $error');
    }
  }

  @override
  Future<void> openNotificationSettings() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.openAppNotificationSettings();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.openAppNotificationSettings();
      }
      // Windows: no API to open toast settings; the settings page
      // footer explains where to find them.
    } on Object catch (error) {
      debugPrint('Opening notification settings failed: $error');
    }
  }

  Future<void> _showWindows(
    int id,
    String title,
    String body,
    String payload,
  ) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          windows: WindowsNotificationDetails(),
        ),
        payload: payload,
      );
    } on Object catch (error) {
      debugPrint('Windows reminder display failed: $error');
    }
  }
}
