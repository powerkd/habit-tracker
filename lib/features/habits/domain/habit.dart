import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

/// A habit the user tracks. Immutable; edits produce a new instance via
/// [copyWith] and are persisted through the habit repository.
class Habit {
  Habit({
    required this.id,
    required this.name,
    this.note,
    required this.colorValue,
    this.targetCount = 1,
    required this.schedule,
    this.reminderMinutes,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (targetCount < 1) {
      throw ArgumentError.value(targetCount, 'targetCount', 'must be >= 1');
    }
    if (schedule.isEmpty) {
      throw ArgumentError.value(
        schedule,
        'schedule',
        'must include at least one weekday',
      );
    }
    final reminder = reminderMinutes;
    if (reminder != null && (reminder < 0 || reminder > 1439)) {
      throw ArgumentError.value(reminder, 'reminderMinutes', 'must be 0..1439');
    }
  }

  final String id;
  final String name;
  final String? note;

  /// ARGB color value; habits are distinguished by color only, no icon.
  final int colorValue;

  /// How many check-ins complete a scheduled day.
  final int targetCount;

  final WeekdaySchedule schedule;

  /// Reminder time as minutes after local midnight, or null for none.
  /// One reminder per habit.
  final int? reminderMinutes;

  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasReminder => reminderMinutes != null;

  Habit copyWith({
    String? name,
    String? note,
    bool clearNote = false,
    int? colorValue,
    int? targetCount,
    WeekdaySchedule? schedule,
    int? reminderMinutes,
    bool clearReminder = false,
    int? sortOrder,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      note: clearNote ? null : (note ?? this.note),
      colorValue: colorValue ?? this.colorValue,
      targetCount: targetCount ?? this.targetCount,
      schedule: schedule ?? this.schedule,
      reminderMinutes: clearReminder
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Habit &&
      other.id == id &&
      other.name == name &&
      other.note == note &&
      other.colorValue == colorValue &&
      other.targetCount == targetCount &&
      other.schedule == schedule &&
      other.reminderMinutes == reminderMinutes &&
      other.sortOrder == sortOrder &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    note,
    colorValue,
    targetCount,
    schedule,
    reminderMinutes,
    sortOrder,
    createdAt,
    updatedAt,
  );
}
