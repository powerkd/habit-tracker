import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/review/domain/data_export.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

void main() {
  final habit = Habit(
    id: 'h1',
    name: 'Read, "deep"',
    colorValue: 0xFF007AFF,
    schedule: WeekdaySchedule.everyDay,
    sortOrder: 0,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );
  final note = DailyNote(
    date: LocalDate(2026, 12, 21),
    text: 'Line one\nLine "two", with comma',
    mood: Mood.calm,
    energy: 3,
    createdAt: DateTime.utc(2026, 12, 21),
    updatedAt: DateTime.utc(2026, 12, 21),
  );
  const labels = ExportLabels(
    weekReviewTitle: 'Review',
    completion: 'Completion',
    focusMinutes: 'Focus',
    todosCompleted: 'Tasks',
    notes: 'Marks',
    reflection: 'Reflection',
    dailyNotesTitle: 'Daily marks',
    moodLabel: _moodName,
  );

  test('check-ins CSV escapes commas and quotes', () {
    final csv = checkInsCsv(
      [habit],
      [
        CheckIn(
          habitId: 'h1',
          date: LocalDate(2026, 12, 21),
          count: 2,
          targetSnapshot: 2,
        ),
      ],
    );
    expect(csv, contains('date,habit,count,target,completed'));
    expect(csv, contains('2026-12-21,"Read, ""deep""",2,2,true'));
  });

  test('daily notes CSV escapes newlines', () {
    final csv = dailyNotesCsv([note]);
    expect(csv, contains('date,mood,energy,text'));
    expect(
      csv,
      contains('2026-12-21,calm,3,"Line one\nLine ""two"", with comma"'),
    );
  });

  test('focus and todos CSV have stable headers', () {
    final focusCsv = focusSessionsCsv(
      [habit],
      [
        FocusSession(
          id: 'f1',
          habitId: 'h1',
          startedAt: DateTime.utc(2026, 12, 21, 12),
          plannedMinutes: 60,
          actualSeconds: 3600,
          status: FocusStatus.completed,
          createdAt: DateTime.utc(2026, 12, 21, 12),
          updatedAt: DateTime.utc(2026, 12, 21, 13),
        ),
      ],
    );
    expect(focusCsv, contains('planned_minutes,actual_minutes,status'));
    expect(focusCsv, contains(',60,60.0,completed'));

    final todoCsv = todosCsv([
      Todo(
        id: 't1',
        title: 'Pay, rent',
        dueDate: LocalDate(2026, 12, 22),
        sortOrder: 0,
        createdAt: DateTime(2026, 12, 21),
        updatedAt: DateTime(2026, 12, 21),
      ),
    ]);
    expect(todoCsv, contains('"Pay, rent",2026-12-22,normal,,'));
  });

  test('weekly markdown carries summary, notes, reflection', () {
    final review = computeWeekReview(
      habits: [habit],
      checkIns: [
        CheckIn(
          habitId: 'h1',
          date: LocalDate(2026, 12, 21),
          count: 1,
          targetSnapshot: 1,
        ),
      ],
      focusSessions: const [],
      todos: const [],
      notes: [note],
      weekStart: LocalDate(2026, 12, 21),
      today: LocalDate(2026, 12, 23),
    );
    final markdown = weeklyReviewMarkdown(
      review: review,
      labels: labels,
      reflection: 'Steady.',
    );
    expect(markdown, contains('# Review 2026-12-21 – 2026-12-27'));
    expect(markdown, contains('- Completion: 50% (1/2)'));
    expect(markdown, contains('calm × 1'));
    expect(markdown, contains('## Reflection'));
    expect(markdown, contains('Steady.'));
  });

  test('daily notes markdown is a journal', () {
    final markdown = dailyNotesMarkdown([note], labels);
    expect(markdown, contains('# Daily marks'));
    expect(markdown, contains('## 2026-12-21'));
    expect(markdown, contains('calm'));
  });
}

String _moodName(Mood mood) => mood.name;
