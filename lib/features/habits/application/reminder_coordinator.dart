import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';

/// Localized notification text, resolved by the provider layer from
/// the current locale so this coordinator stays UI-free.
class ReminderStrings {
  const ReminderStrings({
    required this.channelName,
    required this.checkInActionLabel,
    required this.progressBody,
  });

  final String channelName;

  /// Title of the notification check-in action button.
  final String checkInActionLabel;

  /// Body text with today's progress, e.g. "1 to go today (1/2)".
  /// For a reminder firing on a later day, count is 0.
  final String Function(int remaining, int count, int target) progressBody;
}

/// Keeps pending reminder notifications in sync with habit data.
///
/// Refresh triggers: app start, app resume, habit create/update/
/// delete, and check-in changes (completing today skips today's
/// reminder; un-completing restores it if still in the future).
/// Scheduling is next-occurrence only — each refresh replaces the
/// habit's single pending notification.
class ReminderCoordinator {
  ReminderCoordinator({
    required this._repository,
    required this._scheduler,
    required this._strings,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final HabitRepository _repository;
  final ReminderScheduler _scheduler;
  final ReminderStrings _strings;
  final DateTime Function() _clock;

  Future<void> initialize({
    void Function(String habitId)? onTap,
    void Function(String habitId)? onCheckIn,
  }) => _scheduler.initialize(
    onTap: onTap,
    onCheckIn: onCheckIn,
    checkInActionLabel: _strings.checkInActionLabel,
  );

  /// Requests OS notification permission. Called only when the user
  /// enables a reminder, never on launch.
  Future<bool> requestPermission() => _scheduler.requestPermission();

  Future<bool> areNotificationsEnabled() =>
      _scheduler.areNotificationsEnabled();

  Future<void> openNotificationSettings() =>
      _scheduler.openNotificationSettings();

  /// Reschedules every habit's reminder from current data.
  Future<void> refreshAll() async {
    final habits = await _repository.getHabits();
    final today = LocalDate.fromDateTime(_clock());
    final checkIns = await _repository.watchCheckInsInRange(today, today).first;
    final byHabitId = {for (final c in checkIns) c.habitId: c};
    for (final habit in habits) {
      await _scheduleFor(habit, todayCheckIn: byHabitId[habit.id]);
    }
  }

  /// Reschedules one habit after it or its check-in changed.
  Future<void> refreshHabit(String habitId) async {
    final habits = await _repository.getHabits();
    Habit? habit;
    for (final candidate in habits) {
      if (candidate.id == habitId) habit = candidate;
    }
    if (habit == null) {
      await cancelHabit(habitId);
      return;
    }
    final today = LocalDate.fromDateTime(_clock());
    final checkIns = await _repository.watchCheckInsInRange(today, today).first;
    await _scheduleFor(
      habit,
      todayCheckIn: checkIns.where((c) => c.habitId == habitId).firstOrNull,
    );
  }

  Future<void> cancelHabit(String habitId) =>
      _scheduler.cancel(reminderNotificationId(habitId));

  Future<void> _scheduleFor(
    Habit habit, {
    required CheckIn? todayCheckIn,
  }) async {
    final id = reminderNotificationId(habit.id);
    final next = nextReminderOccurrence(
      habit,
      now: _clock(),
      todayCheckIn: todayCheckIn,
    );
    if (next == null) {
      await _scheduler.cancel(id);
      return;
    }
    // Progress body: today's count when the reminder fires today,
    // a fresh 0/target when it fires on a later day.
    final firesToday =
        LocalDate.fromDateTime(next) == LocalDate.fromDateTime(_clock());
    final count = firesToday ? (todayCheckIn?.count ?? 0) : 0;
    final target = firesToday
        ? (todayCheckIn?.targetSnapshot ?? habit.targetCount)
        : habit.targetCount;
    final remaining = (target - count).clamp(1, target);
    await _scheduler.schedule(
      id: id,
      title: habit.name,
      body: _strings.progressBody(remaining, count, target),
      channelName: _strings.channelName,
      when: next,
      payload: habit.id,
      checkInActionLabel: _strings.checkInActionLabel,
    );
  }
}
