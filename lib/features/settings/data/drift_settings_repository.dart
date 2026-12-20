import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

/// Drift key-value implementation of [SettingsRepository].
///
/// Keys: `themeMode`, `accentColor`, `language`, `closeToTray`,
/// `launchAtStartup`; enum values are stored by name. Unknown or
/// missing values fall back to defaults so old backups stay readable.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._database);

  final AppDatabase _database;

  static const String themeModeKey = 'themeMode';
  static const String accentColorKey = 'accentColor';
  static const String languageKey = 'language';
  static const String closeToTrayKey = 'closeToTray';
  static const String launchAtStartupKey = 'launchAtStartup';

  @override
  Future<AppSettings> load() async {
    final rows = await _database.select(_database.settings).get();
    final values = {for (final row in rows) row.key: row.value};
    return AppSettings(
      themeMode: _enumByName(
        AppThemeMode.values,
        values[themeModeKey],
        AppThemeMode.system,
      ),
      accentColor: _enumByName(
        AccentColor.values,
        values[accentColorKey],
        AccentColor.blue,
      ),
      language: _enumByName(
        AppLanguage.values,
        values[languageKey],
        AppLanguage.system,
      ),
      closeToTray: values[closeToTrayKey] != 'false',
      launchAtStartup: values[launchAtStartupKey] == 'true',
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _database.transaction(() async {
      await _put(themeModeKey, settings.themeMode.name);
      await _put(accentColorKey, settings.accentColor.name);
      await _put(languageKey, settings.language.name);
      await _put(closeToTrayKey, settings.closeToTray.toString());
      await _put(launchAtStartupKey, settings.launchAtStartup.toString());
    });
  }

  Future<void> _put(String key, String value) {
    return _database
        .into(_database.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
