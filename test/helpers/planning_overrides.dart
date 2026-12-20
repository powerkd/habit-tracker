import 'package:habit_tracker/features/countdowns/application/countdown_providers.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';

class _IdleFocusTimer extends FocusTimerController {
  @override
  FocusTimerState build() => FocusTimerState(now: DateTime(2026, 12, 14));
}

/// Keeps widget tests off the real database: Drift stream queries
/// leave zero-duration timers pending at dispose, which the test
/// framework treats as a leak. Planning features render empty.
final planningOverrides = [
  focusTimerProvider.overrideWith(_IdleFocusTimer.new),
  recentFocusSessionsProvider.overrideWith((ref) => Stream.value(const [])),
  todosProvider.overrideWith((ref) => Stream.value(const [])),
  countdownsProvider.overrideWith((ref) => Stream.value(const [])),
];
