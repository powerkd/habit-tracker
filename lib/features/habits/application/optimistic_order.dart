import 'package:habit_tracker/features/habits/domain/habit.dart';

/// Optimistic display order while a reorder save is in flight (and
/// until the habits stream catches up), so dragging never flickers
/// back to the stored order.
///
/// Cleared on save failure, or once the stored order matches — after
/// that, external changes (e.g. a backup restore) must not be masked
/// by a stale override.
class OptimisticOrder {
  List<String>? _ids;

  bool get isActive => _ids != null;

  void set(List<String> orderedIds) => _ids = orderedIds;

  void clear() => _ids = null;

  /// Applies the override on top of the stored [habits]. Habits
  /// missing from the override (added since) keep their stored
  /// relative position at the end; deleted habits drop out.
  List<Habit> apply(List<Habit> habits) {
    final ids = _ids;
    if (ids == null) return habits;
    final byId = {for (final habit in habits) habit.id: habit};
    return [for (final id in ids) ?byId.remove(id), ...byId.values];
  }

  /// Whether the stored order now equals the override.
  bool matches(List<Habit> habits) {
    final ids = _ids;
    if (ids == null || ids.length != habits.length) return false;
    for (var i = 0; i < ids.length; i++) {
      if (ids[i] != habits[i].id) return false;
    }
    return true;
  }
}
