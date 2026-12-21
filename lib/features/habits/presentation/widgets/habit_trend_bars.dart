import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/habit_trend.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Quiet trend bars for the detail page: last 7 days and the
/// per-weekday completion distribution. Habit-colored fills on a
/// faint track, weekday letter underneath; rest days draw only
/// the track. No streaks, no red/green judgment.
class HabitTrendBars extends StatelessWidget {
  const HabitTrendBars({
    super.key,
    required this.last7Days,
    required this.weekdayDistribution,
    required this.color,
  });

  final List<HabitDayFraction> last7Days;
  final List<WeekdayRate> weekdayDistribution;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TrendRow(
          label: l10n.last7DaysLabel,
          bars: [
            for (final day in last7Days)
              _Bar(
                fraction: day.fraction,
                active: day.scheduled,
                letter: weekdayShortLabel(l10n, day.date.weekday),
                emphasized: day == last7Days.last,
              ),
          ],
          color: color,
        ),
        const SizedBox(height: 14),
        _TrendRow(
          label: l10n.weekdayDistributionLabel,
          bars: [
            for (final entry in weekdayDistribution)
              _Bar(
                fraction: entry.rate ?? 0,
                active: entry.rate != null,
                letter: weekdayShortLabel(l10n, entry.weekday),
              ),
          ],
          color: color,
        ),
      ],
    );
  }
}

class _Bar {
  const _Bar({
    required this.fraction,
    required this.active,
    required this.letter,
    this.emphasized = false,
  });

  final double fraction;

  /// False for rest days / no data: track only, letter fainter.
  final bool active;
  final String letter;

  /// Today in the last-7 row.
  final bool emphasized;
}

class _TrendRow extends StatelessWidget {
  const _TrendRow({
    required this.label,
    required this.bars,
    required this.color,
  });

  final String label;
  final List<_Bar> bars;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final tertiary = CupertinoColors.tertiaryLabel.resolveFrom(context);
    final track = CupertinoColors.systemGrey
        .resolveFrom(context)
        .withValues(alpha: 0.18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.secondary.copyWith(color: secondary),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final bar in bars)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 40,
                      child: Center(
                        child: SizedBox(
                          width: 10,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              end: bar.fraction.clamp(0.0, 1.0),
                            ),
                            duration: AppMotion.duration(
                              context,
                              AppMotion.gentle,
                            ),
                            curve: AppMotion.enter,
                            builder: (context, animated, _) => Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: track,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                                if (bar.active)
                                  FractionallySizedBox(
                                    heightFactor:
                                        animated < 0.06 && animated > 0
                                        ? 0.06
                                        : animated,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bar.letter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: bar.emphasized
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: bar.active ? secondary : tertiary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
