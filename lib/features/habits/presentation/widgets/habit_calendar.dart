import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/habits/domain/calendar_month.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/calendar_day_cell.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/calendar_legend.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Month calendar for one habit, Monday-first, with calm day states:
///
/// - completed: filled with the habit color, readable day number
/// - partial: habit-color tint with a habit-color outline
/// - missed scheduled day: muted text plus a small dot under the
///   number (shape channel, so it never relies on color alone)
/// - rest day / future / before creation: muted text, no dot
/// A legend under the grid names the four states.
/// - today: an outline ring; the selected day gets a stronger ring
///
/// Tapping a day only selects it for the read-only detail line —
/// there is deliberately no make-up check-in editing here.
class HabitCalendar extends StatefulWidget {
  const HabitCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.selectedDate,
    required this.habitColor,
    required this.statusOf,
    required this.onSelectDate,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
  });

  final CalendarMonth month;
  final LocalDate today;
  final LocalDate selectedDate;
  final Color habitColor;
  final HabitDayStatus Function(LocalDate date) statusOf;
  final ValueChanged<LocalDate> onSelectDate;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;

  @override
  State<HabitCalendar> createState() => _HabitCalendarState();
}

class _HabitCalendarState extends State<HabitCalendar> {
  /// Slide direction of the last month change.
  int _direction = 1;

  @override
  void didUpdateWidget(HabitCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIndex = oldWidget.month.year * 12 + oldWidget.month.month;
    final newIndex = widget.month.year * 12 + widget.month.month;
    if (newIndex != oldIndex) _direction = newIndex > oldIndex ? 1 : -1;
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final today = widget.today;
    final selectedDate = widget.selectedDate;
    final habitColor = widget.habitColor;
    final statusOf = widget.statusOf;
    final onSelectDate = widget.onSelectDate;
    final onPreviousMonth = widget.onPreviousMonth;
    final onNextMonth = widget.onNextMonth;
    final canGoNext = widget.canGoNext;
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final monthTitle = DateFormat.yMMMM(l10n.localeName)
        .format(DateTime(month.year, month.month));

    return CupertinoListSection.insetGrouped(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Column(
            children: [
              Row(
                children: [
                  CupertinoButton(
                    key: const ValueKey('calendar-previous-month'),
                    padding: const EdgeInsets.all(8),
                    onPressed: onPreviousMonth,
                    child: Semantics(
                      label: l10n.previousMonth,
                      child: const Icon(CupertinoIcons.chevron_left),
                    ),
                  ),
                  Expanded(
                    child: CrossfadeSlide(
                      direction: _direction,
                      child: KeyedSubtree(
                        key: ValueKey(
                          'calendar-month-${month.year}-${month.month}',
                        ),
                        child: Text(
                          monthTitle,
                          key: const ValueKey('calendar-month-title'),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headline,
                        ),
                      ),
                    ),
                  ),
                  CupertinoButton(
                    key: const ValueKey('calendar-next-month'),
                    padding: const EdgeInsets.all(8),
                    onPressed: canGoNext ? onNextMonth : null,
                    child: Semantics(
                      label: l10n.nextMonth,
                      child: const Icon(CupertinoIcons.chevron_right),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  for (var weekday = 1; weekday <= 7; weekday++)
                    Expanded(
                      child: Text(
                        weekdayShortLabel(l10n, weekday),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.secondary.copyWith(
                          color: secondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              CrossfadeSlide(
                direction: _direction,
                child: Column(
                  key: ValueKey('calendar-weeks-${month.year}-${month.month}'),
                  children: [
                    for (final week in month.weeks)
                      Row(
                        children: [
                          for (final date in week)
                            Expanded(
                              child: date == null
                                  ? const SizedBox(height: 44)
                                  : CalendarDayCell(
                                      date: date,
                                      status: statusOf(date),
                                      habitColor: habitColor,
                                      isToday: date == today,
                                      isSelected: date == selectedDate,
                                      onTap: () => onSelectDate(date),
                                    ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              CalendarLegend(habitColor: habitColor),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ],
    );
  }
}
