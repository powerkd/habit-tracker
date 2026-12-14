import 'package:drift/drift.dart';

/// Drift table for habits. Row type is [HabitRow] to avoid clashing
/// with the domain `Habit` entity.
@DataClassName('HabitRow')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get note => text().nullable()();
  IntColumn get colorValue => integer()();
  IntColumn get targetCount => integer().withDefault(const Constant(1))();

  /// Weekday bitmask, Monday = bit 0 .. Sunday = bit 6.
  IntColumn get scheduleMask => integer()();

  /// Minutes after local midnight; null = no reminder.
  IntColumn get reminderMinutes => integer().nullable()();
  IntColumn get sortOrder => integer()();

  /// Epoch milliseconds (UTC).
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Drift table for daily check-ins, one row per (habit, local date).
/// Rows are deleted when the count returns to zero, and cascade-deleted
/// with their habit.
@DataClassName('CheckInRow')
class CheckIns extends Table {
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// Local date string, `YYYY-MM-DD`.
  TextColumn get date => text()();
  IntColumn get count => integer()();

  /// Habit target captured when the check-in was first created.
  IntColumn get targetSnapshot => integer()();

  @override
  Set<Column<Object>> get primaryKey => {habitId, date};
}
