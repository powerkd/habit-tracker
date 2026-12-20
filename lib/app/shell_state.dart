import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which shell destination is visible (0 = habits, 1 = focus,
/// 2 = review, 3 = settings).
/// Set by the app shell; pages use it to scope global keyboard
/// shortcuts to the visible destination.
class ActiveDestinationController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final activeDestinationProvider =
    NotifierProvider<ActiveDestinationController, int>(
      ActiveDestinationController.new,
    );

/// One-shot request to switch destination (e.g. Today countdown
/// strip or habit detail "Start focus" jumping to the focus tab).
/// The shell consumes and clears it.
class ShellTabRequestController extends Notifier<int?> {
  @override
  int? build() => null;

  void request(int index) => state = index;
  void clear() => state = null;
}

final shellTabRequestProvider =
    NotifierProvider<ShellTabRequestController, int?>(
      ShellTabRequestController.new,
    );
