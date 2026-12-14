import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test('defaults to system theme and blue accent', () {
    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.accentColor, AccentColor.blue);
  });

  test('setThemeMode updates state and keeps accent', () {
    container
        .read(settingsControllerProvider.notifier)
        .setThemeMode(AppThemeMode.dark);

    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.dark);
    expect(settings.accentColor, AccentColor.blue);
  });

  test('setAccentColor updates state and keeps theme mode', () {
    final controller = container.read(settingsControllerProvider.notifier);
    controller.setThemeMode(AppThemeMode.light);
    controller.setAccentColor(AccentColor.green);

    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.light);
    expect(settings.accentColor, AccentColor.green);
  });
}
