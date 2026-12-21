import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/features/countdowns/application/countdown_providers.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/color_picker_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reminder_row.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String countdownDaysLabel(AppLocalizations l10n, int days) {
  return switch (days) {
    0 => l10n.countdownToday,
    1 => l10n.countdownTomorrow,
    > 1 => l10n.countdownDaysLeft(days),
    _ => l10n.countdownDaysAgo(-days),
  };
}

/// Compact nearest-countdowns strip for the Today page.
class CountdownStrip extends ConsumerWidget {
  const CountdownStrip({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final upcoming =
        ref.watch(upcomingCountdownsProvider).asData?.value ?? const [];
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final countdown in upcoming.take(3))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color(countdown.colorValue),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${countdown.title} · '
                    '${countdownDaysLabel(l10n, countdown.daysUntil(today))}',
                    style: TextStyle(fontSize: 13, color: secondary),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Full countdown management list (focus page).
class CountdownSection extends ConsumerWidget {
  const CountdownSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final all = ref.watch(countdownsProvider).asData?.value ?? const [];
    final active = [...all.where((c) => !c.isArchived)]
      ..sort((a, b) => a.daysUntil(today).compareTo(b.daysUntil(today)));
    final archived = all.where((c) => c.isArchived).toList();
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoListSection.insetGrouped(
      header: Row(
        children: [
          Expanded(child: Text(l10n.countdownsSection)),
          GlassIconButton(
            key: const ValueKey('countdown-add-button'),
            icon: CupertinoIcons.add,
            semanticLabel: l10n.countdownAdd,
            onPressed: () => unawaited(showCountdownForm(context, ref)),
          ),
        ],
      ),
      children: [
        if (active.isEmpty && archived.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Text(
              l10n.countdownEmptyHint,
              style: TextStyle(color: secondary),
            ),
          ),
        for (final countdown in [...active, ...archived])
          CupertinoListTile(
            key: ValueKey('countdown-${countdown.id}'),
            leading: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Color(countdown.colorValue),
                shape: BoxShape.circle,
              ),
            ),
            title: Text(
              countdown.title,
              style: TextStyle(color: countdown.isArchived ? secondary : null),
            ),
            subtitle: Text(
              [
                DateFormat.yMMMd(l10n.localeName).format(
                  DateTime(
                    countdown.nextOccurrence(today).year,
                    countdown.nextOccurrence(today).month,
                    countdown.nextOccurrence(today).day,
                  ),
                ),
                if (!countdown.allDay)
                  DateFormat.Hm(l10n.localeName)
                      .format(countdown.targetAt.toLocal()),
                if (countdown.repeat == CountdownRepeat.yearly)
                  l10n.countdownRepeatYearly,
                if (countdown.hasReminder && !countdown.isArchived)
                  '${countdown.reminderDaysBefore == 0 ? l10n.countdownReminderSameDay : l10n.countdownReminderDaysBefore(countdown.reminderDaysBefore!)} '
                      '${formatReminderMinutes(countdown.effectiveReminderMinutes)}',
              ].join(' · '),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (countdown.hasReminder && !countdown.isArchived)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      CupertinoIcons.bell,
                      key: ValueKey('countdown-reminder-bell-${countdown.id}'),
                      size: 16,
                      color: secondary,
                    ),
                  ),
                Text(
                  countdownDaysLabel(l10n, countdown.daysUntil(today)),
                  style: TextStyle(color: secondary, fontSize: 13),
                ),
                GlassIconButton(
                  icon: CupertinoIcons.ellipsis,
                  semanticLabel: l10n.edit,
                  onPressed: () =>
                      unawaited(_actions(context, ref, l10n, countdown)),
                ),
              ],
            ),
            onTap: () =>
                unawaited(showCountdownForm(context, ref, existing: countdown)),
          ),
      ],
    );
  }

  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Countdown countdown,
  ) async {
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(countdown.title),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(sheetContext).pop();
              unawaited(
                ref
                    .read(countdownActionsProvider)
                    .setArchived(countdown, !countdown.isArchived),
              );
            },
            child: Text(
              countdown.isArchived
                  ? l10n.countdownUnarchive
                  : l10n.countdownArchive,
            ),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              unawaited(_confirmDelete(context, ref, l10n, countdown));
            },
            child: Text(l10n.delete),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Countdown countdown,
  ) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.countdownDeleteConfirmTitle),
        content: Text(countdown.title),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(countdownActionsProvider).delete(countdown.id);
    }
  }
}

