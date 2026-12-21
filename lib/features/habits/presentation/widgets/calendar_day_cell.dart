import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// One day cell of [HabitCalendar]: state fill/marker plus a
/// full accessibility label (date + status + selected).
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.date,
    required this.status,
    required this.habitColor,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final LocalDate date;
  final HabitDayStatus status;
  final Color habitColor;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    // Rest/future/before-creation use secondaryLabel at reduced
    // alpha instead of tertiaryLabel: tertiary fell under 2:1 in
    // light mode and the numbers nearly vanished (audit M2).
    final (Color? fill, Color textColor, Color? outline) = switch (status) {
      HabitDayStatus.completed => (
        habitColor,
        AppTheme.onFillColor(habitColor),
        null,
      ),
      HabitDayStatus.partial => (
        habitColor.withValues(alpha: 0.18),
        label,
        habitColor,
      ),
      HabitDayStatus.missed => (null, secondary, null),
      HabitDayStatus.todayPending => (null, label, null),
      HabitDayStatus.rest => (null, secondary.withValues(alpha: 0.85), null),
      HabitDayStatus.future || HabitDayStatus.beforeCreation => (
        null,
        secondary.withValues(alpha: 0.62),
        null,
      ),
    };

    // Selected day: strong habit-color ring. Today (unselected): a
    // quiet grey ring. Completed/partial fills stay visible either way.
    final ringColor = isSelected ? habitColor : (isToday ? secondary : outline);
    final ringWidth = isSelected ? 2.0 : 1.0;

    final l10n = AppLocalizations.of(context);
    final dateLabel = DateFormat.yMMMd(l10n.localeName)
        .format(DateTime(date.year, date.month, date.day));
    final statusLabel = switch (status) {
      HabitDayStatus.completed => l10n.dayStatusCompleted,
      HabitDayStatus.partial => l10n.dayStatusPartial,
      HabitDayStatus.missed => l10n.dayStatusMissed,
      HabitDayStatus.rest => l10n.dayStatusRest,
      HabitDayStatus.todayPending => l10n.dayStatusTodayPending,
      HabitDayStatus.future => l10n.dayStatusFuture,
      HabitDayStatus.beforeCreation => l10n.dayStatusBeforeCreation,
    };
    return Semantics(
      button: true,
      selected: isSelected,
      label: l10n.calendarDaySemanticLabel(dateLabel, statusLabel),
      onTap: onTap,
      child: GestureDetector(
        key: ValueKey('calendar-day-$date'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: SizedBox(
            height: 44,
            child: Center(
              child: AnimatedScale(
                scale: isSelected ? 1.1 : 1,
                duration: AppMotion.duration(context, AppMotion.standard),
                curve: AppMotion.spring,
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.standard),
                  curve: AppMotion.standardCurve,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: Border.all(
                      color: ringColor ?? CupertinoColors.transparent,
                      width: ringWidth,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: AppMotion.duration(
                          context,
                          AppMotion.standard,
                        ),
                        curve: AppMotion.standardCurve,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: textColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                        child: Text('${date.day}'),
                      ),
                      // Shape marker for a missed scheduled day: a
                      // small dot under the number, distinct from a
                      // plain rest day even without color vision.
                      if (status == HabitDayStatus.missed)
                        Positioned(
                          bottom: 3,
                          child: Container(
                            key: ValueKey('calendar-missed-dot-$date'),
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
