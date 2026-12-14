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
