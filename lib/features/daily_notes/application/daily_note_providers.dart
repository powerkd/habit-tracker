import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/daily_notes/data/drift_daily_note_repository.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

final dailyNoteRepositoryProvider = Provider<DriftDailyNoteRepository>((ref) {
  return DriftDailyNoteRepository(ref.watch(appDatabaseProvider));
});

/// All daily notes, newest first.
final dailyNotesProvider = StreamProvider<List<DailyNote>>((ref) {
  return ref.watch(dailyNoteRepositoryProvider).watchNotes();
});

/// Today's note, or null when today has no mark yet.
final todayNoteProvider = Provider<AsyncValue<DailyNote?>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(dailyNotesProvider)
      .whenData(
        (notes) => notes.where((note) => note.date == today).firstOrNull,
      );
});

/// All weekly reflections, newest week first.
final weeklyReflectionsProvider = StreamProvider<List<WeeklyReflection>>((ref) {
  return ref.watch(dailyNoteRepositoryProvider).watchReflections();
});

class DailyNoteActions {
  DailyNoteActions(this._repository);

  final DriftDailyNoteRepository _repository;

  /// Saves (or, when everything is empty, deletes) a day's note.
  Future<DailyNote?> save({
    required LocalDate date,
    String? text,
    Mood? mood,
    int? energy,
  }) =>
      _repository.saveNote(date: date, text: text, mood: mood, energy: energy);

  Future<void> delete(LocalDate date) => _repository.deleteNote(date);

  Future<WeeklyReflection?> saveReflection({
    required LocalDate weekStart,
    required String text,
  }) => _repository.saveReflection(weekStart: weekStart, text: text);
}

final dailyNoteActionsProvider = Provider<DailyNoteActions>((ref) {
  return DailyNoteActions(ref.watch(dailyNoteRepositoryProvider));
});
