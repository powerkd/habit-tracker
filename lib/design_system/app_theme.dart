import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

/// Maps domain appearance choices to concrete Cupertino theme values.
/// System fonts are used deliberately (no bundled font), so Traditional
/// Chinese and English render with consistent weights on both platforms.
abstract final class AppTheme {
  static CupertinoThemeData cupertino(AppSettings settings) {
    return CupertinoThemeData(
      brightness: switch (settings.themeMode) {
        AppThemeMode.system => null,
        AppThemeMode.light => Brightness.light,
        AppThemeMode.dark => Brightness.dark,
      },
      primaryColor: accentColor(settings.accentColor),
    );
  }

  static Color accentColor(AccentColor color) {
    return switch (color) {
      AccentColor.blue => CupertinoColors.systemBlue,
      AccentColor.green => CupertinoColors.systemGreen,
      AccentColor.orange => CupertinoColors.systemOrange,
      AccentColor.purple => CupertinoColors.systemPurple,
      AccentColor.pink => CupertinoColors.systemPink,
    };
  }
}
