import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

/// Monday of the week containing [date] (weeks start Monday,
/// matching the habit calendar).
LocalDate weekStartOf(LocalDate date) => date.addDays(1 - date.weekday);

bool _inRange(LocalDate date, LocalDate from, LocalDate to) =>
    !date.isBefore(from) && !date.isAfter(to);

/// Everything the weekly review page shows for one week,
/// computed live from the underlying records — nothing is
/// stored, so edits to history are reflected immediately.
class WeekReview {
  const WeekReview({
    required this.weekStart,
    required this.scheduledDays,
    required this.completedDays,
    required this.focusMinutes,
    required this.focusSessions,
    required this.todosCompleted,
    required this.moodCounts,
    required this.notes,
  });

  final LocalDate weekStart;

  /// Habit-days scheduled this week (unfinished today excluded,
  /// same rule as [HabitStats]).
  final int scheduledDays;
  final int completedDays;

  /// Completed focus time, whole minutes.
  final int focusMinutes;
  final int focusSessions;
  final int todosCompleted;

  /// Mood distribution over the week's notes.
  final Map<Mood, int> moodCounts;

  /// The week's daily notes, oldest first.
  final List<DailyNote> notes;

  LocalDate get weekEnd => weekStart.addDays(6);

  double? get completionRate =>
      scheduledDays == 0 ? null : completedDays / scheduledDays;

  int get notesCount => notes.length;
}

