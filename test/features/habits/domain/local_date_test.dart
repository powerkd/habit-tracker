import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

void main() {
  group('LocalDate.parse', () {
    test('parses YYYY-MM-DD and round-trips', () {
      final date = LocalDate.parse('2026-12-14');
      expect(date.year, 2026);
      expect(date.month, 12);
      expect(date.day, 14);
      expect(date.toString(), '2026-12-14');
    });

    test('rejects malformed strings', () {
      for (final bad in ['2026/12/14', '2026-2-4', 'x', '20261214', '']) {
        expect(() => LocalDate.parse(bad), throwsFormatException);
      }
    });

    test('rejects impossible dates', () {
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('2026-13-01'), throwsFormatException);
      expect(() => LocalDate.parse('2025-02-29'), throwsFormatException);
      expect(LocalDate.parse('2024-02-29').day, 29);
    });
  });

  test('weekday uses Monday=1 .. Sunday=7', () {
    // 2026-12-14 is a Monday.
    expect(LocalDate.parse('2026-12-14').weekday, DateTime.monday);
    expect(LocalDate.parse('2026-12-20').weekday, DateTime.sunday);
  });

  test('addDays crosses month and year boundaries', () {
    expect(
      LocalDate.parse('2026-12-31').addDays(1),
      LocalDate.parse('2027-01-01'),
    );
    expect(
      LocalDate.parse('2026-03-01').addDays(-1),
      LocalDate.parse('2026-02-28'),
    );
  });

  test('ordering and equality', () {
    final a = LocalDate.parse('2026-12-14');
    final b = LocalDate.parse('2026-12-15');
    expect(a.isBefore(b), isTrue);
    expect(b.isAfter(a), isTrue);
    expect(a, LocalDate(2026, 12, 14));
    expect(a.hashCode, LocalDate(2026, 12, 14).hashCode);
  });

  test('fromDateTime uses local calendar fields', () {
    expect(
      LocalDate.fromDateTime(DateTime(2026, 12, 14, 23, 59)),
      LocalDate(2026, 12, 14),
    );
  });
}
