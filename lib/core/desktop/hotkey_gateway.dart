import 'package:flutter/services.dart';
import 'package:habit_tracker/core/desktop/hotkey_config.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart'
    show isWindowsPlatform;

/// Dart side of the Windows RegisterHotKey channel implemented in
/// `windows/runner/flutter_window.cpp`.
///
/// Registering returns false when another application already owns
/// the combination (ERROR_HOTKEY_ALREADY_REGISTERED), which the
/// settings UI surfaces as a conflict. No-op off Windows.
class HotkeyGateway {
  HotkeyGateway({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('daymark/hotkey');

  final MethodChannel _channel;
  void Function()? _onPressed;

  void setHandler(void Function()? handler) {
    _onPressed = handler;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'hotkeyPressed') _onPressed?.call();
      return null;
    });
  }

  /// Registers [config] system-wide. Returns true on success,
  /// false on conflict or unsupported platform.
  Future<bool> register(HotkeyConfig config) async {
    if (!isWindowsPlatform || !config.isValid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('register', {
        'modifiers': config.modifiers,
        'virtualKey': config.virtualKeyCode,
      });
      return result ?? false;
    } on Object {
      return false;
    }
  }

  Future<void> unregister() async {
    if (!isWindowsPlatform) return;
    try {
      await _channel.invokeMethod<void>('unregister');
    } on Object {
      // Best effort; the OS releases the hotkey at exit anyway.
    }
  }
}
