import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// Computes the next reminder occurrence for [habit] strictly after
/// [now] (local time), or null when the habit has no reminder.
///
/// Reminders use next-occurrence scheduling rather than OS-level
/// weekly repeats, so completion state can be honored: when today's
/// occurrence is still in the future but today's check-in is already
/// complete, today is skipped and the next scheduled day is used.
/// The application layer refreshes scheduling whenever habits or
/// check-ins change, on app start, and on resume.
DateTime? nextReminderOccurrence(
  Habit habit, {
  required DateTime now,
  CheckIn? todayCheckIn,
}) {
  final reminderMinutes = habit.reminderMinutes;
  if (reminderMinutes == null) return null;
  final today = LocalDate.fromDateTime(now);
  // A habit is scheduled at least one weekday, so an occurrence is
  // always found within the next 8 days (today plus a full week when
  // today is skipped for completion).
  for (var offset = 0; offset <= 7; offset++) {
    final date = today.addDays(offset);
    if (!habit.schedule.isScheduledOn(date)) continue;
    final candidate = DateTime(
      date.year,
      date.month,
      date.day,
      reminderMinutes ~/ 60,
      reminderMinutes % 60,
    );
    if (!candidate.isAfter(now)) continue;
    if (offset == 0 && (todayCheckIn?.isComplete ?? false)) continue;
    return candidate;
  }
  return null;
}

/// Deterministic notification id for a habit: FNV-1a hash of the UUID
/// folded into a positive 31-bit integer (the range both Android and
/// iOS notification ids accept). Stable across launches so refreshes
/// replace rather than duplicate pending notifications.
int reminderNotificationId(String habitId) => notificationIdFor(habitId);

/// Namespaced notification id for todos (`todo:<id>`), so todo,
/// countdown, and habit ids can never collide.
int todoReminderNotificationId(String todoId) =>
    notificationIdFor('todo:$todoId');

/// Namespaced notification id for countdowns.
int countdownReminderNotificationId(String countdownId) =>
    notificationIdFor('countdown:$countdownId');

int notificationIdFor(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final id = hash & 0x7FFFFFFF;
  return id == 0 ? 1 : id;
}
