import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// Row <-> domain conversions for daily notes (also used by
/// the backup service).
extension DailyNoteRowMapper on DailyNoteRow {
  DailyNote toDomain() => DailyNote(
    date: LocalDate.parse(date),
    text: noteText,
    mood: mood == null ? null : Mood.values.byName(mood!),
    energy: energy,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
  );
}

extension DailyNoteMapper on DailyNote {
  DailyNotesCompanion toCompanion() => DailyNotesCompanion.insert(
    date: date.toString(),
    noteText: Value(text),
    mood: Value(mood?.name),
    energy: Value(energy),
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
  );
}

extension WeeklyReflectionRowMapper on WeeklyReflectionRow {
  WeeklyReflection toDomain() => WeeklyReflection(
    weekStart: LocalDate.parse(weekStart),
    text: reflectionText,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
  );
}

extension WeeklyReflectionMapper on WeeklyReflection {
  WeeklyReflectionsCompanion toCompanion() => WeeklyReflectionsCompanion.insert(
    weekStart: weekStart.toString(),
    reflectionText: text,
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
  );
}

/// Drift persistence for daily notes and weekly reflections.
/// Saving an empty note/reflection deletes its row, so the
/// tables only ever hold real marks.
class DriftDailyNoteRepository {
  DriftDailyNoteRepository(this._database, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _clock;

  /// All notes, newest first (history list order).
  Stream<List<DailyNote>> watchNotes() {
    final query = _database.select(_database.dailyNotes)
      ..orderBy([(row) => OrderingTerm.desc(row.date)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  /// Upserts the note for [date]; all-empty input deletes it.
  /// Returns the stored note, or null when deleted.
  Future<DailyNote?> saveNote({
    required LocalDate date,
    String? text,
    Mood? mood,
    int? energy,
  }) async {
    final trimmed = text?.trim();
    final cleanText = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    if (cleanText == null && mood == null && energy == null) {
      await deleteNote(date);
      return null;
    }
    final now = _clock().toUtc();
    final existing = await (_database.select(
      _database.dailyNotes,
    )..where((row) => row.date.equals('$date'))).getSingleOrNull();
    final note = DailyNote(
      date: date,
      text: cleanText,
      mood: mood,
      energy: energy,
      createdAt: existing == null
          ? now
          : DateTime.fromMillisecondsSinceEpoch(
              existing.createdAt,
              isUtc: true,
            ),
      updatedAt: now,
    );
    await _database
        .into(_database.dailyNotes)
        .insertOnConflictUpdate(note.toCompanion());
    return note;
  }

  Future<void> deleteNote(LocalDate date) async {
    await (_database.delete(
      _database.dailyNotes,
    )..where((row) => row.date.equals('$date'))).go();
  }

  /// All weekly reflections, newest week first.
  Stream<List<WeeklyReflection>> watchReflections() {
    final query = _database.select(_database.weeklyReflections)
      ..orderBy([(row) => OrderingTerm.desc(row.weekStart)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  /// Upserts the reflection for [weekStart]; blank deletes it.
  Future<WeeklyReflection?> saveReflection({
    required LocalDate weekStart,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      await (_database.delete(
        _database.weeklyReflections,
      )..where((row) => row.weekStart.equals('$weekStart'))).go();
      return null;
    }
    final now = _clock().toUtc();
    final existing = await (_database.select(
      _database.weeklyReflections,
    )..where((row) => row.weekStart.equals('$weekStart'))).getSingleOrNull();
    final reflection = WeeklyReflection(
      weekStart: weekStart,
      text: trimmed,
      createdAt: existing == null
          ? now
          : DateTime.fromMillisecondsSinceEpoch(
              existing.createdAt,
              isUtc: true,
            ),
      updatedAt: now,
    );
    await _database
        .into(_database.weeklyReflections)
        .insertOnConflictUpdate(reflection.toCompanion());
    return reflection;
  }
}
