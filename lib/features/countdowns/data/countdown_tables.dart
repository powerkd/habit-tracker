import 'package:drift/drift.dart';

/// Drift table for countdown / important dates.
@DataClassName('CountdownRow')
class Countdowns extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();

  /// Epoch milliseconds (UTC).
  IntColumn get targetAt => integer()();
  BoolColumn get allDay => boolean().withDefault(const Constant(true))();

  /// CountdownRepeat name.
  TextColumn get repeatRule => text().withDefault(const Constant('none'))();
  IntColumn get colorValue => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get reminderDaysBefore => integer().nullable()();
  IntColumn get reminderMinutes => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
