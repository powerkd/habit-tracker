import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';

class ScheduledCall {
  ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.payload,
    required this.checkInActionLabel,
    this.showCheckInAction = true,
  });

  final int id;
  final String title;
  final String body;
  final DateTime when;
  final String payload;
  final String checkInActionLabel;
  final bool showCheckInAction;
}

/// In-memory [ReminderScheduler] recording every call.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permissionGranted = true});

  bool permissionGranted;
  final List<ScheduledCall> scheduled = [];
  final List<int> cancelled = [];
  final List<({int id, String title, String body})> shownInstant = [];
  int permissionRequests = 0;
  bool initialized = false;
  void Function(String habitId)? onTap;
  void Function(String habitId)? onCheckIn;
  String? checkInActionLabel;

  @override
  Future<void> initialize({
    void Function(String habitId)? onTap,
    void Function(String habitId)? onCheckIn,
    String? checkInActionLabel,
  }) async {
    initialized = true;
    this.onTap = onTap;
    this.onCheckIn = onCheckIn;
    this.checkInActionLabel = checkInActionLabel;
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
    required String checkInActionLabel,
    bool showCheckInAction = true,
  }) async {
    scheduled.removeWhere((call) => call.id == id);
    scheduled.add(
      ScheduledCall(
        id: id,
        title: title,
        body: body,
        when: when,
        payload: payload,
        checkInActionLabel: checkInActionLabel,
        showCheckInAction: showCheckInAction,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.removeWhere((call) => call.id == id);
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    required String channelName,
  }) async {
    shownInstant.add((id: id, title: title, body: body));
  }

  @override
  Future<void> openNotificationSettings() async {}
}
