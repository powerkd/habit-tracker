import 'package:drift/drift.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/habit_mappers.dart';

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
    final settingRows = await _database.select(_database.settings).get();
    return BackupCodec.encode(
      BackupData(
        exportedAt: _clock().toUtc(),
        habits: habitRows.map((row) => row.toDomain()).toList(),
        checkIns: checkInRows.map((row) => row.toDomain()).toList(),
        settings: {for (final row in settingRows) row.key: row.value},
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
    await _database.transaction(() async {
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
        batch.insertAll(_database.settings, [
          for (final entry in data.settings.entries)
            SettingsCompanion.insert(key: entry.key, value: entry.value),
        ]);
      });
    });
  }
}
