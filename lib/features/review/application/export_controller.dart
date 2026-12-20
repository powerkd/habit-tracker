import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/review/application/review_providers.dart';
import 'package:habit_tracker/features/review/domain/data_export.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';

/// What the user asked to export. CSV/Markdown only — restore
/// stays with the JSON backup.
enum ExportKind {
  checkInsCsv,
  focusCsv,
  todosCsv,
  dailyNotesCsv,
  weekMarkdown,
  dailyNotesMarkdown,
}

enum DataExportResult { shared, dismissed, failed, busy }

/// Builds CSV/Markdown from the current records and hands it
/// to the same share-sheet / save-dialog channel as backups.
class ExportController extends Notifier<bool> {
  @override
  bool build() => false; // isWorking

  Future<DataExportResult> export(
    ExportKind kind, {
    required ReviewData data,
    required ExportLabels labels,
    required LocalDate today,
    LocalDate? weekStart,
    Rect? sharePositionOrigin,
  }) async {
    if (state) return DataExportResult.busy;
    state = true;
    try {
      final (fileName, contents, mimeType) = _build(
        kind,
        data: data,
        labels: labels,
        today: today,
        weekStart: weekStart,
      );
      final shared = await ref
          .read(backupFileGatewayProvider)
          .shareBackupFile(
            fileName: fileName,
            contents: contents,
            sharePositionOrigin: sharePositionOrigin,
            mimeType: mimeType,
          );
      return shared ? DataExportResult.shared : DataExportResult.dismissed;
    } on Object {
      return DataExportResult.failed;
    } finally {
      state = false;
    }
  }

  (String, String, String) _build(
    ExportKind kind, {
    required ReviewData data,
    required ExportLabels labels,
    required LocalDate today,
    LocalDate? weekStart,
  }) {
    final stamp = today.toString().replaceAll('-', '');
    return switch (kind) {
      ExportKind.checkInsCsv => (
        'daymark-check-ins-$stamp.csv',
        checkInsCsv(data.habits, data.checkIns),
        'text/csv',
      ),
      ExportKind.focusCsv => (
        'daymark-focus-$stamp.csv',
        focusSessionsCsv(data.habits, data.focusSessions),
        'text/csv',
      ),
      ExportKind.todosCsv => (
        'daymark-tasks-$stamp.csv',
        todosCsv(data.todos),
        'text/csv',
      ),
      ExportKind.dailyNotesCsv => (
        'daymark-daily-marks-$stamp.csv',
        dailyNotesCsv(data.notes),
        'text/csv',
      ),
      ExportKind.dailyNotesMarkdown => (
        'daymark-daily-marks-$stamp.md',
        dailyNotesMarkdown(data.notes, labels),
        'text/markdown',
      ),
      ExportKind.weekMarkdown => _weekMarkdown(
        data: data,
        labels: labels,
        today: today,
        weekStart: weekStart ?? weekStartOf(today),
      ),
    };
  }

  (String, String, String) _weekMarkdown({
    required ReviewData data,
    required ExportLabels labels,
    required LocalDate today,
    required LocalDate weekStart,
  }) {
    final review = computeWeekReview(
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      todos: data.todos,
      notes: data.notes,
      weekStart: weekStart,
      today: today,
    );
    WeeklyReflection? reflection;
    for (final candidate in data.reflections) {
      if (candidate.weekStart == weekStart) reflection = candidate;
    }
    return (
      'daymark-week-$weekStart.md',
      weeklyReviewMarkdown(
        review: review,
        labels: labels,
        reflection: reflection?.text,
      ),
      'text/markdown',
    );
  }
}

final exportControllerProvider = NotifierProvider<ExportController, bool>(
  ExportController.new,
);
