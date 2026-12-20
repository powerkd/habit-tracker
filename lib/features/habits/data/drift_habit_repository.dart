import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/habit_mappers.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:uuid/uuid.dart';

/// Drift implementation of [HabitRepository].
///
/// [idGenerator] and [clock] are injectable for deterministic tests.
class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository(
    this._database, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _idGenerator = idGenerator ?? (() => const Uuid().v4()),
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final String Function() _idGenerator;
  final DateTime Function() _clock;

  @override
  Stream<List<Habit>> watchHabits() {
    final query = _database.select(_database.habits)
      ..orderBy([
        (row) => OrderingTerm.asc(row.sortOrder),
        (row) => OrderingTerm.asc(row.createdAt),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  @override
  Future<List<Habit>> getHabits() => watchHabits().first;

  @override
  Future<Habit> createHabit({
    required String name,
    String? note,
    required int colorValue,
    int targetCount = 1,
    required WeekdaySchedule schedule,
    int? reminderMinutes,
  }) async {
    final now = _clock().toUtc();
    final habit = Habit(
      id: _idGenerator(),
      name: name.trim(),
      note: note,
      colorValue: colorValue,
      targetCount: targetCount,
      schedule: schedule,
      reminderMinutes: reminderMinutes,
      sortOrder: await _nextSortOrder(),
      createdAt: now,
      updatedAt: now,
    );
    await _database.into(_database.habits).insert(habit.toCompanion());
    return habit;
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final updated = habit.copyWith(
      name: habit.name.trim(),
      updatedAt: _clock().toUtc(),
    );
    await _database.update(_database.habits).replace(updated.toCompanion());
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    // Check-ins are removed by the ON DELETE CASCADE foreign key.
    await (_database.delete(
      _database.habits,
    )..where((row) => row.id.equals(habitId))).go();
  }

  @override
  Future<void> reorderHabits(List<String> orderedIds) async {
    await _database.transaction(() async {
      for (var index = 0; index < orderedIds.length; index++) {
        await (_database.update(_database.habits)
              ..where((row) => row.id.equals(orderedIds[index])))
            .write(HabitsCompanion(sortOrder: Value(index)));
      }
    });
  }

  @override
  Future<CheckIn> incrementCheckIn(String habitId, LocalDate date) async {
    return _database.transaction(() async {
      final habit = await _habitById(habitId);
      final existing = await _checkInRow(habitId, date);
      if (existing == null) {
        final checkIn = CheckIn(
          habitId: habitId,
          date: date,
          count: 1,
          targetSnapshot: habit.targetCount,
        );
        await _database.into(_database.checkIns).insert(checkIn.toCompanion());
        return checkIn;
      }
      final updated = existing.toDomain().copyWith(count: existing.count + 1);
      await _database.update(_database.checkIns).replace(updated.toCompanion());
      return updated;
    });
  }

  @override
  Future<CheckIn?> decrementCheckIn(String habitId, LocalDate date) async {
    return _database.transaction(() async {
      final existing = await _checkInRow(habitId, date);
      if (existing == null) return null;
      if (existing.count <= 1) {
        await (_database.delete(_database.checkIns)..where(
              (row) => row.habitId.equals(habitId) & row.date.equals('$date'),
            ))
            .go();
        return null;
      }
      final updated = existing.toDomain().copyWith(count: existing.count - 1);
      await _database.update(_database.checkIns).replace(updated.toCompanion());
      return updated;
    });
  }

  @override
  Stream<List<CheckIn>> watchCheckInsInRange(LocalDate from, LocalDate to) {
    // YYYY-MM-DD strings sort chronologically, so a text range works.
    final query = _database.select(_database.checkIns)
      ..where((row) => row.date.isBetweenValues('$from', '$to'))
      ..orderBy([(row) => OrderingTerm.asc(row.date)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  @override
  Stream<List<CheckIn>> watchCheckInsForHabit(String habitId) {
    final query = _database.select(_database.checkIns)
      ..where((row) => row.habitId.equals(habitId))
      ..orderBy([(row) => OrderingTerm.asc(row.date)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  @override
  Stream<List<CheckIn>> watchAllCheckIns() {
    final query = _database.select(_database.checkIns)
      ..orderBy([(row) => OrderingTerm.asc(row.date)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<int> _nextSortOrder() async {
    final maxSort = _database.habits.sortOrder.max();
    final query = _database.selectOnly(_database.habits)..addColumns([maxSort]);
    final row = await query.getSingle();
    return (row.read(maxSort) ?? -1) + 1;
  }

  Future<Habit> _habitById(String habitId) async {
    final query = _database.select(_database.habits)
      ..where((row) => row.id.equals(habitId));
    final row = await query.getSingleOrNull();
    if (row == null) {
      throw StateError('Habit not found: $habitId');
    }
    return row.toDomain();
  }

  Future<CheckInRow?> _checkInRow(String habitId, LocalDate date) {
    final query = _database.select(_database.checkIns)
      ..where((row) => row.habitId.equals(habitId) & row.date.equals('$date'));
    return query.getSingleOrNull();
  }
}
