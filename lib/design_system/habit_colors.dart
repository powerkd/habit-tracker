import 'package:cupertino_ui/cupertino_ui.dart';

/// Calm palette habits can be tagged with. Stored on the habit as an
/// ARGB [Color] value (`colorValue`), so this list is presentation-only
/// and can grow without a schema change.
abstract final class HabitColors {
  static const List<Color> palette = [
    CupertinoColors.systemBlue,
    CupertinoColors.systemGreen,
    CupertinoColors.systemTeal,
    CupertinoColors.systemOrange,
    CupertinoColors.systemPink,
    CupertinoColors.systemPurple,
    CupertinoColors.systemIndigo,
    CupertinoColors.systemBrown,
  ];

  static Color get defaultColor => palette.first;

  /// Default color for a new habit: the first palette color no
  /// existing habit uses, so a list of habits does not end up all
  /// one color. When every color is taken, picks the least-used
  /// one (earliest in the palette on ties).
  static Color nextUnusedColor(Iterable<int> usedColorValues) {
    final counts = <int, int>{};
    for (final value in usedColorValues) {
      counts[value] = (counts[value] ?? 0) + 1;
    }
    var best = palette.first;
    var bestCount = counts[best.toARGB32()] ?? 0;
    for (final color in palette.skip(1)) {
      final count = counts[color.toARGB32()] ?? 0;
      if (count < bestCount) {
        best = color;
        bestCount = count;
        if (count == 0) break;
      }
    }
    return best;
  }
}
