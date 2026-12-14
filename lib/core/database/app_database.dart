import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:habit_tracker/features/habits/data/habit_tables.dart';
import 'package:habit_tracker/features/settings/data/settings_table.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift).
///
/// [schemaVersion] is 1: the scaffold shipped with no tables and no
/// released version exists, so the first real schema is still v1.
/// Migrations will be added from the first schema change onward.
@DriftDatabase(tables: [Habits, CheckIns, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'habit_tracker'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Required for the check_ins -> habits cascade delete.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
