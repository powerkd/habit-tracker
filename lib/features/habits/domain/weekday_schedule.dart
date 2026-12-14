import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// Which weekdays a habit is scheduled on, stored as a bitmask:
/// Monday = bit 0 .. Sunday = bit 6.
class WeekdaySchedule {
  const WeekdaySchedule(this.mask)
    : assert(mask >= 0 && mask <= 0x7F, 'mask must fit in 7 bits');

  factory WeekdaySchedule.fromWeekdays(Set<int> weekdays) {
    var mask = 0;
    for (final weekday in weekdays) {
      if (weekday < DateTime.monday || weekday > DateTime.sunday) {
        throw ArgumentError.value(weekday, 'weekday', 'must be 1..7');
      }
      mask |= 1 << (weekday - 1);
    }
    return WeekdaySchedule(mask);
  }

  static const WeekdaySchedule everyDay = WeekdaySchedule(0x7F);

  final int mask;

  bool get isEmpty => mask == 0;

  /// Weekdays in this schedule, Monday = 1 .. Sunday = 7.
  Set<int> get weekdays => {
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
      if (includes(weekday)) weekday,
  };

  bool includes(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) return false;
    return mask & (1 << (weekday - 1)) != 0;
  }

  bool isScheduledOn(LocalDate date) => includes(date.weekday);

  WeekdaySchedule toggle(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError.value(weekday, 'weekday', 'must be 1..7');
    }
    return WeekdaySchedule(mask ^ (1 << (weekday - 1)));
  }

  @override
  bool operator ==(Object other) =>
      other is WeekdaySchedule && other.mask == mask;

  @override
  int get hashCode => mask.hashCode;

  @override
  String toString() => 'WeekdaySchedule(mask: $mask)';
}
