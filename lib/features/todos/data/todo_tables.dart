import 'package:drift/drift.dart';

/// Drift table for one-off todos.
@DataClassName('TodoRow')
class Todos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();

  /// Local date string, `YYYY-MM-DD`.
  TextColumn get dueDate => text()();
  IntColumn get dueMinutes => integer().nullable()();
  IntColumn get reminderMinutes => integer().nullable()();

  /// TodoPriority index.
  IntColumn get priority => integer().withDefault(const Constant(1))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