/// Add/edit countdown dialog: title, date (+ optional time),
/// yearly repeat, color.
Future<void> showCountdownForm(
  BuildContext context,
  WidgetRef ref, {
  Countdown? existing,
}) async {
  final l10n = AppLocalizations.of(context);
  final titleController = TextEditingController(text: existing?.title ?? '');
  var date = existing == null
      ? LocalDate.today().addDays(7)
      : LocalDate.fromDateTime(existing.targetAt);
  var allDay = existing?.allDay ?? true;
  var timeMinutes = existing == null || existing.allDay
      ? 9 * 60
      : existing.targetAt.toLocal().hour * 60 +
            existing.targetAt.toLocal().minute;
  var yearly = existing?.repeat == CountdownRepeat.yearly;
  var colorValue = existing?.colorValue ?? HabitColors.defaultColor.toARGB32();
  var reminderDaysBefore = existing?.reminderDaysBefore ?? 0;
  int? reminderMinutes = existing?.hasReminder ?? false
      ? existing!.effectiveReminderMinutes
      : null;

  final saved = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => CupertinoAlertDialog(
        title: Text(
          existing == null ? l10n.countdownNewTitle : l10n.countdownEditTitle,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              CupertinoTextField(
                key: const ValueKey('countdown-title-field'),
                controller: titleController,
                placeholder: l10n.countdownTitlePlaceholder,
                autofocus: existing == null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: DateTime(date.year, date.month, date.day),
                  onDateTimeChanged: (value) =>
                      date = LocalDate.fromDateTime(value),
                ),
              ),
              Row(
                children: [
                  Expanded(child: Text(l10n.countdownAllDay)),
                  CupertinoSwitch(
                    value: allDay,
                    onChanged: (value) => setDialogState(() => allDay = value),
                  ),
                ],
              ),
              if (!allDay)
                SizedBox(
                  height: 100,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    initialDateTime: DateTime(
                      2026,
                      1,
                      1,
                      timeMinutes ~/ 60,
                      timeMinutes % 60,
                    ),
                    onDateTimeChanged: (value) =>
                        timeMinutes = value.hour * 60 + value.minute,
                  ),
                ),
              Row(
                children: [
                  Expanded(child: Text(l10n.countdownRepeatYearly)),
                  CupertinoSwitch(
                    value: yearly,
                    onChanged: (value) => setDialogState(() => yearly = value),
                  ),
                ],
              ),
              ColorPickerRow(
                selectedValue: colorValue,
                onChanged: (value) => setDialogState(() => colorValue = value),
              ),
              ReminderRow(
                keyPrefix: 'countdown-reminder',
                reminderMinutes: reminderMinutes,
                explanation: l10n.countdownReminderExplanation,
                onChanged: (value) {
                  // Permission only when enabling a reminder.
                  if (value != null && reminderMinutes == null) {
                    unawaited(
                      ref.read(reminderCoordinatorProvider).requestPermission(),
                    );
                  }
                  setDialogState(() => reminderMinutes = value);
                },
              ),
              if (reminderMinutes != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: Text(l10n.countdownReminderAdvanceLabel),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final days in Countdown.allowedReminderDaysBefore)
                        _AdvanceChip(
                          days: days,
                          label: days == 0
                              ? l10n.countdownReminderSameDay
                              : l10n.countdownReminderDaysBefore(days),
                          selected: reminderDaysBefore == days,
                          onTap: () =>
                              setDialogState(() => reminderDaysBefore = days),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  if (saved != true) return;
  final title = titleController.text.trim();
  if (title.isEmpty) return;
  final targetLocal = DateTime(
    date.year,
    date.month,
    date.day,
    allDay ? 0 : timeMinutes ~/ 60,
    allDay ? 0 : timeMinutes % 60,
  );
  final actions = ref.read(countdownActionsProvider);
  if (existing == null) {
    await actions.create(
      title: title,
      targetAt: targetLocal.toUtc(),
      allDay: allDay,
      repeat: yearly ? CountdownRepeat.yearly : CountdownRepeat.none,
      colorValue: colorValue,
      reminderDaysBefore: reminderMinutes == null ? null : reminderDaysBefore,
      reminderMinutes: reminderMinutes,
    );
  } else {
    await actions.update(
      existing.copyWith(
        title: title,
        targetAt: targetLocal.toUtc(),
        allDay: allDay,
        repeat: yearly ? CountdownRepeat.yearly : CountdownRepeat.none,
        colorValue: colorValue,
        reminderDaysBefore: reminderMinutes == null ? null : reminderDaysBefore,
        reminderMinutes: reminderMinutes,
        clearReminder: reminderMinutes == null,
      ),
    );
  }
}

/// Quiet outlined chip for one advance-reminder offset.
class _AdvanceChip extends StatelessWidget {
  const _AdvanceChip({
    required this.days,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int days;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: ValueKey('countdown-reminder-days-$days'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: selected ? accent : CupertinoColors.transparent,
                border: Border.all(
                  color: selected
                      ? CupertinoColors.transparent
                      : CupertinoColors.separator.resolveFrom(context),
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? CupertinoColors.white : secondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
