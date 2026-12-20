import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/color_picker_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reminder_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/target_stepper_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/text_field_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/weekday_selector.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Create/edit habit form, presented as a modal page.
///
/// With [habit] null it creates a new habit; otherwise it edits that
/// habit and offers deletion (hard delete, records cascade).
class HabitFormPage extends ConsumerStatefulWidget {
  const HabitFormPage({super.key, this.habit, this.initialName});

  final Habit? habit;

  /// Prefilled name for a new habit (example chips in the empty
  /// state). Ignored when editing.
  final String? initialName;

  bool get isEditing => habit != null;

  @override
  ConsumerState<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends ConsumerState<HabitFormPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late int _colorValue;
  late int _targetCount;
  late WeekdaySchedule _schedule;
  late int? _reminderMinutes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(
      text: habit?.name ?? widget.initialName ?? '',
    );
    _noteController = TextEditingController(text: habit?.note ?? '');
    _colorValue = habit?.colorValue ?? HabitColors.defaultColor.toARGB32();
    _targetCount = habit?.targetCount ?? 1;
    _schedule = habit?.schedule ?? WeekdaySchedule.everyDay;
    _reminderMinutes = habit?.reminderMinutes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _nameController.text.trim().isNotEmpty && !_schedule.isEmpty;

  Future<void> _save() async {
    if (!_isValid || _saving) return;
    setState(() => _saving = true);
    final actions = ref.read(habitActionsProvider);
    final name = _nameController.text.trim();
    final note = _noteController.text.trim();
    final existing = widget.habit;
    if (existing == null) {
      await actions.create(
        name: name,
        note: note.isEmpty ? null : note,
        colorValue: _colorValue,
        targetCount: _targetCount,
        schedule: _schedule,
        reminderMinutes: _reminderMinutes,
      );
    } else {
      await actions.update(
        existing.copyWith(
          name: name,
          note: note.isEmpty ? null : note,
          clearNote: note.isEmpty,
          colorValue: _colorValue,
          targetCount: _targetCount,
          schedule: _schedule,
          reminderMinutes: _reminderMinutes,
          clearReminder: _reminderMinutes == null,
        ),
      );
    }
    // Permission is requested only when a reminder is enabled. The
    // habit is saved either way; if permission is denied, explain
    // that reminders will not appear until it is allowed.
    var permissionDenied = false;
    if (_reminderMinutes != null) {
      final granted = await ref
          .read(reminderCoordinatorProvider)
          .requestPermission();
      permissionDenied = !granted;
      ref.invalidate(notificationPermissionProvider);
    }
    if (!mounted) return;
    if (permissionDenied) {
      final l10n = AppLocalizations.of(context);
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Text(l10n.notificationPermissionDeniedTitle),
          content: Text(l10n.notificationPermissionDeniedMessage),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.deleteHabitConfirmTitle),
        content: Text(l10n.deleteHabitConfirmMessage),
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
    if (confirmed != true || !mounted) return;
    await ref.read(habitActionsProvider).delete(widget.habit!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: glassNavBarBackground(context),
        border: null,
        leading: GlassPillButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(
          widget.isEditing ? l10n.editHabitTitle : l10n.newHabitTitle,
        ),
        trailing: GlassPillButton(
          key: const ValueKey('habit-save'),
          label: l10n.save,
          prominent: true,
          onPressed: _isValid && !_saving ? () => unawaited(_save()) : null,
        ),
      ),
      child: SafeArea(
        child: ListView(
          children: [
            CupertinoListSection.insetGrouped(
              children: [
                TextFieldRow(
                  label: l10n.habitNameLabel,
                  fieldKey: const ValueKey('habit-name-field'),
                  controller: _nameController,
                  placeholder: l10n.habitNamePlaceholder,
                  onChanged: (_) => setState(() {}),
                ),
                TextFieldRow(
                  label: l10n.habitNoteLabel,
                  fieldKey: const ValueKey('habit-note-field'),
                  controller: _noteController,
                  placeholder: l10n.habitNotePlaceholder,
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: Text(l10n.colorLabel),
              children: [
                ColorPickerRow(
                  selectedValue: _colorValue,
                  onChanged: (value) => setState(() => _colorValue = value),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              children: [
                TargetStepperRow(
                  targetCount: _targetCount,
                  onChanged: (value) => setState(() => _targetCount = value),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: Text(l10n.scheduleLabel),
              children: [
                WeekdaySelector(
                  schedule: _schedule,
                  onChanged: (value) => setState(() => _schedule = value),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              children: [
                ReminderRow(
                  reminderMinutes: _reminderMinutes,
                  onChanged: (value) =>
                      setState(() => _reminderMinutes = value),
                ),
              ],
            ),
            if (widget.isEditing)
              CupertinoListSection.insetGrouped(
                children: [
                  CupertinoListTile(
                    title: Center(
                      child: Text(
                        l10n.deleteHabit,
                        style: TextStyle(
                          color: CupertinoColors.destructiveRed.resolveFrom(
                            context,
                          ),
                        ),
                      ),
                    ),
                    onTap: () => unawaited(_confirmDelete()),
                  ),
                ],
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