WeekReview computeWeekReview({
  required List<Habit> habits,
  required List<CheckIn> checkIns,
  required List<FocusSession> focusSessions,
  required List<Todo> todos,
  required List<DailyNote> notes,
  required LocalDate weekStart,
  required LocalDate today,
}) {
  final weekEnd = weekStart.addDays(6);
  var scheduled = 0;
  var completed = 0;
  for (final habit in habits) {
    final stats = computeHabitStats(
      habit: habit,
      checkIns: [
        for (final checkIn in checkIns)
          if (checkIn.habitId == habit.id) checkIn,
      ],
      today: today,
      windowStart: weekStart,
      windowEnd: weekEnd,
    );
    scheduled += stats.scheduledDays;
    completed += stats.completedDays;
  }

  var focusSeconds = 0;
  var sessionCount = 0;
  for (final session in focusSessions) {
    if (session.status != FocusStatus.completed) continue;
    final day = LocalDate.fromDateTime(session.startedAt);
    if (!_inRange(day, weekStart, weekEnd)) continue;
    focusSeconds += session.actualSeconds;
    sessionCount++;
  }

  final todosDone = todos.where((todo) {
    final done = todo.completedAt;
    return done != null &&
        _inRange(LocalDate.fromDateTime(done), weekStart, weekEnd);
  }).length;

  final weekNotes =
      notes.where((note) => _inRange(note.date, weekStart, weekEnd)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  final moodCounts = <Mood, int>{};
  for (final note in weekNotes) {
    final mood = note.mood;
    if (mood != null) moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
  }

  return WeekReview(
    weekStart: weekStart,
    scheduledDays: scheduled,
    completedDays: completed,
    focusMinutes: focusSeconds ~/ 60,
    focusSessions: sessionCount,
    todosCompleted: todosDone,
    moodCounts: moodCounts,
    notes: weekNotes,
  );
}

/// One habit's last-30-days standing for the cross-habit
/// overview. Sorted for adjustment, never labelled worst/best.
class HabitOverview {
  const HabitOverview({
    required this.habit,
    required this.stats,
    required this.focusMinutes,
  });

  final Habit habit;

  /// Last 30 days (including today under the usual rule).
  final HabitStats stats;

  /// Completed focus minutes linked to this habit, last 30 days.
  final int focusMinutes;
}

List<HabitOverview> computeHabitOverview({
  required List<Habit> habits,
  required List<CheckIn> checkIns,
  required List<FocusSession> focusSessions,
  required LocalDate today,
}) {
  final windowStart = today.addDays(-29);
  final overview = [
    for (final habit in habits)
      HabitOverview(
        habit: habit,
        stats: computeHabitStats(
          habit: habit,
          checkIns: [
            for (final checkIn in checkIns)
              if (checkIn.habitId == habit.id) checkIn,
          ],
          today: today,
          windowStart: windowStart,
        ),
        focusMinutes:
            focusSessions
                .where(
                  (session) =>
                      session.habitId == habit.id &&
                      session.status == FocusStatus.completed &&
                      _inRange(
                        LocalDate.fromDateTime(session.startedAt),
                        windowStart,
                        today,
                      ),
                )
                .fold(0, (sum, session) => sum + session.actualSeconds) ~/
            60,
      ),
  ];
  overview.sort((a, b) {
    final rateA = a.stats.completionRate;
    final rateB = b.stats.completionRate;
    if (rateA == null && rateB == null) {
      return a.habit.sortOrder.compareTo(b.habit.sortOrder);
    }
    if (rateA == null) return 1;
    if (rateB == null) return -1;
    final byRate = rateB.compareTo(rateA);
    return byRate != 0
        ? byRate
        : a.habit.sortOrder.compareTo(b.habit.sortOrder);
  });
  return overview;
}

/// Completion rate per weekday (Monday first) across all habits
/// over the last [days] days; null where nothing was scheduled.
/// An unfinished today does not count against its weekday.
List<double?> weekdayCompletionRates({
  required List<Habit> habits,
  required List<CheckIn> checkIns,
  required LocalDate today,
  int days = 90,
}) {
  final byKey = {
    for (final checkIn in checkIns)
      '${checkIn.habitId}|${checkIn.date}': checkIn,
  };
  final scheduled = List<int>.filled(7, 0);
  final completed = List<int>.filled(7, 0);
  for (var offset = days - 1; offset >= 0; offset--) {
    final date = today.addDays(-offset);
    for (final habit in habits) {
      if (date.isBefore(LocalDate.fromDateTime(habit.createdAt))) continue;
      if (!habit.schedule.isScheduledOn(date)) continue;
      final checkIn = byKey['${habit.id}|$date'];
      final done = checkIn != null && checkIn.isComplete;
      if (date.isBefore(today) || done) {
        scheduled[date.weekday - 1]++;
        if (done) completed[date.weekday - 1]++;
      }
    }
  }
  return [
    for (var i = 0; i < 7; i++)
      scheduled[i] == 0 ? null : completed[i] / scheduled[i],
  ];
}

/// One day's aggregate, for Year in Pixels cells and the
/// tap-a-day detail.
class DaySummary {
  const DaySummary({
    required this.date,
    required this.scheduledHabits,
    required this.completedHabits,
    required this.focusMinutes,
    required this.todosCompleted,
    this.note,
  });

  final LocalDate date;
  final int scheduledHabits;
  final int completedHabits;
  final int focusMinutes;
  final int todosCompleted;
  final DailyNote? note;

  /// 0..1, or null when nothing was scheduled that day.
  double? get completionRatio =>
      scheduledHabits == 0 ? null : completedHabits / scheduledHabits;

  bool get hasAnyMark =>
      completedHabits > 0 ||
      focusMinutes > 0 ||
      todosCompleted > 0 ||
      note != null;
}

DaySummary summarizeDay({
  required LocalDate date,
  required List<Habit> habits,
  required List<CheckIn> checkIns,
  required List<FocusSession> focusSessions,
  required List<Todo> todos,
  required List<DailyNote> notes,
}) {
  final byKey = {
    for (final checkIn in checkIns)
      '${checkIn.habitId}|${checkIn.date}': checkIn,
  };
  var scheduled = 0;
  var completed = 0;
  for (final habit in habits) {
    if (date.isBefore(LocalDate.fromDateTime(habit.createdAt))) continue;
    if (!habit.schedule.isScheduledOn(date)) continue;
    scheduled++;
    final checkIn = byKey['${habit.id}|$date'];
    if (checkIn != null && checkIn.isComplete) completed++;
  }
  final focusSeconds = focusSessions
      .where(
        (session) =>
            session.status == FocusStatus.completed &&
            LocalDate.fromDateTime(session.startedAt) == date,
      )
      .fold(0, (sum, session) => sum + session.actualSeconds);
  final todosDone = todos.where((todo) {
    final done = todo.completedAt;
    return done != null && LocalDate.fromDateTime(done) == date;
  }).length;
  return DaySummary(
    date: date,
    scheduledHabits: scheduled,
    completedHabits: completed,
    focusMinutes: focusSeconds ~/ 60,
    todosCompleted: todosDone,
    note: notes.where((note) => note.date == date).firstOrNull,
  );
}

/// Summaries for every day of [year], Jan 1 first. Pre-groups
/// records by date so a full year stays cheap.
Map<LocalDate, DaySummary> summarizeYear({
  required int year,
  required List<Habit> habits,
  required List<CheckIn> checkIns,
  required List<FocusSession> focusSessions,
  required List<Todo> todos,
  required List<DailyNote> notes,
}) {
  final result = <LocalDate, DaySummary>{};
  var date = LocalDate(year, 1, 1);
  while (date.year == year) {
    result[date] = summarizeDay(
      date: date,
      habits: habits,
      checkIns: checkIns,
      focusSessions: focusSessions,
      todos: todos,
      notes: notes,
    );
    date = date.addDays(1);
  }
  return result;
}
