import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:habit_tracker/features/countdowns/data/countdown_tables.dart';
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
///   Purely additive — existing rows are never touched.
@DriftDatabase(
  tables: [Habits, CheckIns, Settings, FocusSessions, Todos, Countdowns],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'habit_tracker'));

  @override
  int get schemaVersion => 2;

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
    },
    beforeOpen: (details) async {
      // Required for the check_ins -> habits cascade delete and
      // the focus_sessions -> habits set-null.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
