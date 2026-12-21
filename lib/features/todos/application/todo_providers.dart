import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/application/reminder_coordinator.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

final todoRepositoryProvider = Provider<DriftTodoRepository>((ref) {
  return DriftTodoRepository(ref.watch(appDatabaseProvider));
});

final todosProvider = StreamProvider<List<Todo>>((ref) {
  return ref.watch(todoRepositoryProvider).watchTodos();
});

/// Todos shown today: open ones due today or carried over from
/// earlier days, plus those completed today. Open first (by saved
/// order), completed sink to the bottom.
final todayTodosProvider = Provider<AsyncValue<List<Todo>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(todosProvider).whenData((todos) {
    final visible = todos.where((todo) => todo.isVisibleOn(today)).toList();
    visible.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return visible;
  });
});

class TodoActions {
  TodoActions(this._repository, this._today, [this._reminders]);

  final DriftTodoRepository _repository;
  final LocalDate Function() _today;
  final ReminderCoordinator? _reminders;

  Future<Todo> create({
    required String title,
    String? note,
    LocalDate? dueDate,
    int? dueMinutes,
    int? reminderMinutes,
    TodoPriority priority = TodoPriority.normal,
  }) async {
    final todo = await _repository.createTodo(
      title: title,
      note: note,
      dueDate: dueDate ?? _today(),
      dueMinutes: dueMinutes,
      reminderMinutes: reminderMinutes,
      priority: priority,
    );
    await _reminders?.refreshTodo(todo.id);
    return todo;
  }

  Future<void> update(Todo todo) async {
    await _repository.updateTodo(todo);
    await _reminders?.refreshTodo(todo.id);
  }

  Future<void> setCompleted(String todoId, bool completed) async {
    await _repository.setCompleted(todoId, completed);
    // Completing cancels the reminder; un-completing restores it.
    await _reminders?.refreshTodo(todoId);
  }

  Future<void> delete(String todoId) async {
    await _repository.deleteTodo(todoId);
    await _reminders?.cancelTodo(todoId);
  }

  Future<void> reorder(List<String> orderedIds) =>
      _repository.reorderTodos(orderedIds);
}

final todoActionsProvider = Provider<TodoActions>((ref) {
  return TodoActions(
    ref.watch(todoRepositoryProvider),
    () => ref.read(todayProvider),
    ref.watch(reminderCoordinatorProvider),
  );
});
