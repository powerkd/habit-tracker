import 'dart:async';

import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

/// In-memory [HabitRepository] for widget tests, mirroring the real
/// implementation's semantics (snapshot on first check-in, delete on
/// zero, cascade delete).
class FakeHabitRepository implements HabitRepository {
  FakeHabitRepository([
    List<Habit> habits = const [],
    List<CheckIn> checkIns = const [],
  ]) : _habits = [...habits] {
    for (final checkIn in checkIns) {
      _checkIns[_key(checkIn.habitId, checkIn.date)] = checkIn;
    }
  }

  final List<Habit> _habits;
  final Map<String, CheckIn> _checkIns = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  /// When true, [reorderHabits] throws, to exercise failure handling.
  bool failReorder = false;

  void _emit() => _changes.add(null);

  Stream<T> _watch<T>(T Function() snapshot) async* {
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<List<Habit>> watchHabits() => _watch(
    () => [..._habits]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
  );

  @override
  Future<List<Habit>> getHabits() async => [..._habits];

  @override
  Future<Habit> createHabit({
    required String name,
    String? note,
    required int colorValue,
    int targetCount = 1,
    required WeekdaySchedule schedule,
    int? reminderMinutes,
  }) async {
    final now = DateTime(2026, 12, 14);
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      note: note,
      colorValue: colorValue,
      targetCount: targetCount,
      schedule: schedule,
      reminderMinutes: reminderMinutes,
      sortOrder: _habits.length,
      createdAt: now,
      updatedAt: now,
    );
    _habits.add(habit);
    _emit();
    return habit;
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index >= 0) _habits[index] = habit;
    _emit();
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    _checkIns.removeWhere((_, c) => c.habitId == habitId);
    _emit();
  }

  @override
  Future<void> reorderHabits(List<String> orderedIds) async {
    if (failReorder) throw StateError('reorder failed');
    for (var i = 0; i < orderedIds.length; i++) {
      final index = _habits.indexWhere((h) => h.id == orderedIds[i]);
      if (index >= 0) {
        _habits[index] = _habits[index].copyWith(sortOrder: i);
      }
    }
    _emit();
  }

  String _key(String habitId, LocalDate date) => '$habitId|$date';

  @override
  Future<CheckIn> incrementCheckIn(String habitId, LocalDate date) async {
    final key = _key(habitId, date);
    final existing = _checkIns[key];
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final updated = existing == null
        ? CheckIn(
            habitId: habitId,
            date: date,
            count: 1,
            targetSnapshot: habit.targetCount,
          )
        : existing.copyWith(count: existing.count + 1);
    _checkIns[key] = updated;
    _emit();
    return updated;
  }

  @override
  Future<CheckIn?> decrementCheckIn(String habitId, LocalDate date) async {
    final key = _key(habitId, date);
    final existing = _checkIns[key];
    if (existing == null) return null;
    if (existing.count <= 1) {
      _checkIns.remove(key);
      _emit();
      return null;
    }
    final updated = existing.copyWith(count: existing.count - 1);
    _checkIns[key] = updated;
    _emit();
    return updated;
  }

  @override
  Stream<List<CheckIn>> watchCheckInsInRange(LocalDate from, LocalDate to) {
    return _watch(
      () => _checkIns.values
          .where((c) => !c.date.isBefore(from) && !c.date.isAfter(to))
          .toList(),
    );
  }

  @override
  Stream<List<CheckIn>> watchCheckInsForHabit(String habitId) {
    return _watch(
      () => _checkIns.values.where((c) => c.habitId == habitId).toList(),
    );
  }

  @override
  Stream<List<CheckIn>> watchAllCheckIns() {
    return _watch(() => _checkIns.values.toList());
  }
}
