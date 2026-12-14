import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

Habit _habit({
  DateTime? createdAt,
  WeekdaySchedule schedule = WeekdaySchedule.everyDay,
  int targetCount = 1,
}) {
  final created = createdAt ?? DateTime(2026, 12, 7); // Monday
  return Habit(
    id: 'h1',
    name: 'Read',
    colorValue: 0xFF007AFF,
    targetCount: targetCount,
    schedule: schedule,
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
  );
}

CheckIn _checkIn(int day, int count, {int targetSnapshot = 1, int month = 12}) {
  return CheckIn(
    habitId: 'h1',
    date: LocalDate(2026, month, day),
    count: count,
    targetSnapshot: targetSnapshot,
  );
}

// 2026-12-14 is a Monday.
final _today = LocalDate(2026, 12, 14);

void main() {
  group('computeHabitStats', () {
    test('unfinished today is not in the denominator', () {
      // Created Mon 12-07, completed Mon-Wed, missed Thu-Sun,
      // today (Mon 12-14) not yet done.
      final stats = computeHabitStats(
        habit: _habit(),
        checkIns: [_checkIn(7, 1), _checkIn(8, 1), _checkIn(9, 1)],
        today: _today,
      );
      expect(stats.completedDays, 3);
      expect(stats.scheduledDays, 7); // 12-07..12-13, today excluded
      expect(stats.completionRate, closeTo(3 / 7, 0.0001));
      expect(stats.totalCheckIns, 3);
    });

    test('completed today joins numerator and denominator at once', () {
      final stats = computeHabitStats(
        habit: _habit(),
        checkIns: [_checkIn(7, 1), _checkIn(14, 1)],
        today: _today,
      );
      expect(stats.completedDays, 2);
      expect(stats.scheduledDays, 8);
      expect(stats.completionRate, 0.25);
    });

    test('partial day is not completed but counts toward total', () {
      final stats = computeHabitStats(
        habit: _habit(targetCount: 3),
        checkIns: [_checkIn(13, 2, targetSnapshot: 3)],
        today: _today,
      );
      expect(stats.completedDays, 0);
      expect(stats.scheduledDays, 7);
      expect(stats.completionRate, 0);
      expect(stats.totalCheckIns, 2);
    });

    test('target snapshot is respected after target changes', () {
      // Target was 1 when checked in, habit target is now 3.
      final stats = computeHabitStats(
        habit: _habit(targetCount: 3),
        checkIns: [_checkIn(13, 1, targetSnapshot: 1)],
        today: _today,
      );
      expect(stats.completedDays, 1);
    });

    test('rest days are excluded from the rate', () {
      // Mondays only: scheduled 12-07 and 12-14 in window.
      final stats = computeHabitStats(
        habit: _habit(schedule: const WeekdaySchedule(0x01)),
        checkIns: [_checkIn(7, 1), _checkIn(9, 5)],
        today: _today,
      );
      expect(stats.completedDays, 1);
      expect(stats.scheduledDays, 1); // today unfinished, excluded
      expect(stats.completionRate, 1);
      // Rest-day check-ins still count toward the total.
      expect(stats.totalCheckIns, 6);
    });

    test('habit created today, unfinished: rate is null', () {
      final stats = computeHabitStats(
        habit: _habit(createdAt: DateTime(2026, 12, 14, 9)),
        checkIns: const [],
        today: _today,
      );
      expect(stats.scheduledDays, 0);
      expect(stats.completionRate, isNull);
      expect(stats.completedDays, 0);
      expect(stats.totalCheckIns, 0);
    });

    test('habit created today and completed: rate is 100%', () {
      final stats = computeHabitStats(
        habit: _habit(createdAt: DateTime(2026, 12, 14, 9)),
        checkIns: [_checkIn(14, 1)],
        today: _today,
      );
      expect(stats.scheduledDays, 1);
      expect(stats.completionRate, 1);
    });

    test('windowStart limits last-30-days style stats', () {
      final habit = _habit(createdAt: DateTime(2026, 10, 1));
      final stats = computeHabitStats(
        habit: habit,
        checkIns: [
          CheckIn(
            habitId: 'h1',
            date: LocalDate(2026, 10, 2),
            count: 4,
            targetSnapshot: 1,
          ),
          _checkIn(13, 1),
        ],
        today: _today,
        windowStart: _today.addDays(-29), // 2026-11-15
      );
      expect(stats.completedDays, 1);
      expect(stats.totalCheckIns, 1);
      // 11-15..12-13 = 29 scheduled days, today excluded.
      expect(stats.scheduledDays, 29);
    });

    test('check-ins before creation are ignored', () {
      final stats = computeHabitStats(
        habit: _habit(),
        checkIns: [_checkIn(1, 3)],
        today: _today,
      );
      expect(stats.completedDays, 0);
      expect(stats.totalCheckIns, 0);
    });
  });

  group('classifyHabitDay', () {
    final habit = _habit(targetCount: 2);

    HabitDayStatus classify(LocalDate date, [CheckIn? checkIn]) =>
        classifyHabitDay(
          habit: habit,
          date: date,
          today: _today,
          checkIn: checkIn,
        );

    test('classifies each state', () {
      expect(classify(LocalDate(2026, 12, 6)), HabitDayStatus.beforeCreation);
      expect(classify(LocalDate(2026, 12, 15)), HabitDayStatus.future);
      expect(
        classify(LocalDate(2026, 12, 13), _checkIn(13, 2, targetSnapshot: 2)),
        HabitDayStatus.completed,
      );
      expect(
        classify(LocalDate(2026, 12, 13), _checkIn(13, 1, targetSnapshot: 2)),
        HabitDayStatus.partial,
      );
      expect(classify(LocalDate(2026, 12, 13)), HabitDayStatus.missed);
      expect(classify(_today), HabitDayStatus.todayPending);
      expect(
        classify(_today, _checkIn(14, 1, targetSnapshot: 2)),
        HabitDayStatus.partial,
      );
    });

    test('rest day wins over a stray check-in', () {
      final mondays = _habit(schedule: const WeekdaySchedule(0x01));
      expect(
        classifyHabitDay(
          habit: mondays,
          date: LocalDate(2026, 12, 9), // Wednesday
          today: _today,
          checkIn: _checkIn(9, 1),
        ),
        HabitDayStatus.rest,
      );
    });
  });
}
