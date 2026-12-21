import 'package:drift/drift.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/daily_notes/data/drift_daily_note_repository.dart';
import 'package:habit_tracker/features/focus/data/drift_focus_repository.dart';
import 'package:habit_tracker/features/habits/data/habit_mappers.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart'
    show deviceLocalSettingKeys;
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';

/// Exports and imports the whole database as versioned JSON.
///
/// Import is a whole replace inside one transaction: existing habits,
/// check-ins, and settings are deleted and the backup contents take
/// their place. Decoding/validation happens before anything is
/// touched, so a malformed backup leaves current data intact.
class BackupService {
  BackupService(this._database, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _clock;

  Future<String> exportBackup() async {
    final habitRows = await (_database.select(
      _database.habits,
    )..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])).get();
    final checkInRows = await (_database.select(
      _database.checkIns,
    )..orderBy([(row) => OrderingTerm.asc(row.date)])).get();
    final focusRows = await (_database.select(
      _database.focusSessions,
    )..orderBy([(row) => OrderingTerm.asc(row.startedAt)])).get();
    final todoRows = await (_database.select(
      _database.todos,
    )..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])).get();
    final countdownRows = await (_database.select(
      _database.countdowns,
    )..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])).get();
    final noteRows = await (_database.select(
      _database.dailyNotes,
    )..orderBy([(row) => OrderingTerm.asc(row.date)])).get();
    final reflectionRows = await (_database.select(
      _database.weeklyReflections,
    )..orderBy([(row) => OrderingTerm.asc(row.weekStart)])).get();
    final settingRows = await _database.select(_database.settings).get();
    return BackupCodec.encode(
      BackupData(
        exportedAt: _clock().toUtc(),
        habits: habitRows.map((row) => row.toDomain()).toList(),
        checkIns: checkInRows.map((row) => row.toDomain()).toList(),
        focusSessions: focusRows.map((row) => row.toDomain()).toList(),
        todos: todoRows.map((row) => row.toDomain()).toList(),
        countdowns: countdownRows.map((row) => row.toDomain()).toList(),
        dailyNotes: noteRows.map((row) => row.toDomain()).toList(),
        weeklyReflections: reflectionRows.map((row) => row.toDomain()).toList(),
        // Device-local values (auto-backup folder, window bounds,
        // last-run timestamps) never travel in a backup.
        settings: {
          for (final row in settingRows)
            if (!deviceLocalSettingKeys.contains(row.key)) row.key: row.value,
        },
      ),
    );
  }

  /// Throws [BackupFormatException] for malformed or unsupported input.
  Future<void> importBackup(String source) async {
    await importData(BackupCodec.decode(source));
  }

  /// Whole-replace import of already-decoded [data], so callers can
  /// preview a backup (counts, export date) before confirming.
  Future<void> importData(BackupData data) async {
    // Preserve this device's local settings (folder paths, window
    // bounds) across the whole-replace: a backup from another
    // machine must not point auto backup at its folders.
    final localRows = await (_database.select(
      _database.settings,
    )..where((row) => row.key.isIn(deviceLocalSettingKeys.toList()))).get();
    final preserved = {for (final row in localRows) row.key: row.value};
    await _database.transaction(() async {
      await _database.delete(_database.focusSessions).go();
      await _database.delete(_database.todos).go();
      await _database.delete(_database.countdowns).go();
      await _database.delete(_database.dailyNotes).go();
      await _database.delete(_database.weeklyReflections).go();
      await _database.delete(_database.checkIns).go();
      await _database.delete(_database.habits).go();
      await _database.delete(_database.settings).go();
      await _database.batch((batch) {
        batch.insertAll(
          _database.habits,
          data.habits.map((habit) => habit.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.checkIns,
          data.checkIns.map((checkIn) => checkIn.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.focusSessions,
          data.focusSessions.map((s) => s.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.todos,
          data.todos.map((t) => t.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.countdowns,
          data.countdowns.map((c) => c.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.dailyNotes,
          data.dailyNotes.map((n) => n.toCompanion()).toList(),
        );
        batch.insertAll(
          _database.weeklyReflections,
          data.weeklyReflections.map((r) => r.toCompanion()).toList(),
        );
        batch.insertAll(_database.settings, [
          for (final entry in data.settings.entries)
            if (!deviceLocalSettingKeys.contains(entry.key))
              SettingsCompanion.insert(key: entry.key, value: entry.value),
          for (final entry in preserved.entries)
            SettingsCompanion.insert(key: entry.key, value: entry.value),
        ]);
      });
    });
  }
}
