import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:habit_tracker/features/countdowns/data/countdown_tables.dart';
import 'package:habit_tracker/features/daily_notes/data/daily_note_tables.dart';
import 'package:habit_tracker/features/focus/data/focus_tables.dart';
import 'package:habit_tracker/features/habits/data/habit_tables.dart';
import 'package:habit_tracker/features/settings/data/settings_table.dart';
import 'package:habit_tracker/features/todos/data/todo_tables.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift).
///
/// Schema history:
/// - v1: habits, check-ins, settings (Daymark 1.0).
/// - v2: + focus_sessions, todos, countdowns (Daymark 1.1).
/// - v3: + daily_notes, weekly_reflections (Daymark 1.2).
/// - v4: + nullable reminder columns on todos/countdowns
///   (Daymark 2.3). Purely additive — existing rows are never
///   touched and read back with reminders off.
@DriftDatabase(
  tables: [
    Habits,
    CheckIns,
    Settings,
    FocusSessions,
    Todos,
    Countdowns,
    DailyNotes,
    WeeklyReflections,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'habit_tracker'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        // v1 -> v2: new feature tables only. Habits, check-ins,
        // and settings keep every row exactly as they were.
        await migrator.createTable(focusSessions);
        await migrator.createTable(todos);
        await migrator.createTable(countdowns);
      }
      if (from < 3) {
        // v2 -> v3: daily notes + weekly reflections only.
        // Habits, check-ins, focus, todos, countdowns, and
        // settings keep every row exactly as they were.
        await migrator.createTable(dailyNotes);
        await migrator.createTable(weeklyReflections);
      }
      if (from == 2 || from == 3) {
        // v3 -> v4: nullable reminder columns only. (From v1 the
        // todos/countdowns tables were just created above with
        // the current definition, columns included.)
        await migrator.addColumn(todos, todos.reminderMinutes);
        await migrator.addColumn(countdowns, countdowns.reminderDaysBefore);
        await migrator.addColumn(countdowns, countdowns.reminderMinutes);
      }
    },
    beforeOpen: (details) async {
      // Required for the check_ins -> habits cascade delete and
      // the focus_sessions -> habits set-null.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
