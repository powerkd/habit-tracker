import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/daily_notes/presentation/mood_style.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/review/application/export_controller.dart';
import 'package:habit_tracker/features/review/application/review_providers.dart';
import 'package:habit_tracker/features/review/domain/data_export.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Localized Markdown labels from the current app language.
ExportLabels exportLabels(AppLocalizations l10n) => ExportLabels(
  weekReviewTitle: l10n.reviewTab,
  completion: l10n.reviewCompletion,
  focusMinutes: l10n.reviewFocusTime,
  todosCompleted: l10n.reviewTodosDone,
  notes: l10n.reviewMarks,
  reflection: l10n.reviewReflectionLabel,
  dailyNotesTitle: l10n.dailyNoteSection,
  moodLabel: (mood) => MoodStyle.label(l10n, mood),
);

/// CSV / Markdown export rows. The footer is explicit that
/// these cannot be imported back — JSON backup is restore.
class ExportSection extends ConsumerWidget {
  const ExportSection({super.key, this.weekStart});

  /// Week for the Markdown week export; defaults to this week.
  final LocalDate? weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final working = ref.watch(exportControllerProvider);
    final rows = <(ExportKind, String, IconData)>[
      (ExportKind.checkInsCsv, l10n.exportCheckInsCsv, CupertinoIcons.table),
      (ExportKind.focusCsv, l10n.exportFocusCsv, CupertinoIcons.timer),
      (
        ExportKind.todosCsv,
        l10n.exportTodosCsv,
        CupertinoIcons.check_mark_circled,
      ),
      (
        ExportKind.dailyNotesCsv,
        l10n.exportDailyNotesCsv,
        CupertinoIcons.pencil,
      ),
      (
        ExportKind.weekMarkdown,
        l10n.exportWeekMarkdown,
        CupertinoIcons.calendar,
      ),
      (
        ExportKind.dailyNotesMarkdown,
        l10n.exportDailyNotesMarkdown,
        CupertinoIcons.doc_text,
      ),
    ];
    return CupertinoListSection.insetGrouped(
      header: Text(l10n.exportSection),
      footer: Text(l10n.exportFooter),
      children: [
        for (final (kind, label, icon) in rows)
          CupertinoListTile(
            key: ValueKey('export-${kind.name}'),
            leading: Icon(icon),
            title: Text(label),
            trailing: working
                ? const CupertinoActivityIndicator()
                : const CupertinoListTileChevron(),
            onTap: working
                ? null
                : () => unawaited(_export(context, ref, kind)),
          ),
      ],
    );
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    ExportKind kind,
  ) async {
    final l10n = AppLocalizations.of(context);
    final data = ref.read(reviewDataProvider).asData?.value;
    if (data == null) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final result = await ref
        .read(exportControllerProvider.notifier)
        .export(
          kind,
          data: data,
          labels: exportLabels(l10n),
          today: ref.read(todayProvider),
          weekStart: weekStart,
          sharePositionOrigin: origin,
        );
    if (!context.mounted || result != DataExportResult.failed) return;
    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.backupFailedTitle),
        content: Text(l10n.exportDataFailedMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}
