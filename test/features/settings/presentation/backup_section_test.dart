import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';
import 'package:habit_tracker/features/settings/presentation/settings_page.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

import '../../../core/backup/fake_backup_file_gateway.dart';
import '../../../core/notifications/fake_reminder_scheduler.dart';

String _backupJson() {
  return BackupCodec.encode(
    BackupData(
      exportedAt: DateTime.utc(2026, 12, 13, 10),
      habits: [
        Habit(
          id: 'restored-id',
          name: 'Restored habit',
          colorValue: 0xFF34C759,
          schedule: WeekdaySchedule.everyDay,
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
      settings: const {},
    ),
  );
}

void main() {
  late AppDatabase database;
  late DriftHabitRepository habits;
  late FakeBackupFileGateway gateway;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    habits = DriftHabitRepository(database);
    gateway = FakeBackupFileGateway();
    await habits.createHabit(
      name: 'Old habit',
      colorValue: 1,
      schedule: WeekdaySchedule.everyDay,
    );
  });

  tearDown(() => database.close());

  Future<void> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          backupFileGatewayProvider.overrideWithValue(gateway),
          reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        ],
        child: const CupertinoApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Export backup'), 200);
    await tester.pumpAndSettle();
  }

  // Drift futures need the real async zone inside widget tests.
  Future<List<String>> habitNames(WidgetTester tester) async {
    final result = await tester.runAsync(
      () async => (await habits.getHabits()).map((h) => h.name).toList(),
    );
    return result ?? const [];
  }

  testWidgets('settings shows backup rows with whole-replace footer', (
    tester,
  ) async {
    await pumpSettings(tester);

    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('Export backup'), findsOneWidget);
    expect(find.text('Import backup'), findsOneWidget);
    expect(find.textContaining('replaces all current data'), findsOneWidget);
  });

  testWidgets('export tap shares the backup file', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Export backup'));
    await tester.pumpAndSettle();

    expect(gateway.shareCalls, 1);
    expect(gateway.sharedFileName, startsWith('habit-tracker-backup-'));
    expect(
      BackupCodec.decode(gateway.sharedContents!).habits.single.name,
      'Old habit',
    );
  });

  testWidgets('import asks for confirmation; cancel keeps current data', (
    tester,
  ) async {
    gateway.pickContents = _backupJson();
    await pumpSettings(tester);

    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();

    expect(find.text('Replace all data?'), findsOneWidget);
    expect(find.textContaining('1 habit'), findsOneWidget);
    expect(find.textContaining('1 check-in record'), findsOneWidget);
    expect(find.textContaining('permanently replace'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Replace all data?'), findsNothing);
    expect(await habitNames(tester), ['Old habit']);
  });

  testWidgets('confirming import restores and shows success', (tester) async {
    gateway.pickContents = _backupJson();
    await pumpSettings(tester);

    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace'));
    // The restore transaction runs on Drift's real async machinery;
    // alternate real-async waits with pumps until the dialog appears
    // (pumpAndSettle alone times out on the activity indicator).
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Backup restored').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();

    expect(find.text('Backup restored'), findsOneWidget);
    expect(await habitNames(tester), ['Restored habit']);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Backup restored'), findsNothing);
  });

  testWidgets('invalid backup file shows error and keeps data', (tester) async {
    gateway.pickContents = '{"hello": "world"}';
    await pumpSettings(tester);

    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(
      find.textContaining('not a valid Habit Tracker backup'),
      findsOneWidget,
    );
    expect(await habitNames(tester), ['Old habit']);
  });

  testWidgets('unsupported version shows its specific error', (tester) async {
    gateway.pickContents = '{"version": 99}';
    await pumpSettings(tester);

    await tester.tap(find.text('Import backup'));
    await tester.pumpAndSettle();

    expect(find.textContaining('format version 99'), findsOneWidget);
    expect(await habitNames(tester), ['Old habit']);
  });
}
