import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/check_in_button.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// One scheduled habit in the Today list.
///
/// Tap the circle to check in (+1, allowed past the target). To
/// remove one check-in (−1): swipe left or long-press on touch,
/// hover the row for the − button on desktop, or press `-` with
/// the row keyboard-selected. Tapping
/// the row itself opens the habit detail page. Completion is shown
/// calmly: the circle fills, the check draws itself, the title
/// fades to secondary, and the row takes a whisper of the habit
/// color — no celebration.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.progress,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTap,
    this.selected = false,
    this.focusRing = false,
  });

  final HabitDayProgress progress;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onTap;

  /// Highlighted as the detail pane's habit (two-pane desktop).
  final bool selected;

  /// Keyboard-navigation ring (arrow-key selection on desktop).
  final bool focusRing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final habit = progress.habit;
    final color = Color(habit.colorValue);
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    final tile = HoverRegion(
      builder: (context, hovered) => AnimatedRowBackground(
        color: rowBackgroundColor(
          context,
          hovered: hovered,
          selected: selected,
          tint: progress.isComplete ? color : null,
        ),
        focusRing: focusRing,
        child: CupertinoListTile(
          backgroundColor: CupertinoColors.transparent,
          leading: AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.standard),
            curve: AppMotion.standardCurve,
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: progress.isComplete
                  ? color
                  : color.withValues(alpha: 0.55),
              shape: BoxShape.circle,
            ),
          ),
          title: AnimatedDefaultTextStyle(
            duration: AppMotion.duration(context, AppMotion.standard),
            curve: AppMotion.standardCurve,
            // Completed titles fade, but not as far as
            // secondaryLabel: on the habit-color tint that fell
            // below readable contrast (audit M8).
            style: AppTextStyles.body.copyWith(
              color: progress.isComplete
                  ? label.withValues(alpha: 0.72)
                  : label,
            ),
            child: Text(
              habit.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          subtitle: habit.note == null || habit.note!.isEmpty
              ? null
              : Text(habit.note!, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Desktop affordance for −1: fades in on row hover
              // (space reserved once count > 0 so nothing shifts).
              // Touch keeps swipe/long-press; the button is
              // pointer-transparent until hovered.
              if (progress.count > 0) ...[
                IgnorePointer(
                  ignoring: !hovered,
                  child: AnimatedOpacity(
                    opacity: hovered ? 1 : 0,
                    duration: AppMotion.duration(context, AppMotion.fast),
                    child: Semantics(
                      button: true,
                      label: l10n.decrementSemanticLabel(habit.name),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          key: ValueKey('decrement-${habit.id}'),
                          behavior: HitTestBehavior.opaque,
                          onTap: onDecrement,
                          child: SizedBox.square(
                            dimension: 44,
                            child: Center(
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: CupertinoColors.tertiarySystemFill
                                      .resolveFrom(context),
                                ),
                                child: Icon(
                                  CupertinoIcons.minus,
                                  size: 14,
                                  color: secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              RollingNumber(
                value: progress.count,
                suffix: ' / ${progress.target}',
                style: AppTextStyles.bodySmall.copyWith(color: secondary),
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: l10n.checkInSemanticLabel(
                  habit.name,
                  progress.count,
                  progress.target,
                ),
                onTap: onIncrement,
                // Screen-reader users get the -1 action here too;
                // swipe/long-press/hover are not available to them.
                customSemanticsActions: progress.count > 0
                    ? {
                        CustomSemanticsAction(label: l10n.decrementAction):
                            onDecrement,
                      }
                    : null,
                child: CheckInButton(
                  key: ValueKey('check-in-${habit.id}'),
                  color: color,
                  count: progress.count,
                  target: progress.target,
                  onTap: onIncrement,
                ),
              ),
            ],
          ),
          onTap: onTap,
        ),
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
