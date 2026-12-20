import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/daily_notes/data/drift_daily_note_repository.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

void main() {
  late AppDatabase database;
  late DriftDailyNoteRepository repository;
  var now = DateTime.utc(2026, 12, 21, 22);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftDailyNoteRepository(database, clock: () => now);
  });

  tearDown(() => database.close());

  test('save, update keeps createdAt, empty deletes', () async {
    final date = LocalDate(2026, 12, 21);
    final saved = await repository.saveNote(
      date: date,
      text: '  First mark  ',
      mood: Mood.calm,
      energy: 4,
    );
    expect(saved?.text, 'First mark');
    expect(saved?.createdAt, now);

    now = DateTime.utc(2026, 12, 21, 23);
    final updated = await repository.saveNote(
      date: date,
      text: 'Edited',
      mood: Mood.focused,
    );
    expect(updated?.createdAt, DateTime.utc(2026, 12, 21, 22));
    expect(updated?.updatedAt, now);
    expect(updated?.energy, isNull);

    final notes = await repository.watchNotes().first;
    expect(notes, hasLength(1));

    final deleted = await repository.saveNote(date: date, text: '   ');
    expect(deleted, isNull);
    expect(await repository.watchNotes().first, isEmpty);
  });

  test('mood-only note is stored; notes sort newest first', () async {
    await repository.saveNote(date: LocalDate(2026, 12, 20), mood: Mood.tired);
    await repository.saveNote(date: LocalDate(2026, 12, 21), text: 'Today');
    final notes = await repository.watchNotes().first;
    expect(notes.map((n) => n.date.toString()), ['2026-12-21', '2026-12-20']);
    expect(notes.last.mood, Mood.tired);
    expect(notes.last.text, isNull);
  });

  test('weekly reflection upserts and blank deletes', () async {
    final monday = LocalDate(2026, 12, 21);
    await repository.saveReflection(weekStart: monday, text: 'Steady');
    final updated = await repository.saveReflection(
      weekStart: monday,
      text: 'Steadier',
    );
    expect(updated?.text, 'Steadier');
    expect(await repository.watchReflections().first, hasLength(1));

    await repository.saveReflection(weekStart: monday, text: ' ');
    expect(await repository.watchReflections().first, isEmpty);
  });

  test('domain validation rejects blank text and bad energy', () {
    expect(
      () => DailyNote(
        date: LocalDate(2026, 12, 21),
        text: ' ',
        createdAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );
    expect(
      () => DailyNote(
        date: LocalDate(2026, 12, 21),
        energy: 6,
        createdAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );
    expect(
      () => WeeklyReflection(
        weekStart: LocalDate(2026, 12, 22), // Tuesday
        text: 'x',
        createdAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );
  });
}
