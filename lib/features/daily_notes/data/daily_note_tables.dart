import 'package:drift/drift.dart';

/// Drift table for daily notes (one sentence + mood per day).
@DataClassName('DailyNoteRow')
class DailyNotes extends Table {
  /// Local date string, `YYYY-MM-DD`, one note per day.
  TextColumn get date => text()();
  TextColumn get noteText => text().nullable()();

  /// Mood enum name, or null for text-only.
  TextColumn get mood => text().nullable()();

  /// Optional energy level, 1..5.
  IntColumn get energy => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

/// Drift table for weekly reflections, keyed by week Monday.
@DataClassName('WeeklyReflectionRow')
class WeeklyReflections extends Table {
  /// Monday of the week, `YYYY-MM-DD`.
  TextColumn get weekStart => text()();
  TextColumn get reflectionText => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {weekStart};
}
