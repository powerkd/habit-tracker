import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/daily_notes/presentation/mood_style.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Mood picker row: five calm pills, tap again to clear.
/// Shared by the inline Today section and the edit dialog.
class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Mood? selected;
  final ValueChanged<Mood?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final mood in Mood.values)
          Semantics(
            button: true,
            selected: selected == mood,
            label: MoodStyle.label(l10n, mood),
            child: GestureDetector(
              key: ValueKey('mood-${mood.name}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(selected == mood ? null : mood),
              child: AnimatedContainer(
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.standardCurve,
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: ShapeDecoration(
                  color: selected == mood
                      ? MoodStyle.color(mood).withValues(alpha: 0.28)
                      : CupertinoColors.systemGrey
                            .resolveFrom(context)
                            .withValues(alpha: 0.12),
                  shape: RoundedSuperellipseBorder(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.pill),
                    ),
                    side: BorderSide(
                      color: selected == mood
                          ? MoodStyle.color(mood)
                          : CupertinoColors.transparent,
                      width: 1.2,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: MoodStyle.color(mood),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      MoodStyle.label(l10n, mood),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selected == mood
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Optional energy dots, 1..5; tap the selected level to clear.
class EnergyPicker extends StatelessWidget {
  const EnergyPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int? selected;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Row(
      children: [
        Flexible(
          child: Text(
            l10n.energyLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: secondary),
          ),
        ),
        const SizedBox(width: 6),
        for (var level = 1; level <= 5; level++)
          Semantics(
            button: true,
            selected: selected == level,
            label: '${l10n.energyLabel} $level',
            child: GestureDetector(
              key: ValueKey('energy-$level'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(selected == level ? null : level),
              child: SizedBox.square(
                dimension: 32,
                child: Center(
                  child: AnimatedContainer(
                    duration: AppMotion.duration(context, AppMotion.fast),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected != null && level <= selected!
                          ? MoodStyle.terracotta
                          : CupertinoColors.systemGrey
                                .resolveFrom(context)
                                .withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Edits one day's mark in a dialog (history / pixel tap).
/// Saving with everything empty deletes the mark.
Future<void> showDailyNoteEditor(
  BuildContext context,
  WidgetRef ref, {
  required LocalDate date,
  DailyNote? existing,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: existing?.text ?? '');
  var mood = existing?.mood;
  var energy = existing?.energy;
  final saved = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => CupertinoAlertDialog(
        title: Text(
          '${l10n.dailyNoteEditTitle} · '
          '${DateFormat.MMMEd(l10n.localeName).format(DateTime(date.year, date.month, date.day))}',
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CupertinoTextField(
                key: const ValueKey('daily-note-dialog-field'),
                controller: controller,
                placeholder: l10n.dailyNotePlaceholder,
                maxLines: 3,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              MoodPicker(
                selected: mood,
                onChanged: (value) => setState(() => mood = value),
              ),
              const SizedBox(height: 8),
              EnergyPicker(
                selected: energy,
                onChanged: (value) => setState(() => energy = value),
              ),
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
  if (saved ?? false) {
    await ref
        .read(dailyNoteActionsProvider)
        .save(date: date, text: controller.text, mood: mood, energy: energy);
  }
  controller.dispose();
}
