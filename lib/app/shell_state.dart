import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which shell destination is visible (0 = habits, 1 = settings).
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
