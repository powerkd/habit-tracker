import 'package:habit_tracker/features/settings/domain/app_settings.dart';

/// Storage contract for appearance settings.
abstract interface class SettingsRepository {
  /// Stored settings, or defaults when nothing was saved yet.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
