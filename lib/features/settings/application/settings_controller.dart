import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

/// Holds the current [AppSettings]. In-memory only for now; see
/// [AppSettings] for the persistence plan.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setThemeMode(AppThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setAccentColor(AccentColor color) {
    state = state.copyWith(accentColor: color);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
