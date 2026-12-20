import 'package:habit_tracker/features/habits/domain/local_date.dart';

enum TodoPriority { low, normal, high }

/// A one-off task for a specific day, distinct from a repeating
/// habit. Incomplete todos carry over: anything due today or
/// earlier (overdue) shows in today's list until done or deleted.
class Todo {
  Todo({
    required this.id,
    required this.title,
    this.note,
    required this.dueDate,
    this.dueMinutes,
    this.priority = TodoPriority.normal,
    this.completedAt,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    final due = dueMinutes;
    if (due != null && (due < 0 || due > 1439)) {
      throw ArgumentError.value(due, 'dueMinutes', 'must be 0..1439');
    }
  }

  final String id;
  final String title;
  final String? note;
  final LocalDate dueDate;

  /// Optional time of day, minutes after local midnight.
  final int? dueMinutes;
  final TodoPriority priority;
  final DateTime? completedAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCompleted => completedAt != null;

  /// Visible in [today]'s list: due today/overdue and open, or
  /// completed today (kept visible as the day's record).
  bool isVisibleOn(LocalDate today) {
    if (isCompleted) {
      return LocalDate.fromDateTime(completedAt!) == today;
    }
    return !dueDate.isAfter(today);
  }

  bool isOverdueOn(LocalDate today) => !isCompleted && dueDate.isBefore(today);

  Todo copyWith({
    String? title,
    String? note,
    bool clearNote = false,
    LocalDate? dueDate,
    int? dueMinutes,
    bool clearDueMinutes = false,
    TodoPriority? priority,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? sortOrder,
    DateTime? updatedAt,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      note: clearNote ? null : (note ?? this.note),
      dueDate: dueDate ?? this.dueDate,
      dueMinutes: clearDueMinutes ? null : (dueMinutes ?? this.dueMinutes),
      priority: priority ?? this.priority,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Todo &&
      other.id == id &&
      other.title == title &&
      other.note == note &&
      other.dueDate == dueDate &&
      other.dueMinutes == dueMinutes &&
      other.priority == priority &&
      other.completedAt == completedAt &&
      other.sortOrder == sortOrder &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    note,
    dueDate,
    dueMinutes,
    priority,
    completedAt,
    sortOrder,
    createdAt,
    updatedAt,
  );
}
