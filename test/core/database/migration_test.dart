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
    expect(database.schemaVersion, 4);
  });

  test('fresh install creates the full v4 schema', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    expect(await database.select(database.habits).get(), isEmpty);
    expect(await database.select(database.focusSessions).get(), isEmpty);
    expect(await database.select(database.todos).get(), isEmpty);
    expect(await database.select(database.countdowns).get(), isEmpty);
    expect(await database.select(database.dailyNotes).get(), isEmpty);
    expect(await database.select(database.weeklyReflections).get(), isEmpty);
  });

  test('v2 -> v4 migration preserves focus, todos, countdowns', () async {
    final raw = sqlite.sqlite3.openInMemory();
    _createV1Schema(raw);
    // v2 additions, exactly as Daymark 1.1 shipped them.
    raw.execute('''
      CREATE TABLE focus_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        habit_id TEXT REFERENCES habits (id) ON DELETE SET NULL,
        started_at INTEGER NOT NULL,
        ended_at INTEGER,
        planned_minutes INTEGER NOT NULL,
        actual_seconds INTEGER NOT NULL DEFAULT 0,
        accumulated_seconds INTEGER NOT NULL DEFAULT 0,
        last_resumed_at INTEGER,
        status TEXT NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE todos (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        note TEXT,
        due_date TEXT NOT NULL,
        due_minutes INTEGER,
        priority INTEGER NOT NULL DEFAULT 1,
        completed_at INTEGER,
        sort_order INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE countdowns (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        target_at INTEGER NOT NULL,
        all_day INTEGER NOT NULL DEFAULT 1,
        repeat_rule TEXT NOT NULL DEFAULT 'none',
        color_value INTEGER NOT NULL,
        note TEXT,
        archived_at INTEGER,
        sort_order INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      PRAGMA user_version = 2;
    ''');
    raw.execute(
      "INSERT INTO habits VALUES ('h1', 'Calculus', NULL, "
      '4280391411, 1, 127, NULL, 0, 1765000000000, 1765000000000)',
    );
    raw.execute("INSERT INTO check_ins VALUES ('h1', '2026-12-20', 1, 1)");
    raw.execute("INSERT INTO settings VALUES ('language', 'zh')");
    raw.execute(
      "INSERT INTO focus_sessions VALUES ('f1', 'h1', 1765000000000, "
      "1765003600000, 60, 3600, 3600, NULL, 'completed', NULL, "
      '1765000000000, 1765003600000)',
    );
    raw.execute(
      "INSERT INTO todos VALUES ('t1', 'Homework', NULL, '2026-12-21', "
      'NULL, 2, NULL, 0, 1765000000000, 1765000000000)',
    );
    raw.execute(
      "INSERT INTO countdowns VALUES ('c1', 'Exam', 1790000000000, 1, "
      "'none', 4280391411, NULL, NULL, 0, 1765000000000, 1765000000000)",
    );

    final database = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(database.close);

    expect(await database.select(database.habits).get(), hasLength(1));
    expect(await database.select(database.checkIns).get(), hasLength(1));
    final focus = await database.select(database.focusSessions).get();
    expect(focus.single.actualSeconds, 3600);
    expect(focus.single.habitId, 'h1');
    final todos = await database.select(database.todos).get();
    expect(todos.single.title, 'Homework');
    final countdowns = await database.select(database.countdowns).get();
    expect(countdowns.single.title, 'Exam');
    expect(await database.select(database.settings).get(), hasLength(1));

    // New tables exist, start empty, and are writable.
    expect(await database.select(database.dailyNotes).get(), isEmpty);
    await database
        .into(database.dailyNotes)
        .insert(
          DailyNotesCompanion.insert(
            date: '2026-12-21',
            noteText: const Value('First mark'),
            mood: const Value('calm'),
            createdAt: 1765000000000,
            updatedAt: 1765000000000,
          ),
        );
    expect(await database.select(database.dailyNotes).get(), hasLength(1));
    expect(database.schemaVersion, 4);
  });

  test('v3 -> v4 adds nullable reminder columns, rows preserved', () async {
    final raw = sqlite.sqlite3.openInMemory();
    _createV1Schema(raw);
    raw.execute('''
      CREATE TABLE focus_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        habit_id TEXT REFERENCES habits (id) ON DELETE SET NULL,
        started_at INTEGER NOT NULL, ended_at INTEGER,
        planned_minutes INTEGER NOT NULL,
        actual_seconds INTEGER NOT NULL DEFAULT 0,
        accumulated_seconds INTEGER NOT NULL DEFAULT 0,
        last_resumed_at INTEGER, status TEXT NOT NULL, note TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      );
      CREATE TABLE todos (
        id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, note TEXT,
        due_date TEXT NOT NULL, due_minutes INTEGER,
        priority INTEGER NOT NULL DEFAULT 1, completed_at INTEGER,
        sort_order INTEGER NOT NULL,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      );
      CREATE TABLE countdowns (
        id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL,
        target_at INTEGER NOT NULL, all_day INTEGER NOT NULL DEFAULT 1,
        repeat_rule TEXT NOT NULL DEFAULT 'none',
        color_value INTEGER NOT NULL, note TEXT, archived_at INTEGER,
        sort_order INTEGER NOT NULL,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      );
      CREATE TABLE daily_notes (
        date TEXT NOT NULL PRIMARY KEY, note_text TEXT, mood TEXT,
        energy INTEGER, created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE weekly_reflections (
        week_start TEXT NOT NULL PRIMARY KEY, reflection_text TEXT NOT NULL,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      );
      PRAGMA user_version = 3;
    ''');
    raw.execute(
      "INSERT INTO todos VALUES ('t1', 'Homework', NULL, '2026-12-21', "
      'NULL, 1, NULL, 0, 1765000000000, 1765000000000)',
    );
    raw.execute(
      "INSERT INTO countdowns VALUES ('c1', 'Exam', 1790000000000, 1, "
      "'none', 4280391411, NULL, NULL, 0, 1765000000000, 1765000000000)",
    );

    final database = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(database.close);

    final todos = await database.select(database.todos).get();
    expect(todos.single.title, 'Homework');
    expect(todos.single.reminderMinutes, isNull);
    final countdowns = await database.select(database.countdowns).get();
    expect(countdowns.single.title, 'Exam');
    expect(countdowns.single.reminderDaysBefore, isNull);
    expect(countdowns.single.reminderMinutes, isNull);

    // New columns are writable.
    await (database.update(database.todos)..where((row) => row.id.equals('t1')))
        .write(const TodosCompanion(reminderMinutes: Value(540)));
    await (database.update(
      database.countdowns,
    )..where((row) => row.id.equals('c1'))).write(
      const CountdownsCompanion(
        reminderDaysBefore: Value(1),
        reminderMinutes: Value(540),
      ),
    );
    expect(
      (await database.select(database.todos).get()).single.reminderMinutes,
      540,
    );
    expect(database.schemaVersion, 4);
  });
}
