import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';

class ScheduledCall {
  ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime when;
  final String payload;
}

/// In-memory [ReminderScheduler] recording every call.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permissionGranted = true});

  bool permissionGranted;
  final List<ScheduledCall> scheduled = [];
  final List<int> cancelled = [];
  int permissionRequests = 0;
  bool initialized = false;

  @override
  Future<void> initialize({void Function(String habitId)? onTap}) async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<bool> areNotificationsEnabled() async => permissionGranted;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required DateTime when,
    required String payload,
  }) async {
    scheduled.removeWhere((call) => call.id == id);
    scheduled.add(
      ScheduledCall(
        id: id,
        title: title,
        body: body,
        when: when,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.removeWhere((call) => call.id == id);
  }

  @override
  Future<void> openNotificationSettings() async {}
}
