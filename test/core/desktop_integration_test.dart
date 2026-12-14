import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/desktop/desktop_integration.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

void main() {
  group('trayRemainingLabel', () {
    String label(int remaining) => trayRemainingLabel(
      remaining: remaining,
      allDone: 'All done today',
      remainingText: (count) => '$count remaining today',
    );

    test('shows all-done when nothing remains', () {
      expect(label(0), 'All done today');
    });

    test('shows the remaining count', () {
      expect(label(3), '3 remaining today');
    });
  });

  group('desktop settings defaults', () {
    test('close-to-tray defaults on, autostart defaults off', () {
      const settings = AppSettings();
      expect(settings.closeToTray, isTrue);
      expect(settings.launchAtStartup, isFalse);
    });

    test('copyWith toggles desktop flags independently', () {
      const settings = AppSettings();
      final changed = settings.copyWith(closeToTray: false);
      expect(changed.closeToTray, isFalse);
      expect(changed.launchAtStartup, isFalse);
      expect(changed, isNot(settings));
    });
  });
}
