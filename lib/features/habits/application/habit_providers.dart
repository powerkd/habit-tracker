import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return DriftHabitRepository(ref.watch(appDatabaseProvider));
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

/// Write actions for the habits feature. Widgets call these instead of
/// touching the repository directly.
class HabitActions {
  HabitActions(this._repository, this._today);

  final HabitRepository _repository;
  final LocalDate Function() _today;

  Future<void> increment(String habitId) =>
      _repository.incrementCheckIn(habitId, _today());

  Future<void> decrement(String habitId) =>
      _repository.decrementCheckIn(habitId, _today());

  Future<Habit> create({
    required String name,
    String? note,
    required int colorValue,
    required int targetCount,
    required WeekdaySchedule schedule,
    int? reminderMinutes,
  }) {
    return _repository.createHabit(
      name: name,
      note: note,
      colorValue: colorValue,
      targetCount: targetCount,
      schedule: schedule,
      reminderMinutes: reminderMinutes,
    );
  }

  Future<void> update(Habit habit) => _repository.updateHabit(habit);

  Future<void> delete(String habitId) => _repository.deleteHabit(habitId);
}

final habitActionsProvider = Provider<HabitActions>((ref) {
  return HabitActions(
    ref.watch(habitRepositoryProvider),
    () => ref.read(todayProvider),
  );
});
