import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/color_picker_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reminder_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/target_stepper_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/text_field_row.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/weekday_selector.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

part 'habit_form_actions.dart';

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

  /// Note field starts collapsed for a new habit (and when editing
  /// a habit without a note) to keep the form short.
  late bool _noteExpanded;

  /// Show the "enter a name" hint: set when Save is tapped with an
  /// empty name or the name field loses focus while empty.
  bool _showNameHint = false;

  /// Until the user picks a color, a new habit's default rotates
  /// to the next unused palette color (audit M7).
  bool _colorTouched = false;
  final _nameFocusNode = FocusNode();
  final _noteFocusNode = FocusNode();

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
    _noteExpanded = habit?.note != null && habit!.note!.isNotEmpty;
    _nameFocusNode.addListener(() {
      if (!_nameFocusNode.hasFocus &&
          _nameController.text.trim().isEmpty &&
          mounted) {
        setState(() => _showNameHint = true);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _nameFocusNode.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _markSaving() => setState(() => _saving = true);

  /// Save tapped while invalid: explain instead of silently
  /// doing nothing — show the name hint and focus the field.
  void _onSaveTapped() {
    if (_saving) return;
    if (!_isValid) {
      setState(() => _showNameHint = _nameController.text.trim().isEmpty);
      if (_nameController.text.trim().isEmpty) {
        _nameFocusNode.requestFocus();
      }
      return;
    }
    unawaited(_save());
  }

  bool get _isValid =>
      _nameController.text.trim().isNotEmpty && !_schedule.isEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.isEditing && !_colorTouched) {
      final existing = ref.watch(habitsProvider).asData?.value;
      if (existing != null) {
        _colorValue = HabitColors.nextUnusedColor(
          existing.map((habit) => habit.colorValue),
        ).toARGB32();
      }
    }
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
          // Dimmed while invalid but still tappable, so tapping
          // explains what is missing (audit Q7).
          dimmed: !_isValid,
          onPressed: _saving ? null : _onSaveTapped,
        ),
      ),
      child: SafeArea(
        child: ListView(
          children: [
            CupertinoListSection.insetGrouped(
              margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              children: [
                TextFieldRow(
                  label: l10n.habitNameLabel,
                  fieldKey: const ValueKey('habit-name-field'),
                  controller: _nameController,
                  placeholder: l10n.habitNamePlaceholder,
                  autofocus: true,
                  focusNode: _nameFocusNode,
                  onChanged: (_) => setState(() {
                    if (_nameController.text.trim().isNotEmpty) {
                      _showNameHint = false;
                    }
                  }),
                ),
                if (_showNameHint && _nameController.text.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.habitNameRequiredHint,
                        key: const ValueKey('habit-name-hint'),
                        style: AppTextStyles.secondary.copyWith(
                          color: CupertinoColors.destructiveRed.resolveFrom(
                            context,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_noteExpanded)
                  TextFieldRow(
                    label: l10n.habitNoteLabel,
                    fieldKey: const ValueKey('habit-note-field'),
                    controller: _noteController,
                    placeholder: l10n.habitNotePlaceholder,
                    focusNode: _noteFocusNode,
                  )
                else
                  CupertinoListTile(
                    key: const ValueKey('habit-add-note'),
                    title: Text(
                      l10n.addNoteLabel,
                      style: TextStyle(
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                    trailing: Icon(
                      CupertinoIcons.add_circled,
                      size: 20,
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                    onTap: () {
                      setState(() => _noteExpanded = true);
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _noteFocusNode.requestFocus(),
                      );
                    },
                  ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: Text(l10n.colorLabel),
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              children: [
                ColorPickerRow(
                  selectedValue: _colorValue,
                  onChanged: (value) => setState(() {
                    _colorValue = value;
                    _colorTouched = true;
                  }),
                ),
              ],
            ),
            // Target + schedule share one group: fewer section
            // gaps, the whole form fits a desktop dialog better.
            CupertinoListSection.insetGrouped(
              header: Text(l10n.scheduleLabel),
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              children: [
                TargetStepperRow(
                  targetCount: _targetCount,
                  onChanged: (value) => setState(() => _targetCount = value),
                ),
                WeekdaySelector(
                  schedule: _schedule,
                  onChanged: (value) => setState(() => _schedule = value),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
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
                margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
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
