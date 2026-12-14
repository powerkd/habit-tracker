import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';

/// A habit paired with today's check-in progress, ready for display.
class HabitDayProgress {
  const HabitDayProgress({required this.habit, this.checkIn});

  final Habit habit;
  final CheckIn? checkIn;

  int get count => checkIn?.count ?? 0;

  /// Target judged against: the snapshot from when today's check-in was
  /// created, or the habit's current target before any check-in.
  int get target => checkIn?.targetSnapshot ?? habit.targetCount;

  bool get isComplete => count >= target;
}
