import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Quiet today overview above the list: the date, how many of
/// today's habits are done, and a 2pt horizon line that fills as
/// the day completes — echoing the Daymark icon. No celebration
/// when everything is done, just a calm sentence.
class TodaySummary extends StatelessWidget {
  const TodaySummary({
    super.key,
    required this.today,
    required this.completed,
    required this.total,
  });

  final LocalDate today;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final dateLabel = DateFormat.MMMEd(l10n.localeName)
        .format(DateTime(today.year, today.month, today.day));
    final allDone = total > 0 && completed >= total;
    final fraction = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: AppMotion.duration(context, AppMotion.standard),
                child: Text(
                  allDone
                      ? l10n.todayAllDoneSummary
                      : l10n.todayCompletedSummary(completed, total),
                  key: ValueKey(allDone),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.secondary.copyWith(color: secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // The horizon line: faint track, terracotta fill (the
          // icon's half-sun color) growing with the day.
          SizedBox(
            height: 2,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: fraction),
              duration: AppMotion.duration(context, AppMotion.gentle),
              curve: AppMotion.enter,
              builder: (context, animated, _) => Stack(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: CupertinoColors.separator.resolveFrom(context),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const SizedBox.expand(),
                  ),
                  FractionallySizedBox(
                    widthFactor: animated,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFC99A68),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
