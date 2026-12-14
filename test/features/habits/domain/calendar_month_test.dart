import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/calendar_month.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

void main() {
  group('CalendarMonth', () {
    test('December 2026 starts on Tuesday with one leading blank', () {
      // 2026-12-01 is a Tuesday; Monday-first grid.
      final month = CalendarMonth(2026, 12);
      expect(month.daysInMonth, 31);
      expect(month.weeks.first.first, isNull);
      expect(month.weeks.first[1], LocalDate(2026, 12, 1));
      expect(month.weeks.last.contains(LocalDate(2026, 12, 31)), isTrue);
      for (final week in month.weeks) {
        expect(week, hasLength(7));
      }
    });

    test('month starting on Monday has no leading blanks', () {
      // 2026-06-01 is a Monday.
      final month = CalendarMonth(2026, 6);
      expect(month.weeks.first.first, LocalDate(2026, 6, 1));
    });

    test('leap February has 29 days, common February 28', () {
      expect(CalendarMonth(2028, 2).daysInMonth, 29);
      expect(CalendarMonth(2026, 2).daysInMonth, 28);
      expect(CalendarMonth(2028, 2).lastDay, LocalDate(2028, 2, 29));
    });

    test('no trailing empty week', () {
      // Feb 2026: starts Sunday (6 blanks) + 28 days = 34 cells,
      // exactly 5 weeks with 1 trailing blank.
      final month = CalendarMonth(2026, 2);
      expect(month.weeks, hasLength(5));
      expect(month.weeks.last.last, isNull);
      expect(month.weeks.last[5], LocalDate(2026, 2, 28));
    });

    test('previous/next wrap across years', () {
      expect(CalendarMonth(2026, 1).previous, CalendarMonth(2025, 12));
      expect(CalendarMonth(2026, 12).next, CalendarMonth(2027, 1));
      expect(CalendarMonth(2026, 12).previous, CalendarMonth(2026, 11));
    });

    test('contains and ordering', () {
      final month = CalendarMonth(2026, 12);
      expect(month.contains(LocalDate(2026, 12, 31)), isTrue);
      expect(month.contains(LocalDate(2027, 1, 1)), isFalse);
      expect(month.isBefore(CalendarMonth(2027, 1)), isTrue);
      expect(month.isAfter(CalendarMonth(2026, 11)), isTrue);
      expect(month.isBefore(month), isFalse);
    });

    test('every day of the month appears exactly once', () {
      for (final month in [
        CalendarMonth(2026, 12),
        CalendarMonth(2028, 2),
        CalendarMonth(2026, 6),
      ]) {
        final days = [
          for (final week in month.weeks)
            for (final date in week)
              if (date != null) date.day,
        ];
        expect(days, [for (var d = 1; d <= month.daysInMonth; d++) d]);
      }
    });
  });
}
