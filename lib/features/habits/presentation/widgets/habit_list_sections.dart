import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/all_habit_tile.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/animated_grouped_section.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reorderable_all_habits.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/today_habit_tile.dart';

/// The All list: an inset grouped section normally, or the
/// drag-to-reorder variant while [editing]. Switching between
/// them crossfades so drag handles do not pop in.
class AllHabitsSection extends StatelessWidget {
  const AllHabitsSection({
    super.key,
    required this.habits,
    required this.editing,
    required this.onTapHabit,
    required this.onReorder,
    this.selectedHabitId,
    this.focusHabitId,
  });

  final List<Habit> habits;
  final bool editing;

  /// Habit shown in the detail pane (two-pane desktop), if any.
  final String? selectedHabitId;

  /// Habit ringed for keyboard navigation, if any.
  final String? focusHabitId;
  final void Function(Habit habit) onTapHabit;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    return CrossfadeSlide(
      child: editing
          ? ReorderableAllHabits(
              key: const ValueKey('all-editing'),
              habits: habits,
              onReorder: onReorder,
            )
          : AnimatedGroupedSection<Habit>(
              key: const ValueKey('all-list'),
              items: habits,
              idOf: (habit) => habit.id,
              itemBuilder: (context, habit) => AllHabitTile(
                habit: habit,
                selected: habit.id == selectedHabitId,
                focusRing: habit.id == focusHabitId,
                onTap: () => onTapHabit(habit),
              ),
            ),
    );
  }
}

/// Today's scheduled habits with check-in controls, in saved order.
class TodayHabitsSection extends StatelessWidget {
  const TodayHabitsSection({
    super.key,
    required this.progressList,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTapHabit,
    this.selectedHabitId,
    this.focusHabitId,
  });

  final List<HabitDayProgress> progressList;

  /// Habit shown in the detail pane (two-pane desktop), if any.
  final String? selectedHabitId;

  /// Habit ringed for keyboard navigation, if any.
  final String? focusHabitId;
  final void Function(String habitId) onIncrement;
  final void Function(String habitId) onDecrement;
  final void Function(Habit habit) onTapHabit;

  @override
  Widget build(BuildContext context) {
    return AnimatedGroupedSection<HabitDayProgress>(
      items: progressList,
      idOf: (progress) => progress.habit.id,
      itemBuilder: (context, progress) => TodayHabitTile(
        progress: progress,
        selected: progress.habit.id == selectedHabitId,
        focusRing: progress.habit.id == focusHabitId,
        onIncrement: () => onIncrement(progress.habit.id),
        onDecrement: () => onDecrement(progress.habit.id),
        onTap: () => onTapHabit(progress.habit),
      ),
    );
  }
}
