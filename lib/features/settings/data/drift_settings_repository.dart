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
  static const String hotkeyEnabledKey = 'hotkeyEnabled';
  static const String quickCaptureHotkeyKey = 'quickCaptureHotkey';
  static const String autoBackupEnabledKey = 'autoBackupEnabled';
  static const String autoBackupFrequencyKey = 'autoBackupFrequency';
  static const String autoBackupRetentionKey = 'autoBackupRetention';
  static const String autoBackupDirectoryKey = 'autoBackupDirectory';
  static const String lastAutoBackupAtKey = 'lastAutoBackupAt';
  static const String lastAutoBackupErrorKey = 'lastAutoBackupError';
  static const String syncDismissedKeyKey = 'syncDismissedKey';
  static const String lastImportedBackupAtKey = 'lastImportedBackupAt';
  static const String lastExportAtKey = 'lastExportAt';
  static const String onboardingSeenKey = 'onboardingSeen';
  static const String listPaneWidthKey = 'listPaneWidth';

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
      hotkeyEnabled: values[hotkeyEnabledKey] != 'false',
      quickCaptureHotkey: values[quickCaptureHotkeyKey] ?? 'ctrl+shift+d',
      autoBackupEnabled: values[autoBackupEnabledKey] == 'true',
      autoBackupFrequency: _enumByName(
        AutoBackupFrequency.values,
        values[autoBackupFrequencyKey],
        AutoBackupFrequency.daily,
      ),
      autoBackupRetention:
          int.tryParse(values[autoBackupRetentionKey] ?? '') ?? 7,
      autoBackupDirectory: values[autoBackupDirectoryKey],
      lastAutoBackupAt: int.tryParse(values[lastAutoBackupAtKey] ?? ''),
      lastAutoBackupError: values[lastAutoBackupErrorKey],
      syncDismissedKey: values[syncDismissedKeyKey],
      lastImportedBackupAt: int.tryParse(values[lastImportedBackupAtKey] ?? ''),
      lastExportAt: int.tryParse(values[lastExportAtKey] ?? ''),
      onboardingSeen: values[onboardingSeenKey] == 'true',
      listPaneWidth: (double.tryParse(values[listPaneWidthKey] ?? '') ?? 340)
          .clamp(280, 520)
          .toDouble(),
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
      await _put(hotkeyEnabledKey, settings.hotkeyEnabled.toString());
      await _put(quickCaptureHotkeyKey, settings.quickCaptureHotkey);
      await _put(autoBackupEnabledKey, settings.autoBackupEnabled.toString());
      await _put(autoBackupFrequencyKey, settings.autoBackupFrequency.name);
      await _put(
        autoBackupRetentionKey,
        settings.autoBackupRetention.toString(),
      );
      await _putOrDelete(autoBackupDirectoryKey, settings.autoBackupDirectory);
      await _putOrDelete(
        lastAutoBackupAtKey,
        settings.lastAutoBackupAt?.toString(),
      );
      await _putOrDelete(lastAutoBackupErrorKey, settings.lastAutoBackupError);
      await _putOrDelete(syncDismissedKeyKey, settings.syncDismissedKey);
      await _putOrDelete(
        lastImportedBackupAtKey,
        settings.lastImportedBackupAt?.toString(),
      );
      await _putOrDelete(lastExportAtKey, settings.lastExportAt?.toString());
      await _put(onboardingSeenKey, settings.onboardingSeen.toString());
      await _put(listPaneWidthKey, settings.listPaneWidth.toString());
    });
  }

  Future<void> _putOrDelete(String key, String? value) async {
    if (value == null) {
      await (_database.delete(
        _database.settings,
      )..where((row) => row.key.equals(key))).go();
    } else {
      await _put(key, value);
    }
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
