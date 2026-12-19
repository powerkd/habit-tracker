import 'package:cupertino_ui/cupertino_ui.dart';
// ReorderableListView lives in Material; only that widget is used,
// styled to match the Cupertino grouped list around it.
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, ReorderableListView;
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/all_habit_tile.dart';

/// The All list in reorder edit mode.
///
/// Cupertino's inset grouped section has no reorder support, so this
/// recreates its look (20pt inset, 10pt rounded group, hairline
/// separators starting under the title) around a
/// [ReorderableListView]. Rows drag by their handle only, like iOS.
class ReorderableAllHabits extends StatelessWidget {
  const ReorderableAllHabits({
    super.key,
    required this.habits,
    required this.onReorder,
  });

  final List<Habit> habits;

  /// Called with the already-adjusted target index (the item has been
  /// removed from [oldIndex] before insertion at [newIndex]).
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    final groupColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final separatorColor = CupertinoColors.separator.resolveFrom(context);
    final hairline = 1.0 / MediaQuery.devicePixelRatioOf(context);

    return Padding(
      // Matches CupertinoListSection.insetGrouped's default margin.
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(AppRadius.group),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: groupColor,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(AppRadius.group),
            ),
          ),
          // ReorderableListView requires MaterialLocalizations; provide
          // it locally instead of app-wide, as nothing else uses it.
          child: Localizations.override(
            context: context,
            delegates: const [GlobalMaterialLocalizations.delegate],
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              padding: EdgeInsets.zero,
              itemCount: habits.length,
              // onReorderItem's newIndex is already adjusted for the
              // item's removal from oldIndex.
              onReorderItem: (oldIndex, newIndex) {
                if (newIndex != oldIndex) onReorder(oldIndex, newIndex);
              },
              proxyDecorator: (child, index, animation) {
                // Lift the dragged row: slight scale-up, opaque
                // background, soft shadow, as iOS does. The lift
                // follows the drag animation value both ways.
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final t = AppMotion.enter.transform(animation.value);
                    return Transform.scale(
                      scale: 1 + 0.02 * t,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: groupColor,
                          borderRadius: BorderRadius.circular(AppRadius.group),
                          boxShadow: [
                            BoxShadow(
                              color: CupertinoColors.black.withValues(
                                alpha: 0.18 * t,
                              ),
                              blurRadius: 16 * t,
                              offset: Offset(0, 6 * t),
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: child,
                );
              },
              itemBuilder: (context, index) {
                final habit = habits[index];
                return Column(
                  key: ValueKey('reorder-${habit.id}'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AllHabitTile(habit: habit, onTap: null, dragIndex: index),
                    if (index < habits.length - 1)
                      Container(
                        // Divider inset matches the grouped section:
                        // 14pt margin + 42pt for the leading dot.
                        margin: const EdgeInsetsDirectional.only(start: 56),
                        height: hairline,
                        color: separatorColor,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
