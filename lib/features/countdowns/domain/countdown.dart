import 'package:habit_tracker/features/habits/domain/local_date.dart';

enum CountdownRepeat { none, yearly }

/// An important date Daymark counts down to (exam, ticket sale,
/// trip). Deliberately not a calendar: one target, optional yearly
/// repeat, optional archive.
class Countdown {
  Countdown({
    required this.id,
    required this.title,
    required this.targetAt,
    this.allDay = true,
    this.repeat = CountdownRepeat.none,
    required this.colorValue,
    this.note,
    this.archivedAt,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
  }

  final String id;
  final String title;

  /// Target moment (UTC). For all-day countdowns only the local
  /// calendar date matters.
  final DateTime targetAt;
  final bool allDay;
  final CountdownRepeat repeat;
  final int colorValue;
  final String? note;
  final DateTime? archivedAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isArchived => archivedAt != null;

  /// The occurrence relevant on [today]: for yearly repeats, this
  /// year's date if it is today or later, otherwise next year's.
  /// Feb 29 clamps to Feb 28 in non-leap years.
  LocalDate nextOccurrence(LocalDate today) {
    final target = LocalDate.fromDateTime(targetAt);
    if (repeat == CountdownRepeat.none) return target;
    final thisYear = _clampedDate(today.year, target.month, target.day);
    if (!thisYear.isBefore(today)) return thisYear;
    return _clampedDate(today.year + 1, target.month, target.day);
  }

  /// Whole calendar days from [today] to the next occurrence.
  /// Negative when a one-off date has passed.
  int daysUntil(LocalDate today) {
    final occurrence = nextOccurrence(today);
    final from = DateTime.utc(today.year, today.month, today.day);
    final to = DateTime.utc(occurrence.year, occurrence.month, occurrence.day);
    return to.difference(from).inDays;
  }

  static LocalDate _clampedDate(int year, int month, int day) {
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    return LocalDate(year, month, day > lastDay ? lastDay : day);
  }

  Countdown copyWith({
    String? title,
    DateTime? targetAt,
    bool? allDay,
    CountdownRepeat? repeat,
    int? colorValue,
    String? note,
    bool clearNote = false,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
    int? sortOrder,
    DateTime? updatedAt,
  }) {
    return Countdown(
      id: id,
      title: title ?? this.title,
      targetAt: targetAt ?? this.targetAt,
      allDay: allDay ?? this.allDay,
      repeat: repeat ?? this.repeat,
      colorValue: colorValue ?? this.colorValue,
      note: clearNote ? null : (note ?? this.note),
      archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Countdown &&
      other.id == id &&
      other.title == title &&
      other.targetAt == targetAt &&
      other.allDay == allDay &&
      other.repeat == repeat &&
      other.colorValue == colorValue &&
      other.note == note &&
      other.archivedAt == archivedAt &&
      other.sortOrder == sortOrder &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    targetAt,
    allDay,
    repeat,
    colorValue,
    note,
    archivedAt,
    sortOrder,
    createdAt,
    updatedAt,
  );
}
