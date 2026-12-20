/// Lifecycle of a focus session.
enum FocusStatus { running, paused, completed, cancelled }

/// One focus-timer session, optionally linked to a habit.
///
/// Elapsed time is [accumulatedSeconds] plus, while running, the
/// span since [lastResumedAt]. Persisting both means the timer
/// survives minimize-to-tray, app restarts, and sleep: remaining
/// time is always derived from wall-clock timestamps, never from
/// counting ticks.
class FocusSession {
  FocusSession({
    required this.id,
    this.habitId,
    required this.startedAt,
    this.endedAt,
    required this.plannedMinutes,
    this.actualSeconds = 0,
    this.accumulatedSeconds = 0,
    this.lastResumedAt,
    required this.status,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (plannedMinutes < 1 || plannedMinutes > 24 * 60) {
      throw ArgumentError.value(
        plannedMinutes,
        'plannedMinutes',
        'must be 1..1440',
      );
    }
    if (actualSeconds < 0 || accumulatedSeconds < 0) {
      throw ArgumentError('seconds must not be negative');
    }
    if (status == FocusStatus.running && lastResumedAt == null) {
      throw ArgumentError('running session needs lastResumedAt');
    }
  }

  final String id;

  /// Habit checked in automatically on completion, or null for a
  /// free-standing session (e.g. a break).
  final String? habitId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int plannedMinutes;

  /// Final focused seconds once completed/cancelled.
  final int actualSeconds;

  /// Focused seconds banked before the current running span.
  final int accumulatedSeconds;

  /// When the current running span began; null unless running.
  final DateTime? lastResumedAt;
  final FocusStatus status;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive =>
      status == FocusStatus.running || status == FocusStatus.paused;

  int get plannedSeconds => plannedMinutes * 60;

  /// Focused seconds so far, as of [now].
  int elapsedSecondsAt(DateTime now) {
    if (!isActive) return actualSeconds;
    final resumed = lastResumedAt;
    if (status != FocusStatus.running || resumed == null) {
      return accumulatedSeconds;
    }
    final span = now.difference(resumed).inSeconds;
    return accumulatedSeconds + (span < 0 ? 0 : span);
  }

  /// Seconds left, clamped at zero.
  int remainingSecondsAt(DateTime now) {
    final remaining = plannedSeconds - elapsedSecondsAt(now);
    return remaining < 0 ? 0 : remaining;
  }

  bool isDueAt(DateTime now) =>
      status == FocusStatus.running && remainingSecondsAt(now) <= 0;

  /// 0..1 progress for the horizon line.
  double progressAt(DateTime now) =>
      (elapsedSecondsAt(now) / plannedSeconds).clamp(0.0, 1.0);

  FocusSession copyWith({
    String? habitId,
    bool clearHabit = false,
    DateTime? endedAt,
    int? plannedMinutes,
    int? actualSeconds,
    int? accumulatedSeconds,
    DateTime? lastResumedAt,
    bool clearLastResumedAt = false,
    FocusStatus? status,
    String? note,
    bool clearNote = false,
    DateTime? updatedAt,
  }) {
    return FocusSession(
      id: id,
      habitId: clearHabit ? null : (habitId ?? this.habitId),
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      actualSeconds: actualSeconds ?? this.actualSeconds,
      accumulatedSeconds: accumulatedSeconds ?? this.accumulatedSeconds,
      lastResumedAt: clearLastResumedAt
          ? null
          : (lastResumedAt ?? this.lastResumedAt),
      status: status ?? this.status,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FocusSession &&
      other.id == id &&
      other.habitId == habitId &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt &&
      other.plannedMinutes == plannedMinutes &&
      other.actualSeconds == actualSeconds &&
      other.accumulatedSeconds == accumulatedSeconds &&
      other.lastResumedAt == lastResumedAt &&
      other.status == status &&
      other.note == note &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    habitId,
    startedAt,
    endedAt,
    plannedMinutes,
    actualSeconds,
    accumulatedSeconds,
    lastResumedAt,
    status,
    note,
    createdAt,
    updatedAt,
  );
}

/// Formats a remaining duration as `mm:ss` (or `h:mm:ss` past an
/// hour) for the timer and tray tooltip.
String formatFocusRemaining(int totalSeconds) {
  final seconds = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = secs.toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
}
