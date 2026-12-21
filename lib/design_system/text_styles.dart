import 'package:cupertino_ui/cupertino_ui.dart';

/// Text style tokens (Q12): the one place font sizes/weights are
/// chosen, so screens stay consistent and system text scaling
/// (Dynamic Type / Windows text size) applies uniformly — Flutter
/// scales these logical sizes by the platform textScaler.
///
/// Pair with a color via `copyWith(color: ...)`; the tokens carry
/// no color so light/dark resolution stays with the caller.
abstract final class AppTextStyles {
  /// Navigation large title.
  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
  );

  /// Desktop sidebar app name.
  static const TextStyle sidebarTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  /// Empty-state / onboarding title.
  static const TextStyle title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// Section titles, prominent row titles, calendar month.
  static const TextStyle headline = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// Default row/body text.
  static const TextStyle body = TextStyle(fontSize: 17, letterSpacing: -0.2);

  /// Glass pill buttons and other chrome labels.
  static const TextStyle button = TextStyle(fontSize: 16);

  /// Counts, summaries, secondary row text.
  static const TextStyle bodySmall = TextStyle(fontSize: 15);

  /// Hints, explanations, chips.
  static const TextStyle footnote = TextStyle(fontSize: 14);

  /// Secondary labels, weekday headers, legends.
  static const TextStyle secondary = TextStyle(fontSize: 13);

  /// Small annotations under statistics.
  static const TextStyle captionSmall = TextStyle(fontSize: 12);

  /// Tab/sidebar labels and tiny annotations.
  static const TextStyle caption = TextStyle(fontSize: 11);
}
