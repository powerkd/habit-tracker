import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Cross-habit overview: each habit's last-30-days completion
/// as a quiet bar (habit color), plus weekday rhythm across
/// all habits. Sorted to help adjustment — no ranking labels.
class HabitOverviewSection extends StatelessWidget {
  const HabitOverviewSection({
    super.key,
    required this.overview,
    required this.weekdayRates,
  });

  final List<HabitOverview> overview;

  /// Monday-first, null where nothing was scheduled.
  final List<double?> weekdayRates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    if (overview.isEmpty) return const SizedBox.shrink();
    return CupertinoListSection.insetGrouped(
      header: Text(l10n.reviewOverviewTitle),
      children: [
        for (final entry in overview)
          Padding(
            key: ValueKey('overview-${entry.habit.id}'),
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Color(entry.habit.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: Text(
                    entry.habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: _bar(
                    context,
                    entry.stats.completionRate,
                    Color(entry.habit.colorValue),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 86,
                  child: Text(
                    entry.stats.completionRate == null
                        ? '—'
                        : '${(entry.stats.completionRate! * 100).round()}%'
                              '${entry.focusMinutes > 0 ? ' · ${l10n.focusMinutesUnit(entry.focusMinutes)}' : ''}',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 13,
                      color: secondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            l10n.reviewWeekdayTitle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: secondary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 56,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedContainer(
                            duration: AppMotion.duration(
                              context,
                              AppMotion.gentle,
                            ),
                            curve: AppMotion.enter,
                            width: 18,
                            height: 6 + 50 * (weekdayRates[i] ?? 0),
                            decoration: BoxDecoration(
                              color: CupertinoTheme.of(context).primaryColor
                                  .withValues(
                                    alpha: weekdayRates[i] == null
                                        ? 0.15
                                        : 0.35 + 0.65 * weekdayRates[i]!,
                                  ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _weekdayShort(l10n, i + 1),
                        style: TextStyle(fontSize: 12, color: secondary),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(BuildContext context, double? rate, Color color) {
    final track = CupertinoColors.systemGrey
        .resolveFrom(context)
        .withValues(alpha: 0.18);
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: track,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.gentle),
            curve: AppMotion.enter,
            width: constraints.maxWidth * (rate ?? 0),
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  String _weekdayShort(AppLocalizations l10n, int weekday) => switch (weekday) {
    1 => l10n.weekdayShort1,
    2 => l10n.weekdayShort2,
    3 => l10n.weekdayShort3,
    4 => l10n.weekdayShort4,
    5 => l10n.weekdayShort5,
    6 => l10n.weekdayShort6,
    _ => l10n.weekdayShort7,
  };
}
