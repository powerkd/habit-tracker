import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

// 2026-12-21 is a Monday.
final monday = LocalDate(2026, 12, 21);
final wednesday = LocalDate(2026, 12, 23);

Habit habit(String id, {int sortOrder = 0}) => Habit(
  id: id,
  name: id,
  colorValue: 0xFF007AFF,
  schedule: WeekdaySchedule.everyDay,
  sortOrder: sortOrder,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);

CheckIn done(String habitId, LocalDate date) =>
    CheckIn(habitId: habitId, date: date, count: 1, targetSnapshot: 1);

FocusSession focus(DateTime start, int minutes, {String? habitId}) =>
    FocusSession(
      id: 'f-${start.millisecondsSinceEpoch}-$minutes',
      habitId: habitId,
      startedAt: start,
      endedAt: start.add(Duration(minutes: minutes)),
      plannedMinutes: minutes,
      actualSeconds: minutes * 60,
      accumulatedSeconds: minutes * 60,
      status: FocusStatus.completed,
      createdAt: start,
      updatedAt: start,
    );

DailyNote note(LocalDate date, Mood mood) => DailyNote(
  date: date,
  text: 'mark $date',
  mood: mood,
  createdAt: DateTime.utc(2026, 12, 21),
  updatedAt: DateTime.utc(2026, 12, 21),
);

void main() {
  test('weekStartOf finds Monday', () {
    expect(weekStartOf(wednesday), monday);
    expect(weekStartOf(monday), monday);
    expect(weekStartOf(LocalDate(2026, 12, 27)), monday); // Sunday
  });

  test('weekly review aggregates habits, focus, todos, moods', () {
    final review = computeWeekReview(
      habits: [habit('read'), habit('run', sortOrder: 1)],
      checkIns: [
        done('read', monday),
        done('read', monday.addDays(1)),
        done('run', monday),
        done('read', monday.addDays(-1)), // previous week, excluded
      ],
      focusSessions: [
        focus(DateTime(2026, 12, 21, 20), 60, habitId: 'read'),
        focus(DateTime(2026, 12, 22, 20), 30),
        focus(DateTime(2026, 12, 14, 20), 90), // previous week
      ],
      todos: [
        Todo(
          id: 't1',
          title: 'Done this week',
          dueDate: monday,
          completedAt: DateTime(2026, 12, 22, 10),
          sortOrder: 0,
          createdAt: DateTime(2026, 12, 21),
          updatedAt: DateTime(2026, 12, 22),
        ),
        Todo(
          id: 't2',
          title: 'Still open',
          dueDate: monday,
          sortOrder: 1,
          createdAt: DateTime(2026, 12, 21),
          updatedAt: DateTime(2026, 12, 21),
        ),
      ],
      notes: [
        note(monday, Mood.calm),
        note(monday.addDays(1), Mood.calm),
        note(monday.addDays(2), Mood.tired),
        note(monday.addDays(-2), Mood.bright), // previous week
      ],
      weekStart: monday,
      today: wednesday,
    );

    // Mon+Tue count for both habits; unfinished Wed excluded.
    expect(review.scheduledDays, 4);
    expect(review.completedDays, 3);
    expect(review.completionRate, 0.75);
    expect(review.focusMinutes, 90);
    expect(review.focusSessions, 2);
    expect(review.todosCompleted, 1);
    expect(review.notesCount, 3);
    expect(review.moodCounts, {Mood.calm: 2, Mood.tired: 1});
  });

  test('habit overview sorts by rate and carries focus minutes', () {
    final overview = computeHabitOverview(
      habits: [habit('weak'), habit('strong', sortOrder: 1)],
      checkIns: [
        for (var i = 1; i <= 10; i++) done('strong', wednesday.addDays(-i)),
        done('weak', wednesday.addDays(-1)),
      ],
      focusSessions: [focus(DateTime(2026, 12, 22, 20), 45, habitId: 'strong')],
      today: wednesday,
    );
    expect(overview.first.habit.id, 'strong');
    expect(overview.first.focusMinutes, 45);
    expect(overview.last.habit.id, 'weak');
  });

  test('weekday rates exclude unfinished today', () {
    final rates = weekdayCompletionRates(
      habits: [habit('read')],
      checkIns: [done('read', monday)], // Monday done, Tue missed
      today: wednesday,
      days: 3, // Mon, Tue, Wed(today, unfinished)
    );
    expect(rates[0], 1.0); // Monday
    expect(rates[1], 0.0); // Tuesday
    expect(rates[2], isNull); // Wednesday not counted yet
  });

  test('day summary and year map cover leap years', () {
    final summary = summarizeDay(
      date: monday,
      habits: [habit('read'), habit('run', sortOrder: 1)],
      checkIns: [done('read', monday)],
      focusSessions: [focus(DateTime(2026, 12, 21, 20), 60)],
      todos: const [],
      notes: [note(monday, Mood.focused)],
    );
    expect(summary.scheduledHabits, 2);
    expect(summary.completedHabits, 1);
    expect(summary.completionRatio, 0.5);
    expect(summary.focusMinutes, 60);
    expect(summary.note?.mood, Mood.focused);
    expect(summary.hasAnyMark, isTrue);

    final year = summarizeYear(
      year: 2028, // leap year
      habits: const [],
      checkIns: const [],
      focusSessions: const [],
      todos: const [],
      notes: const [],
    );
    expect(year.length, 366);
    expect(year.containsKey(LocalDate(2028, 2, 29)), isTrue);
  });
}
