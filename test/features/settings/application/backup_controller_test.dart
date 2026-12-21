import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/backup/backup_file_gateway.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

import '../../../core/backup/fake_backup_file_gateway.dart';
import '../../../core/notifications/fake_reminder_scheduler.dart';

String _restoredBackupJson() {
  return BackupCodec.encode(
    BackupData(
      exportedAt: DateTime.utc(2026, 12, 13, 10),
      habits: [
        Habit(
          id: 'restored-id',
          name: 'Restored habit',
          colorValue: 0xFF34C759,
          schedule: WeekdaySchedule.everyDay,
          reminderMinutes: 540,
          sortOrder: 0,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 13),
        ),
      ],
      checkIns: [
        CheckIn(
          habitId: 'restored-id',
          date: LocalDate(2026, 12, 13),
          count: 1,
          targetSnapshot: 1,
        ),
      ],
      settings: const {'themeMode': 'light', 'accentColor': 'green'},
    ),
  );
}

void main() {
  late AppDatabase database;
  late DriftHabitRepository habits;
  late FakeBackupFileGateway gateway;
  late FakeReminderScheduler scheduler;
  late ProviderContainer container;
  late BackupController controller;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    habits = DriftHabitRepository(database);
    gateway = FakeBackupFileGateway();
    scheduler = FakeReminderScheduler();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        backupFileGatewayProvider.overrideWithValue(gateway),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        backupClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 14, 15, 30),
        ),
      ],
    );
    controller = container.read(backupControllerProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<Habit> seedOldHabit() {
    return habits.createHabit(
      name: 'Old habit',
      colorValue: 1,
      schedule: WeekdaySchedule.everyDay,
      reminderMinutes: 600,
    );
  }

  test('backupFileName is timestamped and zero-padded', () {
    expect(
      backupFileName(DateTime(2026, 1, 5, 9, 7)),
      'habit-tracker-backup-20260105-0907.json',
    );
  });

  test('export shares a decodable backup file', () async {
    await seedOldHabit();

    final result = await controller.exportBackup();

    expect(result, ExportResult.shared);
    expect(gateway.sharedFileName, 'habit-tracker-backup-20261214-1530.json');
    final decoded = BackupCodec.decode(gateway.sharedContents!);
    expect(decoded.habits.single.name, 'Old habit');
    expect(container.read(backupControllerProvider).isWorking, isFalse);
  });

  test('successful export records last-export time and file name', () async {
    await seedOldHabit();

    final result = await controller.exportBackup();

    expect(result, ExportResult.shared);
    final settings = container.read(settingsControllerProvider);
    expect(
      settings.lastExportAt,
      DateTime(2026, 12, 14, 15, 30).millisecondsSinceEpoch,
    );
    expect(
      container.read(backupControllerProvider).lastExportFileName,
      'habit-tracker-backup-20261214-1530.json',
    );
    // Persisted, not just in memory (save is fire-and-forget).
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final stored = await DriftSettingsRepository(database).load();
    expect(stored.lastExportAt, settings.lastExportAt);
  });

  test('export of empty data still shares', () async {
    final result = await controller.exportBackup();

    expect(result, ExportResult.shared);
    expect(BackupCodec.decode(gateway.sharedContents!).habits, isEmpty);
  });

  test('dismissed share sheet is not an error', () async {
    gateway.shareResult = false;
    expect(await controller.exportBackup(), ExportResult.dismissed);
  });

  test('share failure reports failed and clears working state', () async {
    gateway.shareError = StateError('no share target');
    expect(await controller.exportBackup(), ExportResult.failed);
    expect(container.read(backupControllerProvider).isWorking, isFalse);
  });

  test('concurrent export is ignored while one is in flight', () async {
    gateway.shareGate = Completer<void>();
    final first = controller.exportBackup();
    expect(await controller.exportBackup(), ExportResult.busy);
    expect(await controller.pickImport(), isA<ImportPickBusy>());
    gateway.shareGate!.complete();
    expect(await first, ExportResult.shared);
    expect(gateway.shareCalls, 1);
  });

  test('cancelled pick leaves data untouched', () async {
    await seedOldHabit();
    gateway.pickContents = null;

    expect(await controller.pickImport(), isA<ImportPickCancelled>());
    expect((await habits.getHabits()).single.name, 'Old habit');
  });

  test('invalid file fails preview and leaves data untouched', () async {
    await seedOldHabit();
    gateway.pickContents = 'not json at all';

    final result = await controller.pickImport();

    expect(result, isA<ImportPickFailed>());
    expect(
      (result as ImportPickFailed).failure.kind,
      BackupErrorKind.invalidFile,
    );
    expect((await habits.getHabits()).single.name, 'Old habit');
  });

  test('unsupported version is distinguished with its version', () async {
    gateway.pickContents = '{"version": 99}';

    final result = await controller.pickImport();

    final failure = (result as ImportPickFailed).failure;
    expect(failure.kind, BackupErrorKind.unsupportedVersion);
    expect(failure.version, 99);
  });

  test('unreadable file fails preview', () async {
    gateway.pickError = BackupFileException('permission denied');

    final result = await controller.pickImport();

    expect(
      (result as ImportPickFailed).failure.kind,
      BackupErrorKind.unreadableFile,
    );
  });

  test('valid pick previews without importing', () async {
    await seedOldHabit();
    gateway.pickContents = _restoredBackupJson();

    final result = await controller.pickImport();

    final data = (result as ImportPickReady).data;
    expect(data.habits.single.name, 'Restored habit');
    expect(data.checkIns, hasLength(1));
    expect((await habits.getHabits()).single.name, 'Old habit');
  });

  test('confirm replaces data, refreshes settings and reminders', () async {
    final old = await seedOldHabit();
    await DriftSettingsRepository(database)
        .save(const AppSettings(themeMode: AppThemeMode.dark));
    gateway.pickContents = _restoredBackupJson();
    final data = ((await controller.pickImport()) as ImportPickReady).data;

    final result = await controller.confirmImport(data);

    expect(result, ImportConfirmResult.restored);
    expect((await habits.getHabits()).single.id, 'restored-id');
    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.light);
    expect(settings.accentColor, AccentColor.green);
    // Stale reminder cancelled, restored habit's reminder scheduled.
    expect(scheduler.cancelled, contains(reminderNotificationId(old.id)));
    expect(
      scheduler.scheduled.map((call) => call.payload),
      contains('restored-id'),
    );
    expect(container.read(backupControllerProvider).isWorking, isFalse);
  });
}
