import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';
import 'package:uuid/uuid.dart';

/// Row <-> domain conversions for todos (also used by backup).
extension TodoRowMapper on TodoRow {
  Todo toDomain() => Todo(
    id: id,
    title: title,
    note: note,
    dueDate: LocalDate.parse(dueDate),
    dueMinutes: dueMinutes,
    reminderMinutes: reminderMinutes,
    priority: TodoPriority.values[priority.clamp(0, 2)],
    completedAt: completedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(completedAt!, isUtc: true),
    sortOrder: sortOrder,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
  );
}

extension TodoMapper on Todo {
  TodosCompanion toCompanion() => TodosCompanion.insert(
    id: id,
    title: title,
    note: Value(note),
    dueDate: dueDate.toString(),
    dueMinutes: Value(dueMinutes),
    reminderMinutes: Value(reminderMinutes),
    priority: Value(priority.index),
    completedAt: Value(completedAt?.toUtc().millisecondsSinceEpoch),
    sortOrder: sortOrder,
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
  );
}

/// Drift persistence for todos.
class DriftTodoRepository {
  DriftTodoRepository(
    this._database, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _idGenerator = idGenerator ?? (() => const Uuid().v4()),
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final String Function() _idGenerator;
  final DateTime Function() _clock;

  Future<List<Todo>> getTodos() async {
    final rows = await _database.select(_database.todos).get();
    return rows.map((row) => row.toDomain()).toList();
  }

  Stream<List<Todo>> watchTodos() {
    final query = _database.select(_database.todos)
      ..orderBy([
        (row) => OrderingTerm.asc(row.sortOrder),
        (row) => OrderingTerm.asc(row.createdAt),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<Todo> createTodo({
    required String title,
    String? note,
    required LocalDate dueDate,
    int? dueMinutes,
    int? reminderMinutes,
    TodoPriority priority = TodoPriority.normal,
  }) async {
    final now = _clock().toUtc();
    final todo = Todo(
      id: _idGenerator(),
      title: title.trim(),
      note: note,
      dueDate: dueDate,
      dueMinutes: dueMinutes,
      reminderMinutes: reminderMinutes,
      priority: priority,
      sortOrder: await _nextSortOrder(),
      createdAt: now,
      updatedAt: now,
    );
    await _database.into(_database.todos).insert(todo.toCompanion());
    return todo;
  }

  Future<void> updateTodo(Todo todo) async {
    final updated = todo.copyWith(
      title: todo.title.trim(),
      updatedAt: _clock().toUtc(),
    );
    await _database.update(_database.todos).replace(updated.toCompanion());
  }

  Future<void> setCompleted(String todoId, bool completed) async {
    final row = await (_database.select(
      _database.todos,
    )..where((row) => row.id.equals(todoId))).getSingleOrNull();
    if (row == null) return;
    final todo = row.toDomain();
    await updateTodo(
      completed
          ? todo.copyWith(completedAt: _clock().toUtc())
          : todo.copyWith(clearCompletedAt: true),
    );
  }

  Future<void> deleteTodo(String todoId) async {
    await (_database.delete(
      _database.todos,
    )..where((row) => row.id.equals(todoId))).go();
  }

  Future<void> reorderTodos(List<String> orderedIds) async {
    await _database.transaction(() async {
      for (var index = 0; index < orderedIds.length; index++) {
        await (_database.update(_database.todos)
              ..where((row) => row.id.equals(orderedIds[index])))
            .write(TodosCompanion(sortOrder: Value(index)));
      }
    });
  }

  Future<int> _nextSortOrder() async {
    final maxSort = _database.todos.sortOrder.max();
    final query = _database.selectOnly(_database.todos)..addColumns([maxSort]);
    final row = await query.getSingle();
    return (row.read(maxSort) ?? -1) + 1;
  }
}
