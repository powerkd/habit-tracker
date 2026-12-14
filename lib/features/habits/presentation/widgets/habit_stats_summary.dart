import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Completion statistics for one habit: all-time and last-30-days
/// rates, completed days, and total check-ins.
///
/// Rates follow the rule documented on [HabitStats.scheduledDays]:
/// an unfinished today is not in the denominator yet, so the rate
/// does not dip mid-day. A rate with no countable days shows "—".
class HabitStatsSummary extends StatelessWidget {
  const HabitStatsSummary({
    super.key,
    required this.allTime,
    required this.last30Days,
  });

  final HabitStats allTime;
  final HabitStats last30Days;

  String _rate(double? rate) => rate == null ? '—' : '${(rate * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    Widget row(String label, String value) {
      return CupertinoListTile(
        title: Text(label),
        trailing: Text(value, style: TextStyle(color: secondary)),
      );
    }

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.statisticsSection),
      children: [
        row(
          '${l10n.completionRateLabel} · ${l10n.allTimeLabel}',
          _rate(allTime.completionRate),
        ),
        row(
          '${l10n.completionRateLabel} · ${l10n.last30DaysLabel}',
          _rate(last30Days.completionRate),
        ),
        row(l10n.completedDaysLabel, '${allTime.completedDays}'),
        row(l10n.totalCheckInsLabel, '${allTime.totalCheckIns}'),
      ],
    );
  }
}
