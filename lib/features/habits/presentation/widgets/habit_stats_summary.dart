import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/habit_trend.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habit_trend_bars.dart';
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
    this.rateDeltaPoints,
    this.last7Days = const [],
    this.weekdayDistribution = const [],
  });

  final HabitStats allTime;
  final HabitStats last30Days;

  /// Last-30 minus previous-30 rate in percentage points, shown
  /// neutrally next to the last-30 rate when available.
  final double? rateDeltaPoints;
  final List<HabitDayFraction> last7Days;
  final List<WeekdayRate> weekdayDistribution;

  /// Habit color for the rate bars; defaults to the accent color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final barColor = color ?? CupertinoTheme.of(context).primaryColor;

    Widget rateRow(String label, double? rate, {double? deltaPoints}) {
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
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CountUpText(
                    value: rate * 100,
                    format: (value) => '${value.round()}%',
                    style: TextStyle(color: secondary),
                  ),
                  if (deltaPoints != null)
                    Text(
                      l10n.vsPrevious30Days(
                        '${deltaPoints >= 0 ? '↑' : '↓'}'
                        '${deltaPoints.abs().round()}%',
                      ),
                      style: AppTextStyles.caption.copyWith(color: secondary),
                    ),
                ],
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
          deltaPoints: rateDeltaPoints,
        ),
        countRow(l10n.completedDaysLabel, allTime.completedDays),
        countRow(l10n.totalCheckInsLabel, allTime.totalCheckIns),
        if (last7Days.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: HabitTrendBars(
              last7Days: last7Days,
              weekdayDistribution: weekdayDistribution,
              color: barColor,
            ),
          ),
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
