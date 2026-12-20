import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// The v1 (Daymark 1.0) schema, exactly as shipped: habits,
/// check_ins, settings — user_version 1.
void _createV1Schema(sqlite.Database db) {
  db.execute('''
    CREATE TABLE habits (
      id TEXT NOT NULL PRIMARY KEY,
      name TEXT NOT NULL,
      note TEXT,
      color_value INTEGER NOT NULL,
      target_count INTEGER NOT NULL DEFAULT 1,
      schedule_mask INTEGER NOT NULL,
      reminder_minutes INTEGER,
      sort_order INTEGER NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    );
    CREATE TABLE check_ins (
      habit_id TEXT NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
      date TEXT NOT NULL,
      count INTEGER NOT NULL,
      target_snapshot INTEGER NOT NULL,
      PRIMARY KEY (habit_id, date)
    );
    CREATE TABLE settings (
      key TEXT NOT NULL PRIMARY KEY,
      value TEXT NOT NULL
    );
    PRAGMA user_version = 1;
  ''');
}

void main() {
  test('v1 -> v2 migration preserves all existing user data', () async {
    final raw = sqlite.sqlite3.openInMemory();
    _createV1Schema(raw);
    raw.execute(
      "INSERT INTO habits VALUES ('h1', 'Calculus', 'Stewart', "
      '4280391411, 2, 127, 1260, 0, 1765000000000, 1765000000000)',
    );
    raw.execute("INSERT INTO check_ins VALUES ('h1', '2026-12-20', 2, 2)");
    raw.execute("INSERT INTO settings VALUES ('themeMode', 'dark')");
    raw.execute("INSERT INTO settings VALUES ('language', 'zh')");

    // Opening the v2 database over the v1 file runs the migration.
    final database = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(database.close);

    final habits = await database.select(database.habits).get();
    expect(habits, hasLength(1));
    expect(habits.single.name, 'Calculus');
    expect(habits.single.note, 'Stewart');
    expect(habits.single.targetCount, 2);
    expect(habits.single.reminderMinutes, 1260);

    final checkIns = await database.select(database.checkIns).get();
    expect(checkIns, hasLength(1));
    expect(checkIns.single.count, 2);

    final settings = await database.select(database.settings).get();
    expect(
      {for (final row in settings) row.key: row.value},
      {'themeMode': 'dark', 'language': 'zh'},
    );

    // New tables exist and start empty, and are writable.
    expect(await database.select(database.focusSessions).get(), isEmpty);
    expect(await database.select(database.todos).get(), isEmpty);
    expect(await database.select(database.countdowns).get(), isEmpty);
    await database
        .into(database.todos)
        .insert(
          TodosCompanion.insert(
            id: 't1',
            title: 'After migration',
            dueDate: '2026-12-21',
            sortOrder: 0,
            createdAt: 1765000000000,
            updatedAt: 1765000000000,
            priority: const Value(1),
          ),
        );
    expect(await database.select(database.todos).get(), hasLength(1));
    expect(database.schemaVersion, 2);
  });

  test('fresh install creates the full v2 schema', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    expect(await database.select(database.habits).get(), isEmpty);
    expect(await database.select(database.focusSessions).get(), isEmpty);
    expect(await database.select(database.todos).get(), isEmpty);
    expect(await database.select(database.countdowns).get(), isEmpty);
  });
}
