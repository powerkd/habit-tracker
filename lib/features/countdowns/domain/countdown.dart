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
    this.reminderDaysBefore,
    this.reminderMinutes,
    this.archivedAt,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    final days = reminderDaysBefore;
    if (days != null && !allowedReminderDaysBefore.contains(days)) {
      throw ArgumentError.value(
        days,
        'reminderDaysBefore',
        'must be one of 0, 1, 3, 7',
      );
    }
    final minutes = reminderMinutes;
    if (minutes != null && (minutes < 0 || minutes > 1439)) {
      throw ArgumentError.value(minutes, 'reminderMinutes', 'must be 0..1439');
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

  /// Advance reminder offset in days (0 = on the day), or null
  /// when the reminder is off. Only 0/1/3/7 are offered.
  final int? reminderDaysBefore;

  /// Reminder time of day, minutes after local midnight.
  /// Defaults to 09:00 when a reminder is enabled without one.
  final int? reminderMinutes;
  final DateTime? archivedAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isArchived => archivedAt != null;

  static const List<int> allowedReminderDaysBefore = [0, 1, 3, 7];

  bool get hasReminder => reminderDaysBefore != null;

  /// Effective reminder time (09:00 default when enabled).
  int get effectiveReminderMinutes => reminderMinutes ?? 9 * 60;

  /// Next reminder moment strictly after [now], or null when the
  /// reminder is off, the countdown is archived, or (one-off) the
  /// reminder moment has already passed — a missed advance
  /// reminder is skipped, never fired late. Yearly repeats roll
  /// to next year's occurrence once this year's moment passes.
  DateTime? nextReminder(DateTime now) {
    final days = reminderDaysBefore;
    if (days == null || isArchived) return null;
    final minutes = effectiveReminderMinutes;
    final today = LocalDate.fromDateTime(now);
    var occurrence = nextOccurrence(today);
    for (var attempt = 0; attempt < 2; attempt++) {
      final day = occurrence.addDays(-days);
      final candidate = DateTime(
        day.year,
        day.month,
        day.day,
        minutes ~/ 60,
        minutes % 60,
      );
      if (candidate.isAfter(now)) return candidate;
      if (repeat != CountdownRepeat.yearly) return null;
      occurrence = _clampedDate(
        occurrence.year + 1,
        occurrence.month,
        occurrence.day,
      );
    }
    return null;
  }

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
    int? reminderDaysBefore,
    int? reminderMinutes,
    bool clearReminder = false,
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
      reminderDaysBefore: clearReminder
          ? null
          : (reminderDaysBefore ?? this.reminderDaysBefore),
      reminderMinutes: clearReminder
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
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
      other.reminderDaysBefore == reminderDaysBefore &&
      other.reminderMinutes == reminderMinutes &&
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
    reminderDaysBefore,
    reminderMinutes,
    archivedAt,
    sortOrder,
    createdAt,
    updatedAt,
  );
}
