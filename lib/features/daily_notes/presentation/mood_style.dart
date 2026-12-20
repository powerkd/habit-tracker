import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Horizon/terracotta mood palette: muted ink-brown for low
/// days warming to terracotta and soft gold for bright ones.
/// Deliberately not red/green, so color alone never reads as
/// pass/fail (and labels always accompany the dots).
abstract final class MoodStyle {
  static const Map<Mood, Color> colors = {
    Mood.low: Color(0xFF8A7F72),
    Mood.tired: Color(0xFFB08D6A),
    Mood.calm: Color(0xFFC99A68),
    Mood.focused: Color(0xFF7A8B6F),
    Mood.bright: Color(0xFFE0B36A),
  };

  static Color color(Mood mood) => colors[mood]!;

  /// The terracotta accent shared with the icon's sun.
  static const Color terracotta = Color(0xFFC99A68);

  static String label(AppLocalizations l10n, Mood mood) => switch (mood) {
    Mood.low => l10n.moodLow,
    Mood.tired => l10n.moodTired,
    Mood.calm => l10n.moodCalm,
    Mood.focused => l10n.moodFocused,
    Mood.bright => l10n.moodBright,
  };
}

/// Small mood dot with its label, used in lists and history.
class MoodChip extends StatelessWidget {
  const MoodChip({super.key, required this.mood});

  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: MoodStyle.color(mood),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            MoodStyle.label(l10n, mood),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
      ],
    );
  }
}
