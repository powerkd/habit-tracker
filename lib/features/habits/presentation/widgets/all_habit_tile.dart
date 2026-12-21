import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// One habit in the All list: color dot, name, schedule + target
/// + reminder + last-30-days rate summary. Tapping opens the
/// habit detail page, so habits not scheduled today stay
/// reachable. Right-click (desktop) or long-press (mobile) opens
/// a quiet context menu: edit / move to top / delete.
///
/// In reorder edit mode ([dragIndex] non-null) the chevron is replaced
/// by a drag handle and the row no longer navigates, matching the iOS
/// list-editing pattern.
class AllHabitTile extends StatelessWidget {
  const AllHabitTile({
    super.key,
    required this.habit,
    required this.onTap,
    this.dragIndex,
    this.selected = false,
    this.focusRing = false,
    this.last30DayRate,
    this.onEdit,
    this.onDelete,
    this.onMoveToTop,
  });

  final Habit habit;
  final VoidCallback? onTap;

  /// Last-30-days completion rate 0..1; null hides it.
  final double? last30DayRate;

  /// Context-menu actions; the menu only appears when at least
  /// one is provided (never in reorder edit mode).
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveToTop;

  /// Highlighted as the detail pane's habit (two-pane desktop).
  final bool selected;

  /// Keyboard-navigation ring (arrow-key selection on desktop).
  final bool focusRing;

  /// Position in the reorderable list while editing; null otherwise.
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rate = last30DayRate;
    final summary =
        '${scheduleSummary(l10n, habit.schedule)}'
        ' · ${l10n.targetPerDay(habit.targetCount)}'
        '${habit.reminderMinutes == null ? '' : ' · ${formatReminderMinutes(habit.reminderMinutes!)}'}'
        '${rate == null ? '' : ' · ${l10n.allHabitRate30((rate * 100).round())}'}';
    final tile = HoverRegion(
      builder: (context, hovered) => AnimatedRowBackground(
        color: rowBackgroundColor(
          context,
          hovered: hovered,
          selected: selected,
        ),
        focusRing: focusRing,
        child: CupertinoListTile(
          backgroundColor: CupertinoColors.transparent,
          leading: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Color(habit.colorValue),
              shape: BoxShape.circle,
            ),
          ),
          title: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: dragIndex == null
              ? const CupertinoListTileChevron()
              : ReorderableDragStartListener(
                  index: dragIndex!,
                  child: Semantics(
                    label: l10n.reorderAction,
                    child: Padding(
                      // Generous touch target around the handle glyph.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Icon(
                        CupertinoIcons.line_horizontal_3,
                        size: 22,
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                  ),
                ),
          onTap: onTap,
        ),
      ),
    );
    final hasMenu =
        dragIndex == null &&
        (onEdit != null || onDelete != null || onMoveToTop != null);
    if (!hasMenu) return tile;
    return GestureDetector(
      // Desktop right-click and mobile long-press both open the
      // same action sheet; primary tap still opens the detail.
      onSecondaryTapDown: (_) => _showContextMenu(context),
      onLongPress: () => _showContextMenu(context),
      child: tile,
    );
  }

  void _showContextMenu(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (onEdit != null)
            CupertinoActionSheetAction(
              key: ValueKey('habit-menu-edit-${habit.id}'),
              onPressed: () {
                Navigator.of(popupContext).pop();
                onEdit!();
              },
              child: Text(l10n.edit),
            ),
          if (onMoveToTop != null)
            CupertinoActionSheetAction(
              key: ValueKey('habit-menu-top-${habit.id}'),
              onPressed: () {
                Navigator.of(popupContext).pop();
                onMoveToTop!();
              },
              child: Text(l10n.moveToTopLabel),
            ),
          if (onDelete != null)
            CupertinoActionSheetAction(
              key: ValueKey('habit-menu-delete-${habit.id}'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(popupContext).pop();
                onDelete!();
              },
              child: Text(l10n.delete),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(popupContext).pop(),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }
}
