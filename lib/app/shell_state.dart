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

/// One-shot request to open quick capture (global hotkey or tray
/// menu). [wasHidden] tells the shell to hide the window again
/// after capture when it was summoned from the tray.
class QuickCaptureRequest {
  const QuickCaptureRequest({required this.serial, required this.wasHidden});
  final int serial;
  final bool wasHidden;
}

class QuickCaptureRequestController extends Notifier<QuickCaptureRequest?> {
  int _serial = 0;
  @override
  QuickCaptureRequest? build() => null;
  void request({required bool wasHidden}) =>
      state = QuickCaptureRequest(serial: ++_serial, wasHidden: wasHidden);
  void clear() => state = null;
}

final quickCaptureRequestProvider =
    NotifierProvider<QuickCaptureRequestController, QuickCaptureRequest?>(
      QuickCaptureRequestController.new,
    );

/// Whether the window is showing the compact tray mini panel
/// instead of the full shell (Windows only).
class TrayPanelController extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final trayPanelProvider = NotifierProvider<TrayPanelController, bool>(
  TrayPanelController.new,
);
