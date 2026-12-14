import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// A calendar month laid out as Monday-first weeks, for the habit
/// detail calendar. Pure value object; rendering lives in the
/// presentation layer.
class CalendarMonth {
  const CalendarMonth(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'month must be 1..12');

  factory CalendarMonth.of(LocalDate date) =>
      CalendarMonth(date.year, date.month);

  final int year;
  final int month;

  LocalDate get firstDay => LocalDate(year, month, 1);

  /// Number of days in this month (leap-year aware).
  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  LocalDate get lastDay => LocalDate(year, month, daysInMonth);

  CalendarMonth get previous =>
      month == 1 ? CalendarMonth(year - 1, 12) : CalendarMonth(year, month - 1);

  CalendarMonth get next =>
      month == 12 ? CalendarMonth(year + 1, 1) : CalendarMonth(year, month + 1);

  bool contains(LocalDate date) => date.year == year && date.month == month;

  bool isBefore(CalendarMonth other) =>
      year != other.year ? year < other.year : month < other.month;

  bool isAfter(CalendarMonth other) =>
      year != other.year ? year > other.year : month > other.month;

  /// Weeks of 7 cells (Monday first). Cells outside this month are
  /// null; the grid always has whole weeks and no trailing empty week.
  List<List<LocalDate?>> get weeks {
    // Monday = 1, so this many blank cells precede the 1st.
    final leadingBlanks = firstDay.weekday - 1;
    final cellCount = leadingBlanks + daysInMonth;
    final weekCount = (cellCount + 6) ~/ 7;
    return [
      for (var week = 0; week < weekCount; week++)
        [
          for (var weekday = 0; weekday < 7; weekday++)
            _dateAtCell(week * 7 + weekday - leadingBlanks),
        ],
    ];
  }

  LocalDate? _dateAtCell(int dayIndex) {
    if (dayIndex < 0 || dayIndex >= daysInMonth) return null;
    return LocalDate(year, month, dayIndex + 1);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => 'CalendarMonth($year-$month)';
}
