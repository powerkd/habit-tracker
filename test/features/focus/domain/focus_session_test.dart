import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';

void main() {
  final start = DateTime.utc(2026, 12, 21, 10);
  FocusSession session({
    FocusStatus status = FocusStatus.running,
    int accumulated = 0,
    DateTime? resumed,
  }) => FocusSession(
    id: 's1',
    habitId: 'h1',
    startedAt: start,
    plannedMinutes: 25,
    accumulatedSeconds: accumulated,
    lastResumedAt: status == FocusStatus.running ? (resumed ?? start) : null,
    status: status,
    createdAt: start,
    updatedAt: start,
  );

  test('elapsed derives from wall clock, surviving restart', () {
    final s = session();
    expect(s.elapsedSecondsAt(start.add(const Duration(minutes: 10))), 600);
    expect(s.remainingSecondsAt(start.add(const Duration(minutes: 10))), 900);
    expect(s.progressAt(start.add(const Duration(minutes: 10))), 0.4);
  });

  test('paused session banks accumulated seconds', () {
    final s = session(status: FocusStatus.paused, accumulated: 300);
    expect(s.elapsedSecondsAt(start.add(const Duration(hours: 2))), 300);
    expect(s.isDueAt(start.add(const Duration(hours: 2))), isFalse);
  });

  test('due when remaining hits zero, clamped', () {
    final s = session();
    final later = start.add(const Duration(minutes: 40));
    expect(s.remainingSecondsAt(later), 0);
    expect(s.isDueAt(later), isTrue);
  });

  test('formatFocusRemaining', () {
    expect(formatFocusRemaining(0), '00:00');
    expect(formatFocusRemaining(65), '01:05');
    expect(formatFocusRemaining(3661), '1:01:01');
    expect(formatFocusRemaining(-5), '00:00');
  });

  test('rejects invalid planned minutes', () {
    expect(
      () => FocusSession(
        id: 'x',
        startedAt: start,
        plannedMinutes: 0,
        status: FocusStatus.paused,
        createdAt: start,
        updatedAt: start,
      ),
      throwsArgumentError,
    );
  });
}
