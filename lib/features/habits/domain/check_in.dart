import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// One habit's progress on one local date. There is at most one check-in
/// per (habit, date); [count] accumulates taps and the row is deleted
/// when the count returns to zero, so a stored check-in always has
/// count >= 1.
class CheckIn {
  CheckIn({
    required this.habitId,
    required this.date,
    required this.count,
    required this.targetSnapshot,
  }) {
    if (count < 1) {
      throw ArgumentError.value(count, 'count', 'must be >= 1');
    }
    if (targetSnapshot < 1) {
      throw ArgumentError.value(
        targetSnapshot,
        'targetSnapshot',
        'must be >= 1',
      );
    }
  }

  final String habitId;
  final LocalDate date;
  final int count;

  /// The habit's target when this check-in was first created. Later
  /// target changes do not rewrite history: completion is judged
  /// against this snapshot.
  final int targetSnapshot;

  bool get isComplete => count >= targetSnapshot;

  int get remaining => isComplete ? 0 : targetSnapshot - count;

  CheckIn copyWith({int? count}) {
    return CheckIn(
      habitId: habitId,
      date: date,
      count: count ?? this.count,
      targetSnapshot: targetSnapshot,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CheckIn &&
      other.habitId == habitId &&
      other.date == date &&
      other.count == count &&
      other.targetSnapshot == targetSnapshot;

  @override
  int get hashCode => Object.hash(habitId, date, count, targetSnapshot);
}
