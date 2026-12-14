import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/application/optimistic_order.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

Habit _habit(String id) {
  final now = DateTime(2026, 12, 14);
  return Habit(
    id: id,
    name: id,
    colorValue: 0xFF007AFF,
    schedule: WeekdaySchedule.everyDay,
    sortOrder: 0,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  final a = _habit('a');
  final b = _habit('b');
  final c = _habit('c');

  test('inactive order passes habits through and never matches', () {
    final order = OptimisticOrder();
    expect(order.apply([a, b]), [a, b]);
    expect(order.matches([a, b]), isFalse);
  });

  test('apply reorders, drops deleted, appends newly added', () {
    final order = OptimisticOrder()..set(['c', 'a', 'gone']);
    expect(order.apply([a, b, c]).map((h) => h.id), ['c', 'a', 'b']);
  });

  test('matches only when stored order equals the override', () {
    final order = OptimisticOrder()..set(['b', 'a']);
    expect(order.matches([a, b]), isFalse);
    expect(order.matches([b, a]), isTrue);
    expect(order.matches([b, a, c]), isFalse);
    order.clear();
    expect(order.isActive, isFalse);
    expect(order.apply([a, b]), [a, b]);
  });
}
