import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/auto_backup.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/backup/backup_service.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

void main() {
  group('file naming', () {
    test('timestamped names sort chronologically and match pattern', () {
      final name = AutoBackupService.fileNameFor(
        DateTime(2026, 12, 21, 3, 5, 9),
      );
      expect(name, 'daymark-backup-20261221-030509.json');
      expect(AutoBackupService.isAutoBackupFileName(name), isTrue);
      expect(AutoBackupService.isAutoBackupFileName('notes.json'), isFalse);
      expect(
        AutoBackupService.isAutoBackupFileName(
          'daymark-backup-20261221-030509.json.tmp',
        ),
        isFalse,
      );
    });
  });

  group('isDue', () {
    final now = DateTime(2026, 12, 21, 10);
    int ms(DateTime t) => t.millisecondsSinceEpoch;

    test('never backed up is due', () {
      expect(
        AutoBackupService.isDue(
          lastAutoBackupAt: null,
          frequency: AutoBackupFrequency.daily,
          now: now,
        ),
        isTrue,
      );
    });

    test('daily: same calendar day not due, next day due', () {
      expect(
        AutoBackupService.isDue(
          lastAutoBackupAt: ms(DateTime(2026, 12, 21, 1)),
          frequency: AutoBackupFrequency.daily,
          now: now,
        ),
        isFalse,
      );
      expect(
        AutoBackupService.isDue(
          lastAutoBackupAt: ms(DateTime(2026, 12, 20, 23, 59)),
          frequency: AutoBackupFrequency.daily,
          now: now,
        ),
        isTrue,
      );
    });

    test('weekly: due after 7 days', () {
      expect(
        AutoBackupService.isDue(
          lastAutoBackupAt: ms(DateTime(2026, 12, 15, 10)),
          frequency: AutoBackupFrequency.weekly,
          now: now,
        ),
        isFalse,
      );
      expect(
        AutoBackupService.isDue(
          lastAutoBackupAt: ms(DateTime(2026, 12, 14, 10)),
          frequency: AutoBackupFrequency.weekly,
          now: now,
        ),
        isTrue,
      );
    });
  });

  group('rotation', () {
    test('keeps newest N, only pattern files ever deleted', () {
      final names = [
        'daymark-backup-20261218-100000.json',
        'daymark-backup-20261219-100000.json',
        'daymark-backup-20261220-100000.json',
        'daymark-backup-20261221-100000.json',
        'important-tax-documents.json',
        'daymark-backup-notes.json',
      ];
      expect(AutoBackupService.rotationDeletions(names, retention: 2), [
        'daymark-backup-20261218-100000.json',
        'daymark-backup-20261219-100000.json',
      ]);
      expect(AutoBackupService.rotationDeletions(names, retention: 7), isEmpty);
    });
  });

  group('sync prompt decision', () {
    SyncCandidate candidateAt(int exportedMs) => SyncCandidate(
      fileName: 'daymark-backup-20261221-100000.json',
      path: '/sync/daymark-backup-20261221-100000.json',
      data: BackupData(
        exportedAt: DateTime.fromMillisecondsSinceEpoch(
          exportedMs,
          isUtc: true,
        ),
        habits: const [],
        checkIns: const [],
        settings: const {},
      ),
    );

    test('newer than everything prompts', () {
      expect(
        AutoBackupService.shouldPrompt(
          candidate: candidateAt(2000000),
          lastAutoBackupAt: 1000000,
          lastImportedBackupAt: 1000000,
          dismissedKey: null,
        ),
        isTrue,
      );
    });

    test('our own just-written backup does not prompt (grace)', () {
      expect(
        AutoBackupService.shouldPrompt(
          candidate: candidateAt(1000000 + 60000),
          lastAutoBackupAt: 1000000,
          lastImportedBackupAt: null,
          dismissedKey: null,
        ),
        isFalse,
      );
    });

    test('already-imported or dismissed does not prompt', () {
      final candidate = candidateAt(2000000);
      expect(
        AutoBackupService.shouldPrompt(
          candidate: candidate,
          lastAutoBackupAt: null,
          lastImportedBackupAt: 2000000,
          dismissedKey: null,
        ),
        isFalse,
      );
      expect(
        AutoBackupService.shouldPrompt(
          candidate: candidate,
          lastAutoBackupAt: null,
          lastImportedBackupAt: null,
          dismissedKey: candidate.key,
        ),
        isFalse,
      );
    });
  });

  group('write + scan round trip', () {
    late AppDatabase database;
    late Directory dir;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      dir = await Directory.systemTemp.createTemp('daymark-auto-backup-');
    });

    tearDown(() async {
      await database.close();
      await dir.delete(recursive: true);
    });

    test('writes a decodable backup and rotates old ones', () async {
      // Pre-existing old backups + an unrelated file.
      for (final day in ['18', '19', '20']) {
        await File('${dir.path}/daymark-backup-202612$day-100000.json')
            .writeAsString('{}');
      }
      final keep = File('${dir.path}/keep-me.json');
      await keep.writeAsString('{}');

      final service = AutoBackupService(
        BackupService(database),
        clock: () => DateTime(2026, 12, 21, 10),
      );
      final written = await service.writeBackup(
        directory: dir.path,
        retention: 2,
      );
      expect(await written.exists(), isTrue);
      BackupCodec.decode(await written.readAsString()); // decodable

      final names = dir.listSync().map((e) => e.uri.pathSegments.last).toList();
      expect(names, contains('keep-me.json'));
      expect(names.where(AutoBackupService.isAutoBackupFileName).length, 2);
    });

    test('scan finds newer backup, ignores corrupt files', () async {
      final service = AutoBackupService(
        BackupService(database, clock: () => DateTime.utc(2026, 12, 21, 12)),
      );
      await service.writeBackup(directory: dir.path, retention: 7);
      await File('${dir.path}/daymark-backup-20261222-100000.json')
          .writeAsString('not json');

      final candidate = await service.scanForNewerBackup(
        directory: dir.path,
        lastAutoBackupAt: DateTime.utc(2026, 12, 20).millisecondsSinceEpoch,
        lastImportedBackupAt: null,
        dismissedKey: null,
      );
      expect(candidate, isNotNull);
      expect(candidate!.data.exportedAt, DateTime.utc(2026, 12, 21, 12));
    });
  });

  group('device-local settings', () {
    test('export excludes folder paths; import preserves local ones', () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await DriftSettingsRepository(database).save(
        const AppSettings(
          autoBackupEnabled: true,
          autoBackupDirectory: r'C:\Users\me\OneDrive\Daymark',
          lastAutoBackupAt: 12345,
        ),
      );
      final exported = await BackupService(database).exportBackup();
      expect(exported, isNot(contains('OneDrive')));
      expect(exported, isNot(contains('autoBackupDirectory')));
      // Portable preference still travels.
      expect(exported, contains('autoBackupEnabled'));

      // Another machine's backup must not clobber the local folder.
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      await DriftSettingsRepository(other)
          .save(const AppSettings(autoBackupDirectory: r'D:\Other\Folder'));
      final otherExport = await BackupService(other).exportBackup();
      await BackupService(database).importBackup(otherExport);
      final restored = await DriftSettingsRepository(database).load();
      expect(restored.autoBackupDirectory, r'C:\Users\me\OneDrive\Daymark');
      expect(restored.lastAutoBackupAt, 12345);
    });
  });
}
