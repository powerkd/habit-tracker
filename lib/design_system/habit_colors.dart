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
}
