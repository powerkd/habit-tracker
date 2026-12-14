import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

void main() {
  test('mask bits are Monday=bit0 .. Sunday=bit6', () {
    final weekdaysOnly = WeekdaySchedule.fromWeekdays({1, 2, 3, 4, 5});
    expect(weekdaysOnly.mask, 0x1F);
    expect(WeekdaySchedule.fromWeekdays({7}).mask, 0x40);
    expect(WeekdaySchedule.everyDay.mask, 0x7F);
    expect(WeekdaySchedule.everyDay.weekdays, {1, 2, 3, 4, 5, 6, 7});
  });

  test('isScheduledOn matches the date weekday', () {
    final monWedFri = WeekdaySchedule.fromWeekdays({1, 3, 5});
    // 2026-12-14 is Monday, 12-15 Tuesday, 12-16 Wednesday.
    expect(monWedFri.isScheduledOn(LocalDate.parse('2026-12-14')), isTrue);
    expect(monWedFri.isScheduledOn(LocalDate.parse('2026-12-15')), isFalse);
    expect(monWedFri.isScheduledOn(LocalDate.parse('2026-12-16')), isTrue);
  });

  test('toggle flips a weekday', () {
    final schedule = WeekdaySchedule.everyDay.toggle(DateTime.sunday);
    expect(schedule.includes(DateTime.sunday), isFalse);
    expect(schedule.toggle(DateTime.sunday), WeekdaySchedule.everyDay);
  });

  test('empty schedule and invalid weekdays', () {
    expect(WeekdaySchedule.fromWeekdays({}).isEmpty, isTrue);
    expect(() => WeekdaySchedule.fromWeekdays({0}), throwsArgumentError);
    expect(() => WeekdaySchedule.fromWeekdays({8}), throwsArgumentError);
  });
}
