import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/notifications/local_notifications_reminder_scheduler.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';
import 'package:habit_tracker/features/habits/application/reminder_coordinator.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return DriftHabitRepository(ref.watch(appDatabaseProvider));
});

/// Platform notification service. Tests override with a fake.
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return LocalNotificationsReminderScheduler();
});

/// Keeps pending reminders in sync with habit data. Notification
/// text follows the system locale (the app has no manual language
/// setting yet) and is refreshed on app start/resume.
final reminderCoordinatorProvider = Provider<ReminderCoordinator>((ref) {
  final locale = ui.PlatformDispatcher.instance.locale;
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.contains(ui.Locale(locale.languageCode))
        ? ui.Locale(locale.languageCode)
        : const ui.Locale('en'),
  );
  return ReminderCoordinator(
    repository: ref.watch(habitRepositoryProvider),
    scheduler: ref.watch(reminderSchedulerProvider),
    todoRepository: DriftTodoRepository(ref.watch(appDatabaseProvider)),
    countdownRepository: DriftCountdownRepository(
      ref.watch(appDatabaseProvider),
    ),
    strings: ReminderStrings(
      channelName: l10n.reminderChannelName,
      checkInActionLabel: l10n.checkInAction,
      progressBody: (remaining, count, target) =>
          l10n.reminderProgressBody(remaining, count, target),
      planningChannelName: l10n.planningReminderChannelName,
      todoBody: l10n.todoReminderBody,
      countdownBody: (days) => days <= 0
          ? l10n.countdownReminderBodyToday
          : l10n.countdownReminderBodyDays(days),
    ),
  );
});

/// Whether reminder notifications are currently allowed by the OS.
/// Invalidate after returning from system settings.
final notificationPermissionProvider = FutureProvider<bool>((ref) {
  return ref.watch(reminderCoordinatorProvider).areNotificationsEnabled();
});

/// The current local date. Kept in a notifier so the UI can refresh it
/// when the app resumes after midnight, and tests can pin a fixed date
/// by overriding this provider.
class TodayController extends Notifier<LocalDate> {
  @override
  LocalDate build() => LocalDate.today();

  /// Recomputes today; a no-op unless the date actually rolled over.
  void refresh() {
    final now = LocalDate.today();
    if (now != state) state = now;
  }
}

final todayProvider = NotifierProvider<TodayController, LocalDate>(
  TodayController.new,
);

/// All habits in display order, updating live as data changes.
final habitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(habitRepositoryProvider).watchHabits();
});

/// Today's check-ins, keyed by habit id.
final todayCheckInsProvider = StreamProvider<Map<String, CheckIn>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(habitRepositoryProvider)
      .watchCheckInsInRange(today, today)
      .map((checkIns) => {for (final c in checkIns) c.habitId: c});
});

/// Habits scheduled for today, each with its check-in progress.
final todayHabitsProvider = Provider<AsyncValue<List<HabitDayProgress>>>((ref) {
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider);
  final checkIns = ref.watch(todayCheckInsProvider);
  return habits.when(
    data: (habits) => checkIns.when(
      data: (byHabitId) => AsyncValue.data([
        for (final habit in habits)
          if (habit.schedule.isScheduledOn(today))
            HabitDayProgress(habit: habit, checkIn: byHabitId[habit.id]),
      ]),
      error: AsyncValue.error,
      loading: AsyncValue.loading,
    ),
    error: AsyncValue.error,
    loading: AsyncValue.loading,
  );
});

/// Check-ins in the last 30 days (today included), for the All
/// list's per-habit completion rate.
final recentCheckInsProvider = StreamProvider<List<CheckIn>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(habitRepositoryProvider)
      .watchCheckInsInRange(today.addDays(-29), today);
});

/// Last-30-days completion rate per habit id (0..1), or null for
/// a habit with no countable scheduled days yet. Shown quietly in
/// the All list so habits can be scanned without opening each one.
final last30DayRatesProvider = Provider<Map<String, double?>>((ref) {
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider).asData?.value ?? const <Habit>[];
  final checkIns =
      ref.watch(recentCheckInsProvider).asData?.value ?? const <CheckIn>[];
  final byHabit = <String, List<CheckIn>>{};
  for (final checkIn in checkIns) {
    byHabit.putIfAbsent(checkIn.habitId, () => []).add(checkIn);
  }
  return {
    for (final habit in habits)
      habit.id: computeHabitStats(
        habit: habit,
        checkIns: byHabit[habit.id] ?? const [],
        today: today,
        windowStart: today.addDays(-29),
      ).completionRate,
  };
});

/// Write actions for the habits feature. Widgets call these instead of
/// touching the repository directly.
class HabitActions {
  HabitActions(this._repository, this._today, this._reminders);

  final HabitRepository _repository;
  final LocalDate Function() _today;
  final ReminderCoordinator _reminders;

  Future<void> increment(String habitId) async {
    await _repository.incrementCheckIn(habitId, _today());
    // Completing today skips today's reminder.
    await _reminders.refreshHabit(habitId);
  }

  Future<void> decrement(String habitId) async {
    await _repository.decrementCheckIn(habitId, _today());
    // Un-completing restores today's reminder if still upcoming.
    await _reminders.refreshHabit(habitId);
  }

  Future<Habit> create({
    required String name,
    String? note,
    required int colorValue,
    required int targetCount,
    required WeekdaySchedule schedule,
    int? reminderMinutes,
  }) async {
    final habit = await _repository.createHabit(
      name: name,
      note: note,
      colorValue: colorValue,
      targetCount: targetCount,
      schedule: schedule,
      reminderMinutes: reminderMinutes,
    );
    await _reminders.refreshHabit(habit.id);
    return habit;
  }

  Future<void> update(Habit habit) async {
    await _repository.updateHabit(habit);
    await _reminders.refreshHabit(habit.id);
  }

  Future<void> delete(String habitId) async {
    await _repository.deleteHabit(habitId);
    await _reminders.cancelHabit(habitId);
  }

  /// Persists a new display order (first id = top). Reminders are
  /// unaffected, so no coordinator refresh is needed.
  Future<void> reorder(List<String> orderedIds) {
    return _repository.reorderHabits(orderedIds);
  }
}

final habitActionsProvider = Provider<HabitActions>((ref) {
  return HabitActions(
    ref.watch(habitRepositoryProvider),
    () => ref.read(todayProvider),
    ref.watch(reminderCoordinatorProvider),
  );
});
