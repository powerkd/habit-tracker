import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Reminder on/off switch plus time picker row.
///
/// Only the value is persisted for now; notification scheduling is a
/// later step.
class ReminderRow extends StatelessWidget {
  const ReminderRow({
    super.key,
    required this.reminderMinutes,
    required this.onChanged,
  });

  /// Minutes after local midnight, or null when the reminder is off.
  final int? reminderMinutes;
  final ValueChanged<int?> onChanged;

  static const int _defaultMinutes = 9 * 60; // 09:00

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minutes = reminderMinutes;
    return Column(
      children: [
        CupertinoListTile(
          title: Text(l10n.reminderLabel),
          trailing: CupertinoSwitch(
            key: const ValueKey('reminder-switch'),
            value: minutes != null,
            onChanged: (on) => onChanged(on ? _defaultMinutes : null),
          ),
        ),
        if (minutes != null)
          CupertinoListTile(
            title: Text(l10n.reminderTimeLabel),
            trailing: Text(
              formatReminderMinutes(minutes),
              style: TextStyle(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            onTap: () => _pickTime(context, minutes),
          ),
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
    onChanged(picked);
  }
}
