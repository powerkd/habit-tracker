import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

void main() {
  final today = LocalDate(2026, 12, 21);
  Todo todo({LocalDate? due, DateTime? completedAt}) => Todo(
    id: 't1',
    title: 'Buy milk',
    dueDate: due ?? today,
    completedAt: completedAt,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
  );

  test('open overdue todo carries over into today', () {
    final overdue = todo(due: today.addDays(-3));
    expect(overdue.isVisibleOn(today), isTrue);
    expect(overdue.isOverdueOn(today), isTrue);
  });

  test('future todo is hidden today', () {
    expect(todo(due: today.addDays(1)).isVisibleOn(today), isFalse);
  });

  test('completed today stays visible, completed earlier hides', () {
    final doneToday = todo(completedAt: DateTime(2026, 12, 21, 9));
    final doneYesterday = todo(completedAt: DateTime(2026, 12, 20, 9));
    expect(doneToday.isVisibleOn(today), isTrue);
    expect(doneYesterday.isVisibleOn(today), isFalse);
  });
}
