import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/all_habit_tile.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reorderable_all_habits.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/today_habit_tile.dart';

/// The All list: an inset grouped section normally, or the
/// drag-to-reorder variant while [editing].
class AllHabitsSection extends StatelessWidget {
  const AllHabitsSection({
    super.key,
    required this.habits,
    required this.editing,
    required this.onTapHabit,
    required this.onReorder,
    this.selectedHabitId,
  });

  final List<Habit> habits;
  final bool editing;

  /// Habit shown in the detail pane (two-pane desktop), if any.
  final String? selectedHabitId;
  final void Function(Habit habit) onTapHabit;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    if (editing) {
      return ReorderableAllHabits(habits: habits, onReorder: onReorder);
    }
    return CupertinoListSection.insetGrouped(
      children: [
        for (final habit in habits)
          AllHabitTile(
            habit: habit,
            selected: habit.id == selectedHabitId,
            onTap: () => onTapHabit(habit),
          ),
      ],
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
  });

  final List<HabitDayProgress> progressList;

  /// Habit shown in the detail pane (two-pane desktop), if any.
  final String? selectedHabitId;
  final void Function(String habitId) onIncrement;
  final void Function(String habitId) onDecrement;
  final void Function(Habit habit) onTapHabit;

  @override
  Widget build(BuildContext context) {
    return CupertinoListSection.insetGrouped(
      children: [
        for (final progress in progressList)
          TodayHabitTile(
            progress: progress,
            selected: progress.habit.id == selectedHabitId,
            onIncrement: () => onIncrement(progress.habit.id),
            onDecrement: () => onDecrement(progress.habit.id),
            onTap: () => onTapHabit(progress.habit),
          ),
      ],
    );
  }
}
