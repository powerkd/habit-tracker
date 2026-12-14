import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

// 2026-12-14 is a Monday.
Habit _habit({
  WeekdaySchedule schedule = WeekdaySchedule.everyDay,
  int? reminderMinutes = 9 * 60,
  int targetCount = 1,
}) {
  final now = DateTime(2026, 12, 1);
  return Habit(
    id: 'habit-1',
    name: 'Read',
    colorValue: 0xFF007AFF,
    targetCount: targetCount,
    schedule: schedule,
    reminderMinutes: reminderMinutes,
    sortOrder: 0,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('nextReminderOccurrence', () {
    test('today when the time is still ahead', () {
      final next = nextReminderOccurrence(
        _habit(),
        now: DateTime(2026, 12, 14, 8, 30),
      );
      expect(next, DateTime(2026, 12, 14, 9));
    });

    test('tomorrow when today\'s time has passed', () {
      final next = nextReminderOccurrence(
        _habit(),
        now: DateTime(2026, 12, 14, 9, 30),
      );
      expect(next, DateTime(2026, 12, 15, 9));
    });

    test('exactly now counts as passed (strictly after)', () {
      final next = nextReminderOccurrence(
        _habit(),
        now: DateTime(2026, 12, 14, 9),
      );
      expect(next, DateTime(2026, 12, 15, 9));
    });

    test('skips rest days', () {
      // Mondays only; now is Monday after the reminder time.
      final next = nextReminderOccurrence(
        _habit(schedule: const WeekdaySchedule(0x01)),
        now: DateTime(2026, 12, 14, 10),
      );
      expect(next, DateTime(2026, 12, 21, 9));
    });

    test('wraps across the week boundary', () {
      // Sundays only; now is Monday morning.
      final next = nextReminderOccurrence(
        _habit(schedule: const WeekdaySchedule(0x40)),
        now: DateTime(2026, 12, 14, 8),
      );
      expect(next, DateTime(2026, 12, 20, 9));
    });

    test('skips today when already complete', () {
      final next = nextReminderOccurrence(
        _habit(targetCount: 2),
        now: DateTime(2026, 12, 14, 8),
        todayCheckIn: CheckIn(
          habitId: 'habit-1',
          date: LocalDate(2026, 12, 14),
          count: 2,
          targetSnapshot: 2,
        ),
      );
      expect(next, DateTime(2026, 12, 15, 9));
    });

    test('keeps today when partially done', () {
      final next = nextReminderOccurrence(
        _habit(targetCount: 2),
        now: DateTime(2026, 12, 14, 8),
        todayCheckIn: CheckIn(
          habitId: 'habit-1',
          date: LocalDate(2026, 12, 14),
          count: 1,
          targetSnapshot: 2,
        ),
      );
      expect(next, DateTime(2026, 12, 14, 9));
    });

    test('null when reminder is off', () {
      final next = nextReminderOccurrence(
        _habit(reminderMinutes: null),
        now: DateTime(2026, 12, 14, 8),
      );
      expect(next, isNull);
    });
  });

  group('reminderNotificationId', () {
    test('is stable, positive, and 31-bit', () {
      const uuid = '550e8400-e29b-41d4-a716-446655440000';
      final id = reminderNotificationId(uuid);
      expect(id, reminderNotificationId(uuid));
      expect(id, greaterThan(0));
      expect(id, lessThanOrEqualTo(0x7FFFFFFF));
    });

    test('differs across habits', () {
      expect(
        reminderNotificationId('habit-a'),
        isNot(reminderNotificationId('habit-b')),
      );
    });
  });
}
