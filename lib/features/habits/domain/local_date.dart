/// A calendar date in the user's local timezone, with no time component.
///
/// Stored as a `YYYY-MM-DD` string so check-ins never shift across days
/// because of timezone or daylight-saving conversions.
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.fromDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return LocalDate(local.year, local.month, local.day);
  }

  factory LocalDate.today() => LocalDate.fromDateTime(DateTime.now());

  /// Parses a strict `YYYY-MM-DD` string. Throws [FormatException] for
  /// malformed input or impossible dates such as `2026-02-30`.
  factory LocalDate.parse(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', value);
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    // DateTime normalizes overflow (e.g. Feb 30 -> Mar 2), so verify the
    // components round-trip to reject impossible dates.
    final probe = DateTime.utc(year, month, day);
    if (probe.year != year || probe.month != month || probe.day != day) {
      throw FormatException('Not a real calendar date', value);
    }
    return LocalDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  /// Day of week, Monday = 1 .. Sunday = 7 (same as [DateTime.weekday]).
  int get weekday => DateTime.utc(year, month, day).weekday;

  LocalDate addDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);
    return LocalDate(shifted.year, shifted.month, shifted.day);
  }

  bool isBefore(LocalDate other) => compareTo(other) < 0;

  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
