import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// One scheduled habit in the Today list.
///
/// Tap the circle to check in (+1, allowed past the target). Swipe
/// left or long-press the row to remove one check-in (−1). Tapping
/// the row itself opens the habit detail page. Completion is shown calmly:
/// a filled check and secondary text, no celebration.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.progress,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTap,
    this.selected = false,
  });

  final HabitDayProgress progress;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onTap;

  /// Highlighted as the detail pane's habit (two-pane desktop).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final habit = progress.habit;
    final color = Color(habit.colorValue);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    final tile = HoverRegion(
      builder: (context, hovered) => CupertinoListTile(
        backgroundColor: rowBackgroundColor(
          context,
          hovered: hovered,
          selected: selected,
        ),
        leading: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        title: Text(
          habit.name,
          style: progress.isComplete ? TextStyle(color: secondary) : null,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: habit.note == null || habit.note!.isEmpty
            ? null
            : Text(habit.note!, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${progress.count} / ${progress.target}',
              style: TextStyle(color: secondary),
            ),
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: l10n.checkInAction,
              child: HoverRegion(
                builder: (context, hovered) => GestureDetector(
                  key: ValueKey('check-in-${habit.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onIncrement,
                  child: AnimatedScale(
                    scale: hovered ? 1.12 : 1,
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOut,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: progress.isComplete ? color : null,
                        border: Border.all(color: color, width: 2),
                      ),
                      child: progress.isComplete
                          ? const Icon(
                              CupertinoIcons.check_mark,
                              size: 18,
                              color: CupertinoColors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );

    return Dismissible(
      key: ValueKey('today-${habit.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: CupertinoColors.systemGrey.resolveFrom(context),
        child: const Icon(CupertinoIcons.minus, color: CupertinoColors.white),
      ),
      confirmDismiss: (_) async {
        if (progress.count > 0) onDecrement();
        return false; // Row stays; this is an action, not a dismissal.
      },
      child: GestureDetector(
        onLongPress: progress.count > 0 ? onDecrement : null,
        child: tile,
      ),
    );
  }
}
