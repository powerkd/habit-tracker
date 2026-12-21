import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

/// Localized notification text, resolved by the provider layer from
/// the current locale so this coordinator stays UI-free.
class ReminderStrings {
  const ReminderStrings({
    required this.channelName,
    required this.checkInActionLabel,
    required this.progressBody,
    this.planningChannelName,
    this.todoBody = 'Task reminder',
    this.countdownBody,
  });

  final String channelName;

  /// Title of the notification check-in action button.
  final String checkInActionLabel;

  /// Body text with today's progress, e.g. "1 to go today (1/2)".
  /// For a reminder firing on a later day, count is 0.
  final String Function(int remaining, int count, int target) progressBody;

  /// Channel for todo/countdown reminders (falls back to
  /// [channelName]).
  final String? planningChannelName;

  /// Body of a todo reminder notification.
  final String todoBody;

  /// Body of a countdown reminder, given days until the date
  /// (0 = today). Falls back to a plain English line.
  final String Function(int daysUntil)? countdownBody;
}

/// Keeps pending reminder notifications in sync with habit,
/// todo, and countdown data.
///
/// Refresh triggers: app start, app resume, habit create/update/
/// delete, check-in changes (completing today skips today's
/// reminder; un-completing restores it if still in the future),
/// and todo/countdown create/update/complete/archive/delete.
/// Scheduling is next-occurrence only — each refresh replaces the
/// item's single pending notification. Payloads: habit id as-is,
/// `todo:<id>`, `countdown:<id>`.
class ReminderCoordinator {
  ReminderCoordinator({
    required this._repository,
    required this._scheduler,
    required this._strings,
    this._todoRepository,
    this._countdownRepository,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final HabitRepository _repository;
  final DriftTodoRepository? _todoRepository;
  final DriftCountdownRepository? _countdownRepository;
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

  /// Reschedules every habit/todo/countdown reminder.
  Future<void> refreshAll() async {
    final habits = await _repository.getHabits();
    final today = LocalDate.fromDateTime(_clock());
    final checkIns = await _repository.watchCheckInsInRange(today, today).first;
    final byHabitId = {for (final c in checkIns) c.habitId: c};
    for (final habit in habits) {
      await _scheduleFor(habit, todayCheckIn: byHabitId[habit.id]);
    }
    final todoRepository = _todoRepository;
    if (todoRepository != null) {
      for (final todo in await todoRepository.getTodos()) {
        await _scheduleTodo(todo);
      }
    }
    final countdownRepository = _countdownRepository;
    if (countdownRepository != null) {
      for (final countdown in await countdownRepository.getCountdowns()) {
        await _scheduleCountdown(countdown);
      }
    }
  }

  /// Reschedules one todo after it changed (or cancels when it
  /// was deleted/completed or its reminder turned off).
  Future<void> refreshTodo(String todoId) async {
    final repository = _todoRepository;
    if (repository == null) return;
    Todo? todo;
    for (final candidate in await repository.getTodos()) {
      if (candidate.id == todoId) todo = candidate;
    }
    if (todo == null) {
      await cancelTodo(todoId);
      return;
    }
    await _scheduleTodo(todo);
  }

  Future<void> cancelTodo(String todoId) =>
      _scheduler.cancel(todoReminderNotificationId(todoId));

  Future<void> _scheduleTodo(Todo todo) async {
    final id = todoReminderNotificationId(todo.id);
    final next = todo.nextReminder(_clock());
    if (next == null) {
      await _scheduler.cancel(id);
      return;
    }
    await _scheduler.schedule(
      id: id,
      title: todo.title,
      body: _strings.todoBody,
      channelName: _strings.planningChannelName ?? _strings.channelName,
      when: next,
      payload: 'todo:${todo.id}',
      checkInActionLabel: _strings.checkInActionLabel,
      showCheckInAction: false,
    );
  }

  /// Reschedules one countdown after it changed.
  Future<void> refreshCountdown(String countdownId) async {
    final repository = _countdownRepository;
    if (repository == null) return;
    Countdown? countdown;
    for (final candidate in await repository.getCountdowns()) {
      if (candidate.id == countdownId) countdown = candidate;
    }
    if (countdown == null) {
      await cancelCountdown(countdownId);
      return;
    }
    await _scheduleCountdown(countdown);
  }

  Future<void> cancelCountdown(String countdownId) =>
      _scheduler.cancel(countdownReminderNotificationId(countdownId));

  Future<void> _scheduleCountdown(Countdown countdown) async {
    final id = countdownReminderNotificationId(countdown.id);
    final now = _clock();
    final next = countdown.nextReminder(now);
    if (next == null) {
      await _scheduler.cancel(id);
      return;
    }
    final daysUntil = countdown.daysUntil(LocalDate.fromDateTime(now));
    await _scheduler.schedule(
      id: id,
      title: countdown.title,
      body:
          _strings.countdownBody?.call(daysUntil) ??
          (daysUntil <= 0 ? 'Today' : '$daysUntil days left'),
      channelName: _strings.planningChannelName ?? _strings.channelName,
      when: next,
      payload: 'countdown:${countdown.id}',
      checkInActionLabel: _strings.checkInActionLabel,
      showCheckInAction: false,
    );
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
