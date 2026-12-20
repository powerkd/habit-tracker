import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

/// Every check-in (review / Year in Pixels / export).
final allCheckInsProvider = StreamProvider<List<CheckIn>>((ref) {
  return ref.watch(habitRepositoryProvider).watchAllCheckIns();
});

/// Every focus session (review / export).
final allFocusSessionsProvider = StreamProvider<List<FocusSession>>((ref) {
  return ref.watch(focusRepositoryProvider).watchAllSessions();
});

/// All records the review page and exports aggregate over.
/// One snapshot object so widgets never juggle six AsyncValues.
class ReviewData {
  const ReviewData({
    required this.habits,
    required this.checkIns,
    required this.focusSessions,
    required this.todos,
    required this.notes,
    required this.reflections,
  });

  final List<Habit> habits;
  final List<CheckIn> checkIns;
  final List<FocusSession> focusSessions;
  final List<Todo> todos;
  final List<DailyNote> notes;
  final List<WeeklyReflection> reflections;
}

final reviewDataProvider = Provider<AsyncValue<ReviewData>>((ref) {
  final habits = ref.watch(habitsProvider);
  final checkIns = ref.watch(allCheckInsProvider);
  final focus = ref.watch(allFocusSessionsProvider);
  final todos = ref.watch(todosProvider);
  final notes = ref.watch(dailyNotesProvider);
  final reflections = ref.watch(weeklyReflectionsProvider);
  final parts = [habits, checkIns, focus, todos, notes, reflections];
  for (final part in parts) {
    if (part.hasError) {
      return AsyncValue.error(part.error!, part.stackTrace!);
    }
  }
  if (parts.any((part) => part.isLoading)) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(
    ReviewData(
      habits: habits.requireValue,
      checkIns: checkIns.requireValue,
      focusSessions: focus.requireValue,
      todos: todos.requireValue,
      notes: notes.requireValue,
      reflections: reflections.requireValue,
    ),
  );
});
