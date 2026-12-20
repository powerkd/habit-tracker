/// How the app picks its brightness.
enum AppThemeMode { system, light, dark }

/// User-selectable accent colors. The concrete [Color] values live in
/// the design system; the domain only knows the choices.
enum AccentColor { blue, green, orange, purple, pink }

/// UI language choice. [system] follows the device locale; the
/// others pin the app to that language regardless of the system.
enum AppLanguage { system, traditionalChinese, english }

/// Immutable appearance settings, persisted through the settings
/// repository (key-value table) and loaded before the first frame.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColor = AccentColor.blue,
    this.language = AppLanguage.system,
    this.closeToTray = true,
    this.launchAtStartup = false,
  });

  final AppThemeMode themeMode;
  final AccentColor accentColor;
  final AppLanguage language;

  /// Windows: closing the window hides it to the system tray
  /// instead of quitting. Ignored on mobile.
  final bool closeToTray;

  /// Windows: start automatically at sign-in. Ignored on mobile.
  final bool launchAtStartup;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AccentColor? accentColor,
    AppLanguage? language,
    bool? closeToTray,
    bool? launchAtStartup,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      language: language ?? this.language,
      closeToTray: closeToTray ?? this.closeToTray,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.accentColor == accentColor &&
      other.language == language &&
      other.closeToTray == closeToTray &&
      other.launchAtStartup == launchAtStartup;

  @override
  int get hashCode => Object.hash(
    themeMode,
    accentColor,
    language,
    closeToTray,
    launchAtStartup,
  );
}
