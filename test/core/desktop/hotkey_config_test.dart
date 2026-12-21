import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/desktop/hotkey_config.dart';

void main() {
  group('HotkeyConfig', () {
    test('default is Ctrl+Shift+D', () {
      expect(HotkeyConfig.defaultConfig.label, 'Ctrl+Shift+D');
      expect(HotkeyConfig.defaultConfig.encode(), 'ctrl+shift+d');
      expect(HotkeyConfig.defaultConfig.virtualKeyCode, 0x44);
      expect(HotkeyConfig.defaultConfig.isValid, isTrue);
    });

    test('encode/parse round-trips', () {
      for (final raw in ['ctrl+alt+k', 'alt+shift+9', 'win+space', 'ctrl+1']) {
        final parsed = HotkeyConfig.tryParse(raw);
        expect(parsed, isNotNull, reason: raw);
        expect(parsed!.encode(), raw);
      }
    });

    test('rejects bare keys and shift-only (would swallow typing)', () {
      expect(HotkeyConfig.tryParse('d'), isNull);
      expect(HotkeyConfig.tryParse('shift+d'), isNull);
      expect(HotkeyConfig.tryParse(''), isNull);
      expect(HotkeyConfig.tryParse(null), isNull);
      expect(HotkeyConfig.tryParse('ctrl+banana'), isNull);
      expect(HotkeyConfig.tryParse('ctrl+shift+f5'), isNull);
    });

    test('modifier bits match Win32 MOD_* constants', () {
      final config = HotkeyConfig.tryParse('ctrl+alt+shift+win+a')!;
      expect(config.modifiers, 0x0002 | 0x0001 | 0x0004 | 0x0008);
      expect(config.label, 'Ctrl+Alt+Shift+Win+A');
    });

    test('parseOrDefault falls back on corrupt settings', () {
      expect(
        HotkeyConfig.parseOrDefault('garbage'),
        HotkeyConfig.defaultConfig,
      );
      expect(HotkeyConfig.parseOrDefault(null), HotkeyConfig.defaultConfig);
    });
  });
}
