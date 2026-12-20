import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

/// Storage contract for habits and their check-ins.
///
/// Implemented by the Drift data layer; the domain and application
/// layers only depend on this interface.
abstract interface class HabitRepository {
  /// All habits ordered by sort order, emitting on every change.
  Stream<List<Habit>> watchHabits();

  Future<List<Habit>> getHabits();

  /// Creates a habit with a fresh UUID, appended after existing habits.
  Future<Habit> createHabit({
    required String name,
    String? note,
    required int colorValue,
    int targetCount = 1,
    required WeekdaySchedule schedule,
    int? reminderMinutes,
  });

  /// Persists edits to an existing habit, refreshing its updatedAt.
  Future<void> updateHabit(Habit habit);

  /// Hard-deletes the habit and, by cascade, all of its check-ins.
  Future<void> deleteHabit(String habitId);

  /// Rewrites sort orders to match [orderedIds] (first = top).
  Future<void> reorderHabits(List<String> orderedIds);

  /// Adds one to the habit's count on [date], creating the check-in
  /// with a target snapshot of the habit's current target if needed.
  /// An existing check-in keeps its original snapshot.
  Future<CheckIn> incrementCheckIn(String habitId, LocalDate date);

  /// Subtracts one from the count on [date]. Returns the updated
  /// check-in, or null when the count reached zero (row deleted) or
  /// there was nothing to decrement.
  Future<CheckIn?> decrementCheckIn(String habitId, LocalDate date);

  /// Check-ins with dates in the inclusive range, ordered by date.
  Stream<List<CheckIn>> watchCheckInsInRange(LocalDate from, LocalDate to);

  /// All check-ins for one habit, ordered by date.
  Stream<List<CheckIn>> watchCheckInsForHabit(String habitId);

  /// Every check-in, ordered by date (review / export).
  Stream<List<CheckIn>> watchAllCheckIns();
}
