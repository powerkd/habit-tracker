import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

/// Row <-> domain entity conversions for habits and check-ins.
extension HabitRowMapper on HabitRow {
  Habit toDomain() {
    return Habit(
      id: id,
      name: name,
      note: note,
      colorValue: colorValue,
      targetCount: targetCount,
      schedule: WeekdaySchedule(scheduleMask),
      reminderMinutes: reminderMinutes,
      sortOrder: sortOrder,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
    );
  }
}

extension HabitMapper on Habit {
  HabitsCompanion toCompanion() {
    return HabitsCompanion.insert(
      id: id,
      name: name,
      note: Value(note),
      colorValue: colorValue,
      targetCount: Value(targetCount),
      scheduleMask: schedule.mask,
      reminderMinutes: Value(reminderMinutes),
      sortOrder: sortOrder,
      createdAt: createdAt.toUtc().millisecondsSinceEpoch,
      updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
    );
  }
}

extension CheckInRowMapper on CheckInRow {
  CheckIn toDomain() {
    return CheckIn(
      habitId: habitId,
      date: LocalDate.parse(date),
      count: count,
      targetSnapshot: targetSnapshot,
    );
  }
}

extension CheckInMapper on CheckIn {
  CheckInsCompanion toCompanion() {
    return CheckInsCompanion.insert(
      habitId: habitId,
      date: date.toString(),
      count: count,
      targetSnapshot: targetSnapshot,
    );
  }
}
