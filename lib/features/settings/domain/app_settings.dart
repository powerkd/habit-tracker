/// How the app picks its brightness.
enum AppThemeMode { system, light, dark }

/// User-selectable accent colors. The concrete [Color] values live in
/// the design system; the domain only knows the choices.
enum AccentColor { blue, green, orange, purple, pink }

/// Immutable appearance settings, persisted through the settings
/// repository (key-value table) and loaded before the first frame.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColor = AccentColor.blue,
    this.closeToTray = true,
    this.launchAtStartup = false,
  });

  final AppThemeMode themeMode;
  final AccentColor accentColor;

  /// Windows: closing the window hides it to the system tray
  /// instead of quitting. Ignored on mobile.
  final bool closeToTray;

  /// Windows: start automatically at sign-in. Ignored on mobile.
  final bool launchAtStartup;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AccentColor? accentColor,
    bool? closeToTray,
    bool? launchAtStartup,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      closeToTray: closeToTray ?? this.closeToTray,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.accentColor == accentColor &&
      other.closeToTray == closeToTray &&
      other.launchAtStartup == launchAtStartup;

  @override
  int get hashCode =>
      Object.hash(themeMode, accentColor, closeToTray, launchAtStartup);
}
