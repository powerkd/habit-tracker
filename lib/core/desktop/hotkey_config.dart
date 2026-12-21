/// A configurable global hotkey, stored as a compact string such as
/// `ctrl+shift+d`. Pure logic (parsing, validation, Win32 virtual-key
/// mapping) so it can be unit-tested without the platform channel.
///
/// Modifier bits match the Win32 `MOD_*` constants used by
/// RegisterHotKey: alt=1, ctrl=2, shift=4, win=8.
class HotkeyConfig {
  const HotkeyConfig({required this.modifiers, required this.key});

  static const int modAlt = 0x0001;
  static const int modControl = 0x0002;
  static const int modShift = 0x0004;
  static const int modWin = 0x0008;

  static const HotkeyConfig defaultConfig = HotkeyConfig(
    modifiers: modControl | modShift,
    key: 'd',
  );

  /// Bitmask of [modAlt]/[modControl]/[modShift]/[modWin].
  final int modifiers;

  /// Lowercase key name: a letter `a`–`z`, a digit `0`–`9`, or
  /// `space`.
  final String key;

  bool get hasControl => modifiers & modControl != 0;
  bool get hasShift => modifiers & modShift != 0;
  bool get hasAlt => modifiers & modAlt != 0;
  bool get hasWin => modifiers & modWin != 0;

  /// A global hotkey must carry at least one of Ctrl/Alt/Win —
  /// a bare key or Shift+key would swallow normal typing system-wide.
  bool get isValid =>
      (hasControl || hasAlt || hasWin) && virtualKeyCode != null;

  /// Win32 virtual-key code, or null for an unsupported key name.
  int? get virtualKeyCode {
    if (key == 'space') return 0x20;
    if (key.length != 1) return null;
    final code = key.codeUnitAt(0);
    if (code >= 0x61 && code <= 0x7A) return code - 0x20; // a-z -> VK_A-Z
    if (code >= 0x30 && code <= 0x39) return code; // 0-9 -> VK_0-9
    return null;
  }

  /// Human-readable label, e.g. `Ctrl+Shift+D`.
  String get label {
    final parts = <String>[
      if (hasControl) 'Ctrl',
      if (hasAlt) 'Alt',
      if (hasShift) 'Shift',
      if (hasWin) 'Win',
      key == 'space' ? 'Space' : key.toUpperCase(),
    ];
    return parts.join('+');
  }

  /// Compact storage form, e.g. `ctrl+shift+d`.
  String encode() {
    final parts = <String>[
      if (hasControl) 'ctrl',
      if (hasAlt) 'alt',
      if (hasShift) 'shift',
      if (hasWin) 'win',
      key,
    ];
    return parts.join('+');
  }

  /// Parses [encode] output. Returns null for anything malformed or
  /// invalid, so a corrupt setting falls back to the default.
  static HotkeyConfig? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.toLowerCase().split('+').map((p) => p.trim()).toList();
    if (parts.length < 2) return null;
    var modifiers = 0;
    for (final part in parts.sublist(0, parts.length - 1)) {
      switch (part) {
        case 'ctrl' || 'control':
          modifiers |= modControl;
        case 'alt':
          modifiers |= modAlt;
        case 'shift':
          modifiers |= modShift;
        case 'win' || 'meta' || 'super':
          modifiers |= modWin;
        default:
          return null;
      }
    }
    final config = HotkeyConfig(modifiers: modifiers, key: parts.last);
    return config.isValid ? config : null;
  }

  static HotkeyConfig parseOrDefault(String? raw) =>
      tryParse(raw) ?? defaultConfig;

  @override
  bool operator ==(Object other) =>
      other is HotkeyConfig && other.modifiers == modifiers && other.key == key;

  @override
  int get hashCode => Object.hash(modifiers, key);

  @override
  String toString() => 'HotkeyConfig(${encode()})';
}

/// Registration outcome reported back to Settings so a conflict
/// (another app already owns the combination) is visible instead of
/// silently doing nothing.
enum HotkeyStatus { disabled, registered, conflict, unavailable }
