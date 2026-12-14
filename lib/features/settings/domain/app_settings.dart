/// How the app picks its brightness.
enum AppThemeMode { system, light, dark }

/// User-selectable accent colors. The concrete [Color] values live in
/// the design system; the domain only knows the choices.
enum AccentColor { blue, green, orange, purple, pink }

/// Immutable appearance settings.
///
/// Persistence is not wired up yet (scaffold stage): the settings
/// controller keeps this in memory. It will move behind a repository
/// in the settings data layer once the data model is designed.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColor = AccentColor.blue,
  });

  final AppThemeMode themeMode;
  final AccentColor accentColor;

  AppSettings copyWith({AppThemeMode? themeMode, AccentColor? accentColor}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.accentColor == accentColor;

  @override
  int get hashCode => Object.hash(themeMode, accentColor);
}
