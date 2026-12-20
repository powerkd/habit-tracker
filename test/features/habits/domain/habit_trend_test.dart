import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/habit_trend.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

// 2026-12-14 is a Monday; habit created Monday 2026-11-30.
final _today = LocalDate(2026, 12, 14);

Habit _habit({
  WeekdaySchedule schedule = WeekdaySchedule.everyDay,
  int targetCount = 2,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime(2026, 11, 30);
  return Habit(
    id: 'read',
    name: 'Read',
    colorValue: 0xFF007AFF,
    targetCount: targetCount,
    schedule: schedule,
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
  );
}

CheckIn _checkIn(LocalDate date, int count, {int target = 2}) =>
    CheckIn(habitId: 'read', date: date, count: count, targetSnapshot: target);

void main() {
  group('computeLast7Days', () {
    test('fractions clamp, rest and pre-creation days are inactive', () {
      final habit = _habit(
        schedule: const WeekdaySchedule(0x1F), // Mon-Fri
        createdAt: DateTime(2026, 12, 10),
      );
      final days = computeLast7Days(
        habit: habit,
        today: _today,
        checkIns: [
          _checkIn(LocalDate(2026, 12, 11), 1), // Fri, half
          _checkIn(LocalDate(2026, 12, 14), 3), // Mon, over target
        ],
      );
      expect(days, hasLength(7));
      expect(days.first.date, LocalDate(2026, 12, 8));
      // Before creation (Dec 8-9) inactive.
      expect(days[0].scheduled, isFalse);
      expect(days[1].scheduled, isFalse);
      // Thu Dec 10 scheduled, no check-in.
      expect(days[2].scheduled, isTrue);
      expect(days[2].fraction, 0);
      expect(days[3].fraction, 0.5);
      // Weekend rest.
      expect(days[4].scheduled, isFalse);
      expect(days[5].scheduled, isFalse);
      // Over-target clamps to 1.
      expect(days[6].fraction, 1);
    });
  });

  group('computeWeekdayDistribution', () {
    test('per-weekday rates with unfinished today excluded', () {
      final habit = _habit(targetCount: 1);
      final distribution = computeWeekdayDistribution(
        habit: habit,
        today: _today,
        checkIns: [
          // Mondays Nov 30 + Dec 7 completed; today (Mon) pending.
          _checkIn(LocalDate(2026, 11, 30), 1, target: 1),
          _checkIn(LocalDate(2026, 12, 7), 1, target: 1),
          // Tuesdays Dec 1 done, Dec 8 missed.
          _checkIn(LocalDate(2026, 12, 1), 1, target: 1),
        ],
      );
      expect(distribution, hasLength(7));
      final monday = distribution[0];
      expect(monday.weekday, DateTime.monday);
      expect(monday.scheduledDays, 2); // today not counted yet
      expect(monday.rate, 1);
      final tuesday = distribution[1];
      expect(tuesday.scheduledDays, 2);
      expect(tuesday.rate, 0.5);
    });

    test('unscheduled weekday has null rate', () {
      final habit = _habit(schedule: const WeekdaySchedule(0x01));
      final distribution = computeWeekdayDistribution(
        habit: habit,
        today: _today,
        checkIns: const [],
      );
      expect(distribution[1].rate, isNull);
      expect(distribution[1].scheduledDays, 0);
    });
  });

  group('previous 30 days window', () {
    test('windowEnd bounds the comparison window', () {
      final habit = _habit(targetCount: 1, createdAt: DateTime(2026, 10, 1));
      final checkIns = [
        // Previous window (Oct 16 - Nov 14): one completion.
        _checkIn(LocalDate(2026, 10, 20), 1, target: 1),
        // Last-30 window: must not leak into previous.
        _checkIn(LocalDate(2026, 12, 10), 1, target: 1),
      ];
      final previous = computeHabitStats(
        habit: habit,
        checkIns: checkIns,
        today: _today,
        windowStart: _today.addDays(-59),
        windowEnd: _today.addDays(-30),
      );
      expect(previous.scheduledDays, 30);
      expect(previous.completedDays, 1);
      expect(previous.totalCheckIns, 1);
    });
  });
}
