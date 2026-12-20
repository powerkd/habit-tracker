import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/backup/backup_service.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/daily_notes/data/drift_daily_note_repository.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/data/drift_focus_repository.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase database;
  late DriftHabitRepository habits;
  late BackupService backup;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    habits = DriftHabitRepository(database);
    backup = BackupService(
      database,
      clock: () => DateTime.utc(2026, 12, 14, 10),
    );
  });

  tearDown(() => database.close());

  test(
    'export then import into a fresh database restores everything',
    () async {
      final habit = await habits.createHabit(
        name: 'Read',
        colorValue: 0xFF007AFF,
        targetCount: 2,
        schedule: WeekdaySchedule.fromWeekdays({1, 3, 5}),
        reminderMinutes: 1260,
      );
      await habits.incrementCheckIn(habit.id, LocalDate(2026, 12, 14));
      await DriftSettingsRepository(database)
          .save(const AppSettings(themeMode: AppThemeMode.dark));

      final exported = await backup.exportBackup();

      final otherDatabase = AppDatabase(NativeDatabase.memory());
      addTearDown(otherDatabase.close);
      await BackupService(otherDatabase).importBackup(exported);

      final restoredHabits = await DriftHabitRepository(otherDatabase)
          .getHabits();
      expect(restoredHabits.single.name, 'Read');
      expect(restoredHabits.single.reminderMinutes, 1260);
      final restoredCheckIns = await DriftHabitRepository(otherDatabase)
          .watchCheckInsForHabit(habit.id)
          .first;
      expect(restoredCheckIns.single.count, 1);
      expect(
        (await DriftSettingsRepository(otherDatabase).load()).themeMode,
        AppThemeMode.dark,
      );
    },
  );

  test('v3 export/import carries focus, todos, countdowns, marks', () async {
    final habit = await habits.createHabit(
      name: 'Calculus',
      colorValue: 0xFF007AFF,
      schedule: WeekdaySchedule.everyDay,
    );
    await DriftFocusRepository(database)
        .startSession(plannedMinutes: 50, habitId: habit.id);
    await DriftTodoRepository(database)
        .createTodo(title: 'Homework', dueDate: LocalDate(2026, 12, 14));
    await DriftCountdownRepository(database).createCountdown(
      title: 'Exam',
      targetAt: DateTime.utc(2027, 3, 6),
      colorValue: 0xFF007AFF,
    );
    await DriftDailyNoteRepository(database).saveNote(
      date: LocalDate(2026, 12, 14),
      text: 'First mark',
      mood: Mood.calm,
      energy: 4,
    );
    await DriftDailyNoteRepository(
      database,
    ).saveReflection(weekStart: LocalDate(2026, 12, 14), text: 'Steady week');

    final exported = await backup.exportBackup();
    final otherDatabase = AppDatabase(NativeDatabase.memory());
    addTearDown(otherDatabase.close);
    await BackupService(otherDatabase).importBackup(exported);

    expect(
      await otherDatabase.select(otherDatabase.focusSessions).get(),
      hasLength(1),
    );
    expect(
      (await otherDatabase.select(otherDatabase.todos).get()).single.title,
      'Homework',
    );
    expect(
      (await otherDatabase.select(otherDatabase.countdowns).get()).single.title,
      'Exam',
    );
    final notes = await otherDatabase.select(otherDatabase.dailyNotes).get();
    expect(notes.single.noteText, 'First mark');
    expect(notes.single.mood, 'calm');
    final reflections = await otherDatabase
        .select(otherDatabase.weeklyReflections)
        .get();
    expect(reflections.single.reflectionText, 'Steady week');
  });

  test('import replaces existing data wholesale', () async {
    await habits.createHabit(
      name: 'Old habit',
      colorValue: 1,
      schedule: WeekdaySchedule.everyDay,
    );
    final exported = await backup.exportBackup();

    await habits.createHabit(
      name: 'Extra habit',
      colorValue: 2,
      schedule: WeekdaySchedule.everyDay,
    );
    expect(await habits.getHabits(), hasLength(2));

    await backup.importBackup(exported);
    final after = await habits.getHabits();
    expect(after.map((h) => h.name), ['Old habit']);
  });

  test('malformed import leaves existing data intact', () async {
    await habits.createHabit(
      name: 'Keep me',
      colorValue: 1,
      schedule: WeekdaySchedule.everyDay,
    );

    await expectLater(
      backup.importBackup('{"version":99}'),
      throwsA(isA<BackupFormatException>()),
    );
    expect((await habits.getHabits()).single.name, 'Keep me');
  });
}
