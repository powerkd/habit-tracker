import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift).
///
/// Scaffold stage: no tables yet. The habit/check-in schema is designed
/// in the next step; [schemaVersion] starts at 1 and migrations will be
/// added from the first schema change onward.
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'habit_tracker'));

  @override
  int get schemaVersion => 1;
}
