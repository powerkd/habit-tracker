import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Reminder on/off switch plus time selection.
///
/// Common times are one tap away as chips on every platform; on
/// desktop the time is also directly typeable (`HH:mm`), because
/// dragging a wheel picker with a mouse is painful. Mobile keeps
/// the wheel picker behind the time row. A quiet line spells out
/// what enabling the reminder does.
class ReminderRow extends StatefulWidget {
  const ReminderRow({
    super.key,
    required this.reminderMinutes,
    required this.onChanged,
    this.explanation,
    this.keyPrefix = 'reminder',
  });

  /// Minutes after local midnight, or null when the reminder is off.
  final int? reminderMinutes;
  final ValueChanged<int?> onChanged;

  /// Overrides the default "every day" explanation line (todos
  /// and countdowns remind on their own schedule).
  final String Function(String time)? explanation;

  /// Prefix for widget keys, so several rows can coexist.
  final String keyPrefix;

  static const int defaultMinutes = 9 * 60; // 09:00

  /// One-tap common reminder times: 07:00 / 09:00 / 12:00 /
  /// 20:00 / 21:00.
  static const List<int> presetMinutes = [420, 540, 720, 1200, 1260];

  /// Parses `H:mm` / `HH:mm` text into minutes after midnight, or
  /// null when the text is not a valid 24-hour time.
  static int? parseTimeText(String text) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text.trim());
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }

  @override
  State<ReminderRow> createState() => _ReminderRowState();
}

class _ReminderRowState extends State<ReminderRow> {
  late final TextEditingController _timeController;

  bool get _isDesktop =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  @override
  void initState() {
    super.initState();
    _timeController = TextEditingController(
      text: widget.reminderMinutes == null
          ? ''
          : formatReminderMinutes(widget.reminderMinutes!),
    );
  }

  @override
  void didUpdateWidget(ReminderRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final minutes = widget.reminderMinutes;
    // Keep the field in sync when chips/picker change the value,
    // without fighting the user while they type the same value.
    if (minutes != null &&
        ReminderRow.parseTimeText(_timeController.text) != minutes) {
      _timeController.text = formatReminderMinutes(minutes);
    }
  }

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minutes = widget.reminderMinutes;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoListTile(
          title: Text(
            l10n.reminderLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: CupertinoSwitch(
            key: ValueKey('${widget.keyPrefix}-switch'),
            value: minutes != null,
            onChanged: (on) =>
                widget.onChanged(on ? ReminderRow.defaultMinutes : null),
          ),
        ),
        if (minutes != null) ...[
          CupertinoListTile(
            title: Text(l10n.reminderTimeLabel),
            trailing: _isDesktop
                ? SizedBox(
                    width: 76,
                    child: CupertinoTextField(
                      key: ValueKey('${widget.keyPrefix}-time-field'),
                      controller: _timeController,
                      placeholder: '09:00',
                      textAlign: TextAlign.end,
                      decoration: null,
                      keyboardType: TextInputType.datetime,
                      onChanged: (text) {
                        final parsed = ReminderRow.parseTimeText(text);
                        if (parsed != null) widget.onChanged(parsed);
                      },
                      onSubmitted: (_) {
                        // Snap invalid text back to the real value.
                        _timeController.text = formatReminderMinutes(
                          widget.reminderMinutes ?? minutes,
                        );
                      },
                    ),
                  )
                : Text(
                    formatReminderMinutes(minutes),
                    style: TextStyle(color: secondary),
                  ),
            onTap: _isDesktop ? null : () => _pickTime(context, minutes),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in ReminderRow.presetMinutes)
                  _TimeChip(
                    minutes: preset,
                    selected: preset == minutes,
                    keyPrefix: widget.keyPrefix,
                    onTap: () => widget.onChanged(preset),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
            child: Text(
              widget.explanation?.call(formatReminderMinutes(minutes)) ??
                  l10n.reminderExplanation(formatReminderMinutes(minutes)),
              style: AppTextStyles.secondary.copyWith(color: secondary),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickTime(BuildContext context, int currentMinutes) async {
    var picked = currentMinutes;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        return Container(
          height: 280,
          color: CupertinoColors.systemBackground.resolveFrom(popupContext),
          child: SafeArea(
            top: false,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              use24hFormat: true,
              initialDateTime: DateTime(
                2026,
                1,
                1,
                currentMinutes ~/ 60,
                currentMinutes % 60,
              ),
              onDateTimeChanged: (dateTime) {
                picked = dateTime.hour * 60 + dateTime.minute;
              },
            ),
          ),
        );
      },
    );
    widget.onChanged(picked);
  }
}

/// Quiet outlined chip for one preset reminder time; the selected
/// one fills with the (contrast-safe) accent.
class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.minutes,
    required this.selected,
    required this.keyPrefix,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final String keyPrefix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = formatReminderMinutes(minutes);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: ValueKey('$keyPrefix-chip-$minutes'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
            child: AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.standard),
              curve: AppMotion.standardCurve,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                color: selected
                    ? AppTheme.accentTextColor(context)
                    : CupertinoColors.transparent,
                border: Border.all(
                  color: selected
                      ? CupertinoColors.transparent
                      : CupertinoColors.separator.resolveFrom(context),
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                style: AppTextStyles.footnote.copyWith(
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
