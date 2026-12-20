import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/review/application/export_controller.dart';
import 'package:habit_tracker/features/review/application/review_providers.dart';
import 'package:habit_tracker/features/review/domain/data_export.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';

import '../../../core/backup/fake_backup_file_gateway.dart';

void main() {
  const labels = ExportLabels(
    weekReviewTitle: 'Review',
    completion: 'Completion',
    focusMinutes: 'Focus',
    todosCompleted: 'Tasks',
    notes: 'Marks',
    reflection: 'Reflection',
    dailyNotesTitle: 'Daily marks',
    moodLabel: _moodName,
  );
  final data = ReviewData(
    habits: const [],
    checkIns: const [],
    focusSessions: const [],
    todos: const [],
    notes: [
      DailyNote(
        date: LocalDate(2026, 12, 21),
        text: 'Mark',
        mood: Mood.calm,
        createdAt: DateTime.utc(2026, 12, 21),
        updatedAt: DateTime.utc(2026, 12, 21),
      ),
    ],
    reflections: const [],
  );

  test('CSV export shares a .csv file with text/csv mime', () async {
    final gateway = FakeBackupFileGateway();
    final container = ProviderContainer(
      overrides: [backupFileGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(exportControllerProvider.notifier)
        .export(
          ExportKind.dailyNotesCsv,
          data: data,
          labels: labels,
          today: LocalDate(2026, 12, 21),
        );

    expect(result, DataExportResult.shared);
    expect(gateway.sharedFileName, 'daymark-daily-marks-20261221.csv');
    expect(gateway.sharedMimeType, 'text/csv');
    expect(gateway.sharedContents, contains('2026-12-21,calm,,Mark'));
  });

  test('week markdown export names the week file', () async {
    final gateway = FakeBackupFileGateway();
    final container = ProviderContainer(
      overrides: [backupFileGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(exportControllerProvider.notifier)
        .export(
          ExportKind.weekMarkdown,
          data: data,
          labels: labels,
          today: LocalDate(2026, 12, 23),
        );

    expect(result, DataExportResult.shared);
    expect(gateway.sharedFileName, 'daymark-week-2026-12-21.md');
    expect(gateway.sharedMimeType, 'text/markdown');
    expect(gateway.sharedContents, contains('# Review 2026-12-21'));
  });

  test('share failure reports failed, not a crash', () async {
    final gateway = FakeBackupFileGateway()..shareError = StateError('nope');
    final container = ProviderContainer(
      overrides: [backupFileGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(exportControllerProvider.notifier)
        .export(
          ExportKind.checkInsCsv,
          data: data,
          labels: labels,
          today: LocalDate(2026, 12, 21),
        );
    expect(result, DataExportResult.failed);
  });
}

String _moodName(Mood mood) => mood.name;
