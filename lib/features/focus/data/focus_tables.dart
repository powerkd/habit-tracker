import 'package:drift/drift.dart';
import 'package:habit_tracker/features/habits/data/habit_tables.dart';

/// Drift table for focus sessions. Deleting a habit keeps its
/// sessions, just unlinked (SET NULL).
@DataClassName('FocusSessionRow')
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().nullable().references(Habits, #id, onDelete: KeyAction.setNull)();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get plannedMinutes => integer()();
  IntColumn get actualSeconds => integer().withDefault(const Constant(0))();
  IntColumn get accumulatedSeconds =>
      integer().withDefault(const Constant(0))();
  IntColumn get lastResumedAt => integer().nullable()();

  /// FocusStatus name.
  TextColumn get status => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
