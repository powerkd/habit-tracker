import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

void main() {
  Countdown countdown(
    DateTime target, {
    CountdownRepeat repeat = CountdownRepeat.none,
  }) => Countdown(
    id: 'c1',
    title: 'Exam',
    targetAt: target,
    repeat: repeat,
    colorValue: 0xFF007AFF,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
  );

  test('days until one-off date', () {
    final c = countdown(DateTime(2027, 1, 1));
    expect(c.daysUntil(LocalDate(2026, 12, 21)), 11);
    expect(c.daysUntil(LocalDate(2027, 1, 1)), 0);
    expect(c.daysUntil(LocalDate(2027, 1, 3)), -2);
  });

  test('yearly repeat rolls to next year after the date', () {
    final c = countdown(DateTime(2020, 3, 6), repeat: CountdownRepeat.yearly);
    expect(c.nextOccurrence(LocalDate(2026, 12, 21)), LocalDate(2027, 3, 6));
    expect(c.daysUntil(LocalDate(2026, 3, 6)), 0);
    expect(c.nextOccurrence(LocalDate(2026, 3, 7)), LocalDate(2027, 3, 6));
  });

  test('yearly Feb 29 clamps to Feb 28 in non-leap years', () {
    final c = countdown(DateTime(2024, 2, 29), repeat: CountdownRepeat.yearly);
    expect(c.nextOccurrence(LocalDate(2026, 1, 1)), LocalDate(2026, 2, 28));
    expect(c.nextOccurrence(LocalDate(2028, 1, 1)), LocalDate(2028, 2, 29));
  });
}
