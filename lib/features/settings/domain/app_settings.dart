/// How the app picks its brightness.
enum AppThemeMode { system, light, dark }

/// User-selectable accent colors. The concrete [Color] values live in
/// the design system; the domain only knows the choices.
enum AccentColor { blue, green, orange, purple, pink }

/// UI language choice. [system] follows the device locale; the
/// others pin the app to that language regardless of the system.
enum AppLanguage { system, traditionalChinese, english }

/// How often auto backup writes a fresh JSON backup.
enum AutoBackupFrequency { daily, weekly }

/// Settings keys that belong to this device only (folder paths,
/// last-run timestamps). They are excluded from exported backups,
/// and a restore preserves the local values instead of applying
/// another machine's paths.
const Set<String> deviceLocalSettingKeys = {
  'autoBackupDirectory',
  'lastAutoBackupAt',
  'lastAutoBackupError',
  'syncDismissedKey',
  'lastImportedBackupAt',
  'windowBounds',
  'windowMaximized',
  'lastExportAt',
  'onboardingSeen',
  'listPaneWidth',
};

/// Immutable appearance settings, persisted through the settings
/// repository (key-value table) and loaded before the first frame.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColor = AccentColor.blue,
    this.language = AppLanguage.system,
    this.closeToTray = true,
    this.launchAtStartup = false,
    this.hotkeyEnabled = true,
    this.quickCaptureHotkey = 'ctrl+shift+d',
    this.autoBackupEnabled = false,
    this.autoBackupFrequency = AutoBackupFrequency.daily,
    this.autoBackupRetention = 7,
    this.autoBackupDirectory,
    this.lastAutoBackupAt,
    this.lastAutoBackupError,
    this.syncDismissedKey,
    this.lastImportedBackupAt,
    this.lastExportAt,
    this.onboardingSeen = false,
    this.listPaneWidth = 340,
  });

  final AppThemeMode themeMode;
  final AccentColor accentColor;
  final AppLanguage language;

  /// Windows: closing the window hides it to the system tray
  /// instead of quitting. Ignored on mobile.
  final bool closeToTray;

  /// Windows: start automatically at sign-in. Ignored on mobile.
  final bool launchAtStartup;

  /// Windows: register the global quick-capture hotkey.
  final bool hotkeyEnabled;

  /// Encoded hotkey, e.g. `ctrl+shift+d` (see HotkeyConfig).
  final String quickCaptureHotkey;

  /// Periodically write a JSON backup to [autoBackupDirectory].
  final bool autoBackupEnabled;
  final AutoBackupFrequency autoBackupFrequency;

  /// How many auto-backup files to keep (oldest rotated out).
  final int autoBackupRetention;

  /// Device-local folder for auto backup / folder-sync detection.
  /// Never exported in a backup.
  final String? autoBackupDirectory;

  /// Epoch ms of the last successful auto backup (device-local).
  final int? lastAutoBackupAt;

  /// Last auto-backup failure message, cleared on success.
  final String? lastAutoBackupError;

  /// Identity of a folder-sync backup the user dismissed, so the
  /// same file does not prompt again (device-local).
  final String? syncDismissedKey;

  /// `exportedAt` epoch ms of the last backup imported from the
  /// sync folder; only strictly newer files prompt (device-local).
  final int? lastImportedBackupAt;

  /// Epoch ms of the last successful manual backup export on this
  /// device (device-local), shown in Settings → Backup.
  final int? lastExportAt;

  /// Whether the first-launch welcome has been seen/skipped on
  /// this device. Existing users with habits are marked seen at
  /// startup so the welcome never appears for them.
  final bool onboardingSeen;

  /// Width of the habits list pane in the two-pane desktop layout,
  /// adjusted by dragging the divider (device-local).
  final double listPaneWidth;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AccentColor? accentColor,
    AppLanguage? language,
    bool? closeToTray,
    bool? launchAtStartup,
    bool? hotkeyEnabled,
    String? quickCaptureHotkey,
    bool? autoBackupEnabled,
    AutoBackupFrequency? autoBackupFrequency,
    int? autoBackupRetention,
    String? autoBackupDirectory,
    bool clearAutoBackupDirectory = false,
    int? lastAutoBackupAt,
    String? lastAutoBackupError,
    bool clearLastAutoBackupError = false,
    String? syncDismissedKey,
    int? lastImportedBackupAt,
    int? lastExportAt,
    bool? onboardingSeen,
    double? listPaneWidth,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      language: language ?? this.language,
      closeToTray: closeToTray ?? this.closeToTray,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      hotkeyEnabled: hotkeyEnabled ?? this.hotkeyEnabled,
      quickCaptureHotkey: quickCaptureHotkey ?? this.quickCaptureHotkey,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      autoBackupFrequency: autoBackupFrequency ?? this.autoBackupFrequency,
      autoBackupRetention: autoBackupRetention ?? this.autoBackupRetention,
      autoBackupDirectory: clearAutoBackupDirectory
          ? null
          : autoBackupDirectory ?? this.autoBackupDirectory,
      lastAutoBackupAt: lastAutoBackupAt ?? this.lastAutoBackupAt,
      lastAutoBackupError: clearLastAutoBackupError
          ? null
          : lastAutoBackupError ?? this.lastAutoBackupError,
      syncDismissedKey: syncDismissedKey ?? this.syncDismissedKey,
      lastImportedBackupAt: lastImportedBackupAt ?? this.lastImportedBackupAt,
      lastExportAt: lastExportAt ?? this.lastExportAt,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      listPaneWidth: listPaneWidth ?? this.listPaneWidth,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.accentColor == accentColor &&
      other.language == language &&
      other.closeToTray == closeToTray &&
      other.launchAtStartup == launchAtStartup &&
      other.hotkeyEnabled == hotkeyEnabled &&
      other.quickCaptureHotkey == quickCaptureHotkey &&
      other.autoBackupEnabled == autoBackupEnabled &&
      other.autoBackupFrequency == autoBackupFrequency &&
      other.autoBackupRetention == autoBackupRetention &&
      other.autoBackupDirectory == autoBackupDirectory &&
      other.lastAutoBackupAt == lastAutoBackupAt &&
      other.lastAutoBackupError == lastAutoBackupError &&
      other.syncDismissedKey == syncDismissedKey &&
      other.lastImportedBackupAt == lastImportedBackupAt &&
      other.lastExportAt == lastExportAt &&
      other.onboardingSeen == onboardingSeen &&
      other.listPaneWidth == listPaneWidth;

  @override
  int get hashCode => Object.hashAll([
    themeMode,
    accentColor,
    language,
    closeToTray,
    launchAtStartup,
    hotkeyEnabled,
    quickCaptureHotkey,
    autoBackupEnabled,
    autoBackupFrequency,
    autoBackupRetention,
    autoBackupDirectory,
    lastAutoBackupAt,
    lastAutoBackupError,
    syncDismissedKey,
    lastImportedBackupAt,
    lastExportAt,
    onboardingSeen,
    listPaneWidth,
  ]);
}
