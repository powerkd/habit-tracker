import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// How one calendar day relates to a habit, for the detail calendar.
///
/// Judged against the habit's *current* schedule (the approved model
/// keeps no schedule history) and each check-in's target snapshot.
enum HabitDayStatus {
  /// Scheduled, and the check-in reached its target snapshot.
  completed,

  /// Scheduled with some check-ins, but below the target snapshot.
  /// Includes today while it is still in progress.
  partial,

  /// Scheduled in the past with no check-in at all.
  missed,

  /// Not a scheduled weekday.
  rest,

  /// Scheduled today, no check-in yet. Not yet a miss.
  todayPending,

  /// A future day (scheduled or not).
  future,

  /// Before the habit was created.
  beforeCreation,
}

/// Classifies [date] for [habit] given its [checkIn] that day (if any)
/// and the current [today].
HabitDayStatus classifyHabitDay({
  required Habit habit,
  required LocalDate date,
  required LocalDate today,
  CheckIn? checkIn,
}) {
  final created = LocalDate.fromDateTime(habit.createdAt);
  if (date.isBefore(created)) return HabitDayStatus.beforeCreation;
  if (date.isAfter(today)) return HabitDayStatus.future;
  if (!habit.schedule.isScheduledOn(date)) return HabitDayStatus.rest;
  if (checkIn != null && checkIn.isComplete) {
    return HabitDayStatus.completed;
  }
  if (checkIn != null) return HabitDayStatus.partial;
  if (date == today) return HabitDayStatus.todayPending;
  return HabitDayStatus.missed;
}

/// Aggregate statistics for one habit over a window of days.
class HabitStats {
  const HabitStats({
    required this.completedDays,
    required this.scheduledDays,
    required this.totalCheckIns,
  });

  /// Scheduled days completed (check-in count reached the target
  /// snapshot) within the window.
  final int completedDays;

  /// Denominator for the completion rate: scheduled days in the
  /// window that are strictly before today, plus today itself only
  /// when today is already completed. An unfinished today therefore
  /// does not drag the rate down mid-day, and a completed today
  /// counts immediately.
  final int scheduledDays;

  /// Sum of all check-in counts in the window, including any logged
  /// on rest days (possible after a schedule change).
  final int totalCheckIns;

  /// Completion rate in 0..1, or null when no scheduled day counts
  /// yet (e.g. a habit created today that is not yet completed).
  double? get completionRate =>
      scheduledDays == 0 ? null : completedDays / scheduledDays;
}

/// Computes [HabitStats] for [habit] from its [checkIns].
///
/// The window runs from the later of the habit's creation date and
/// [windowStart] (when given, e.g. 29 days ago for a last-30-days
/// rate) through [windowEnd] (default [today]; pass an earlier
/// date for the previous-30-days comparison window). Rest days
/// never enter the rate. A day is
/// completed when its check-in count reaches that check-in's target
/// snapshot, so later target changes do not rewrite history.
HabitStats computeHabitStats({
  required Habit habit,
  required List<CheckIn> checkIns,
  required LocalDate today,
  LocalDate? windowStart,
  LocalDate? windowEnd,
}) {
  final created = LocalDate.fromDateTime(habit.createdAt);
  var start = created;
  if (windowStart != null && windowStart.isAfter(start)) {
    start = windowStart;
  }
  var end = today;
  if (windowEnd != null && windowEnd.isBefore(end)) {
    end = windowEnd;
  }

  final byDate = {for (final checkIn in checkIns) checkIn.date: checkIn};
  var completedDays = 0;
  var scheduledDays = 0;
  var totalCheckIns = 0;

  for (final checkIn in checkIns) {
    if (!checkIn.date.isBefore(start) && !checkIn.date.isAfter(end)) {
      totalCheckIns += checkIn.count;
    }
  }

  for (var date = start; !date.isAfter(end); date = date.addDays(1)) {
    if (!habit.schedule.isScheduledOn(date)) continue;
    final checkIn = byDate[date];
    final completed = checkIn != null && checkIn.isComplete;
    if (completed) completedDays++;
    // Today joins the denominator only once completed (see
    // HabitStats.scheduledDays).
    if (date.isBefore(today) || completed) scheduledDays++;
  }

  return HabitStats(
    completedDays: completedDays,
    scheduledDays: scheduledDays,
    totalCheckIns: totalCheckIns,
  );
}
