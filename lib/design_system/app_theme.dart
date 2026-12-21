import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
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
      textTheme: CupertinoTextThemeData(
        primaryColor: accentColor(settings.accentColor),
        textStyle: AppTextStyles.body.copyWith(color: CupertinoColors.label),
        actionTextStyle: AppTextStyles.body.copyWith(
          color: accentColor(settings.accentColor),
        ),
        navTitleTextStyle: AppTextStyles.headline.copyWith(
          color: CupertinoColors.label,
        ),
        navLargeTitleTextStyle: AppTextStyles.largeTitle.copyWith(
          color: CupertinoColors.label,
        ),
        tabLabelTextStyle: AppTextStyles.caption.copyWith(
          color: CupertinoColors.secondaryLabel,
        ),
        pickerTextStyle: AppTextStyles.title.copyWith(
          color: CupertinoColors.label,
        ),
      ),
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

  /// Accent color safe to use as *text* (or a small icon) on the
  /// current background. The bright system accents (orange, pink,
  /// green) fall well below 4.5:1 on white, so in light mode they
  /// are darkened until they pass; in dark mode the bright variants
  /// already pass on black and are returned unchanged. Fill colors
  /// (selected pills with white text) use the same darkened value
  /// so the white label passes too.
  static Color accentTextColor(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    if (CupertinoTheme.brightnessOf(context) == Brightness.dark) {
      return accent;
    }
    return readableOnWhite(accent);
  }

  /// [color] darkened in small steps until its contrast against
  /// white reaches 4.5:1 (WCAG AA for normal text). Already-dark
  /// colors are returned unchanged.
  static Color readableOnWhite(Color color) {
    var result = color;
    for (var step = 0; step < 20; step++) {
      if (contrastRatio(result, CupertinoColors.white) >= 4.5) break;
      result = Color.lerp(result, CupertinoColors.black, 0.08)!;
    }
    return result;
  }

  /// WCAG contrast ratio between two opaque colors, 1..21.
  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Foreground (check mark / label) that stays readable on a
  /// filled [background] habit/accent color: dark on bright fills
  /// (orange, teal, pink, green), white on deep ones.
  static Color onFillColor(Color background) {
    return background.computeLuminance() > 0.32
        ? CupertinoColors.black.withValues(alpha: 0.72)
        : CupertinoColors.white;
  }
}
