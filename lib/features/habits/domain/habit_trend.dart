import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// One day's progress for the last-7-days trend bars.
class HabitDayFraction {
  const HabitDayFraction({
    required this.date,
    required this.fraction,
    required this.scheduled,
  });

  final LocalDate date;

  /// count / target snapshot, clamped to 0..1. Rest days and
  /// days before creation are 0 with [scheduled] false, so the UI
  /// can draw them fainter than a missed scheduled day.
  final double fraction;
  final bool scheduled;
}

/// The last 7 days ending [today], oldest first.
List<HabitDayFraction> computeLast7Days({
  required Habit habit,
  required List<CheckIn> checkIns,
  required LocalDate today,
}) {
  final created = LocalDate.fromDateTime(habit.createdAt);
  final byDate = {for (final checkIn in checkIns) checkIn.date: checkIn};
  return [
    for (var offset = 6; offset >= 0; offset--)
      _dayFraction(habit, byDate, today.addDays(-offset), created),
  ];
}

HabitDayFraction _dayFraction(
  Habit habit,
  Map<LocalDate, CheckIn> byDate,
  LocalDate date,
  LocalDate created,
) {
  if (date.isBefore(created) || !habit.schedule.isScheduledOn(date)) {
    return HabitDayFraction(date: date, fraction: 0, scheduled: false);
  }
  final checkIn = byDate[date];
  final fraction = checkIn == null || checkIn.targetSnapshot <= 0
      ? 0.0
      : (checkIn.count / checkIn.targetSnapshot).clamp(0.0, 1.0);
  return HabitDayFraction(date: date, fraction: fraction, scheduled: true);
}

/// Completion rate for one weekday over the habit's lifetime.
class WeekdayRate {
  const WeekdayRate({
    required this.weekday,
    required this.rate,
    required this.scheduledDays,
  });

  /// Monday = 1 .. Sunday = 7.
  final int weekday;

  /// 0..1, or null when no countable day fell on this weekday
  /// (unscheduled weekday, or only an unfinished today).
  final double? rate;
  final int scheduledDays;
}

/// Per-weekday completion rates, Monday first. Same denominator
/// rule as HabitStats: past scheduled days count, today only
/// once completed.
List<WeekdayRate> computeWeekdayDistribution({
  required Habit habit,
  required List<CheckIn> checkIns,
  required LocalDate today,
}) {
  final created = LocalDate.fromDateTime(habit.createdAt);
  final byDate = {for (final checkIn in checkIns) checkIn.date: checkIn};
  final completed = List.filled(8, 0);
  final scheduled = List.filled(8, 0);
  for (var date = created; !date.isAfter(today); date = date.addDays(1)) {
    if (!habit.schedule.isScheduledOn(date)) continue;
    final checkIn = byDate[date];
    final done = checkIn != null && checkIn.isComplete;
    if (done) completed[date.weekday]++;
    if (date.isBefore(today) || done) scheduled[date.weekday]++;
  }
  return [
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
      WeekdayRate(
        weekday: weekday,
        rate: scheduled[weekday] == 0
            ? null
            : completed[weekday] / scheduled[weekday],
        scheduledDays: scheduled[weekday],
      ),
  ];
}
