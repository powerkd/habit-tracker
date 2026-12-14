import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

void main() {
  CheckIn make({int count = 1, int target = 3}) => CheckIn(
    habitId: 'h1',
    date: LocalDate(2026, 12, 14),
    count: count,
    targetSnapshot: target,
  );

  test('completion is judged against the target snapshot', () {
    expect(make(count: 2).isComplete, isFalse);
    expect(make(count: 2).remaining, 1);
    expect(make(count: 3).isComplete, isTrue);
    expect(make(count: 5).isComplete, isTrue);
    expect(make(count: 5).remaining, 0);
  });

  test('rejects non-positive count or target', () {
    expect(() => make(count: 0), throwsArgumentError);
    expect(() => make(target: 0), throwsArgumentError);
  });
}
