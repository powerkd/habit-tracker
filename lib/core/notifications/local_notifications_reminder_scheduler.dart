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

  void Function(String habitId)? _onTap;
  void Function(String habitId)? _onCheckIn;
  String _checkInActionLabel = 'Check in';

  /// Windows has no package identity in our unpackaged/Inno build,
  /// so OS-scheduled toasts cannot be cancelled reliably
  /// (flutter_local_notifications documents cancel as a no-op
  /// without MSIX). Windows reminders therefore use in-app timers
  /// that show the toast at fire time; cancelling and rescheduling
  /// stay exact, at the cost of requiring the app to be running
  /// (tray counts).
  final Map<int, Timer> _windowsTimers = {};

  static const _channelId = 'habit_reminders';

  /// Routes a notification response: the check-in action records
  /// a check-in, a body tap opens the habit. Windows reports the
  /// toast action's arguments as the payload, hence the
  /// `check_in:<habitId>` encoding there.
  void _handleResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    const prefix = '$checkInNotificationActionId:';
    if (response.actionId == checkInNotificationActionId) {
      _onCheckIn?.call(payload);
    } else if (payload.startsWith(prefix)) {
      _onCheckIn?.call(payload.substring(prefix.length));
    } else {
      _onTap?.call(payload);
    }
  }

  @override
  Future<void> initialize({
    void Function(String habitId)? onTap,
    void Function(String habitId)? onCheckIn,
    String? checkInActionLabel,
  }) async {
    // Keep callbacks current even after first initialization
    // (the shell re-initializes on every resume).
    if (onTap != null) _onTap = onTap;
    if (onCheckIn != null) _onCheckIn = onCheckIn;
    if (checkInActionLabel != null) {
      _checkInActionLabel = checkInActionLabel;
    }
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
        settings: InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          windows: WindowsInitializationSettings(
            appName: 'Daymark',
            appUserModelId: 'com.powerkd.HabitTracker',
            guid: '8F3A2C41-6B7D-4E9A-A1C2-5D4E6F7A8B90',
          ),
          iOS: DarwinInitializationSettings(
            // Permission is requested only when the user enables a
            // reminder, never on launch.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
            notificationCategories: [
              DarwinNotificationCategory(
                reminderNotificationCategoryId,
                actions: [
                  DarwinNotificationAction.plain(
                    checkInNotificationActionId,
                    _checkInActionLabel,
                    options: {DarwinNotificationActionOption.foreground},
                  ),
                ],
              ),
            ],
          ),
        ),
        onDidReceiveNotificationResponse: _handleResponse,
      );
      _initialized = true;
      // Cold start from a tapped notification: deliver its payload
      // the same way as a tap while running.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        _handleResponse(response);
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
    required String checkInActionLabel,
    bool showCheckInAction = true,
  }) async {
    await initialize();
    if (!_initialized) return;
    if (isWindowsPlatform) {
      _windowsTimers.remove(id)?.cancel();
      final delay = when.difference(DateTime.now());
      if (delay.isNegative) return;
      _windowsTimers[id] = Timer(delay, () {
        _windowsTimers.remove(id);
        unawaited(
          _showWindows(
            id,
            title,
            body,
            payload,
            checkInActionLabel,
            showCheckInAction,
          ),
        );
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
            actions: showCheckInAction
                ? [
                    AndroidNotificationAction(
                      checkInNotificationActionId,
                      checkInActionLabel,
                      showsUserInterface: true,
                    ),
                  ]
                : null,
          ),
          iOS: DarwinNotificationDetails(
            categoryIdentifier: showCheckInAction
                ? reminderNotificationCategoryId
                : null,
          ),
          windows: WindowsNotificationDetails(
            actions: showCheckInAction
                ? [
                    WindowsAction(
                      content: checkInActionLabel,
                      arguments: '$checkInNotificationActionId:$payload',
                    ),
                  ]
                : const [],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } on Object catch (error) {
      debugPrint('Reminder scheduling failed: $error');
    }
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    required String channelName,
  }) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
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
      );
    } on Object catch (error) {
      debugPrint('Instant notification failed: $error');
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
    String checkInActionLabel,
    bool showCheckInAction,
  ) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          windows: WindowsNotificationDetails(
            actions: showCheckInAction
                ? [
                    WindowsAction(
                      content: checkInActionLabel,
                      arguments: '$checkInNotificationActionId:$payload',
                    ),
                  ]
                : const [],
          ),
        ),
        payload: payload,
      );
    } on Object catch (error) {
      debugPrint('Windows reminder display failed: $error');
    }
  }
}
