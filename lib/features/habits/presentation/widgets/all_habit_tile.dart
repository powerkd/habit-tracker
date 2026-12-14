import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// One habit in the All list: color dot, name, schedule + target
/// summary. Tapping opens the habit detail page, so habits not
/// scheduled today stay reachable.
class AllHabitTile extends StatelessWidget {
  const AllHabitTile({super.key, required this.habit, required this.onTap});

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary =
        '${scheduleSummary(l10n, habit.schedule)}'
        ' · ${l10n.targetPerDay(habit.targetCount)}'
        '${habit.reminderMinutes == null ? '' : ' · ${formatReminderMinutes(habit.reminderMinutes!)}'}';
    return CupertinoListTile(
      leading: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Color(habit.colorValue),
          shape: BoxShape.circle,
        ),
      ),
      title: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const CupertinoListTileChevron(),
      onTap: onTap,
    );
  }
}
