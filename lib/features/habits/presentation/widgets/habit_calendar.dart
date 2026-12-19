import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/calendar_month.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Month calendar for one habit, Monday-first, with calm day states:
///
/// - completed: filled with the habit color, white day number
/// - partial: habit-color tint with a habit-color outline
/// - missed scheduled day: muted text
/// - rest day / future / before creation: very muted text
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
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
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
                        style: TextStyle(color: secondary, fontSize: 13),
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
                                  ? const SizedBox(height: 42)
                                  : _CalendarDayCell(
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
            ],
          ),
        ),
      ],
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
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
    final tertiary = CupertinoColors.tertiaryLabel.resolveFrom(context);

    final (Color? fill, Color textColor, Color? outline) = switch (status) {
      HabitDayStatus.completed => (habitColor, CupertinoColors.white, null),
      HabitDayStatus.partial => (
        habitColor.withValues(alpha: 0.18),
        label,
        habitColor,
      ),
      HabitDayStatus.missed => (null, secondary, null),
      HabitDayStatus.todayPending => (null, label, null),
      HabitDayStatus.rest ||
      HabitDayStatus.future ||
      HabitDayStatus.beforeCreation => (null, tertiary, null),
    };

    // Selected day: strong habit-color ring. Today (unselected): a
    // quiet grey ring. Completed/partial fills stay visible either way.
    final ringColor = isSelected ? habitColor : (isToday ? secondary : outline);
    final ringWidth = isSelected ? 2.0 : 1.0;

    return GestureDetector(
      key: ValueKey('calendar-day-$date'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 42,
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
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.duration(context, AppMotion.standard),
                curve: AppMotion.standardCurve,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                ),
                child: Text('${date.day}'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
