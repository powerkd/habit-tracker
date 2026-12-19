import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Completion statistics for one habit: all-time and last-30-days
/// rates (with a quiet progress bar), completed days, and total
/// check-ins. Numbers count toward their new value after a
/// check-in instead of snapping.
///
/// Rates follow the rule documented on [HabitStats.scheduledDays]:
/// an unfinished today is not in the denominator yet, so the rate
/// does not dip mid-day. A rate with no countable days shows "—".
class HabitStatsSummary extends StatelessWidget {
  const HabitStatsSummary({
    super.key,
    required this.allTime,
    required this.last30Days,
    this.color,
  });

  final HabitStats allTime;
  final HabitStats last30Days;

  /// Habit color for the rate bars; defaults to the accent color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final barColor = color ?? CupertinoTheme.of(context).primaryColor;

    Widget rateRow(String label, double? rate) {
      return CupertinoListTile(
        title: Text(label),
        subtitle: rate == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 7, bottom: 2),
                child: _RateBar(rate: rate, color: barColor),
              ),
        trailing: rate == null
            ? Text('—', style: TextStyle(color: secondary))
            : CountUpText(
                value: rate * 100,
                format: (value) => '${value.round()}%',
                style: TextStyle(color: secondary),
              ),
      );
    }

    Widget countRow(String label, int value) {
      return CupertinoListTile(
        title: Text(label),
        trailing: CountUpText(
          value: value.toDouble(),
          format: (animated) => '${animated.round()}',
          style: TextStyle(color: secondary),
        ),
      );
    }

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.statisticsSection),
      children: [
        rateRow(
          '${l10n.completionRateLabel} · ${l10n.allTimeLabel}',
          allTime.completionRate,
        ),
        rateRow(
          '${l10n.completionRateLabel} · ${l10n.last30DaysLabel}',
          last30Days.completionRate,
        ),
        countRow(l10n.completedDaysLabel, allTime.completedDays),
        countRow(l10n.totalCheckInsLabel, allTime.totalCheckIns),
      ],
    );
  }
}

/// Thin rounded progress bar that animates to [rate].
class _RateBar extends StatelessWidget {
  const _RateBar({required this.rate, required this.color});

  final double rate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final track = CupertinoColors.systemGrey
        .resolveFrom(context)
        .withValues(alpha: 0.22);
    return SizedBox(
      height: 5,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: rate.clamp(0.0, 1.0)),
        duration: AppMotion.duration(context, AppMotion.gentle),
        curve: AppMotion.enter,
        builder: (context, animated, _) => Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: track,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const SizedBox.expand(),
            ),
            FractionallySizedBox(
              widthFactor: animated,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
