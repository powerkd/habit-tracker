import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_page.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Right pane of the two-pane desktop habits view: the selected
/// habit's detail (same widget as the pushed page, embedded), or
/// a quiet placeholder before anything is selected.
class HabitDetailPane extends StatelessWidget {
  const HabitDetailPane({
    super.key,
    required this.habitId,
    required this.onDeleted,
  });

  /// Selected habit, or null for the placeholder.
  final String? habitId;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    // Selection changes crossfade with a slight slide instead of
    // swapping the pane contents instantly.
    return CrossfadeSlide(
      duration: AppMotion.gentle,
      child: KeyedSubtree(
        key: ValueKey('detail-pane-${habitId ?? 'none'}'),
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final habitId = this.habitId;
    if (habitId == null) {
      final l10n = AppLocalizations.of(context);
      final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
      return CupertinoPageScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.check_mark_circled,
                  size: 44,
                  color: secondary,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.selectHabitTitle,
                  key: const ValueKey('detail-pane-placeholder'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.selectHabitMessage,
                  style: TextStyle(color: secondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }
    // Keyed by habit so calendar month / selected day reset when
    // the selection changes, like a fresh page visit.
    return HabitDetailPage(
      habitId: habitId,
      embedded: true,
      onDeleted: onDeleted,
    );
  }
}
