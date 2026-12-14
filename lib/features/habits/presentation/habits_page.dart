import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_page.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_page.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/all_habit_tile.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habits_empty_state.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/today_habit_tile.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

enum _HabitsSegment { today, all }

/// Habits tab: today's scheduled habits with check-in, and an All
/// list of every habit. Tapping a row opens the habit detail page
/// (statistics + calendar); editing lives behind its Edit button.
class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});

  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage>
    with WidgetsBindingObserver {
  _HabitsSegment _segment = _HabitsSegment.today;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pick up a new day when returning to the app after midnight.
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
    }
  }

  void _openDetail(Habit habit) {
    unawaited(
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => HabitDetailPage(habitId: habit.id),
        ),
      ),
    );
  }

  void _openForm([Habit? habit]) {
    unawaited(
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => HabitFormPage(habit: habit),
        ),
      ),
    );
  }

  bool _openingPendingDetail = false;

  void _consumePendingDetail(String? habitId) {
    if (habitId == null || _openingPendingDetail) return;
    _openingPendingDetail = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openingPendingDetail = false;
      if (!mounted) return;
      ref.read(pendingHabitDetailProvider.notifier).clear();
      unawaited(
        Navigator.of(context).push(
          CupertinoPageRoute<void>(
            builder: (_) => HabitDetailPage(habitId: habitId),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // A tapped reminder notification asks for a habit's detail page.
    ref.listen(pendingHabitDetailProvider, (_, habitId) {
      _consumePendingDetail(habitId);
    });
    final pending = ref.read(pendingHabitDetailProvider);
    if (pending != null) _consumePendingDetail(pending);

    final l10n = AppLocalizations.of(context);
    final habits = ref.watch(habitsProvider);
    final todayHabits = ref.watch(todayHabitsProvider);
    final actions = ref.read(habitActionsProvider);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.habitsTab),
            trailing: CupertinoButton(
              key: const ValueKey('add-habit-button'),
              padding: EdgeInsets.zero,
              onPressed: () => _openForm(),
              child: const Icon(CupertinoIcons.add, size: 28),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: CupertinoSlidingSegmentedControl<_HabitsSegment>(
                groupValue: _segment,
                onValueChanged: (segment) {
                  if (segment != null) setState(() => _segment = segment);
                },
                children: {
                  _HabitsSegment.today: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(l10n.todaySegment),
                  ),
                  _HabitsSegment.all: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(l10n.allSegment),
                  ),
                },
              ),
            ),
          ),
          ..._bodySlivers(context, l10n, habits, todayHabits, actions),
        ],
      ),
    );
  }

  List<Widget> _bodySlivers(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<Habit>> habits,
    AsyncValue<List<HabitDayProgress>> todayHabits,
    HabitActions actions,
  ) {
    return habits.when(
      loading: () => const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ],
      error: (_, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: HabitsEmptyState(
            icon: CupertinoIcons.exclamationmark_circle,
            title: l10n.loadErrorMessage,
            message: '',
          ),
        ),
      ],
      data: (allHabits) {
        if (allHabits.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: HabitsEmptyState(
                icon: CupertinoIcons.check_mark_circled,
                title: l10n.habitsEmptyTitle,
                message: l10n.habitsEmptyMessage,
              ),
            ),
          ];
        }
        if (_segment == _HabitsSegment.all) {
          return [
            SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
                children: [
                  for (final habit in allHabits)
                    AllHabitTile(habit: habit, onTap: () => _openDetail(habit)),
                ],
              ),
            ),
          ];
        }
        return todayHabits.when(
          loading: () => const [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CupertinoActivityIndicator()),
            ),
          ],
          error: (_, _) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: HabitsEmptyState(
                icon: CupertinoIcons.exclamationmark_circle,
                title: l10n.loadErrorMessage,
                message: '',
              ),
            ),
          ],
          data: (progressList) {
            if (progressList.isEmpty) {
              return [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: HabitsEmptyState(
                    icon: CupertinoIcons.moon,
                    title: l10n.todayEmptyTitle,
                    message: l10n.todayEmptyMessage,
                  ),
                ),
              ];
            }
            return [
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  children: [
                    for (final progress in progressList)
                      TodayHabitTile(
                        progress: progress,
                        onIncrement: () =>
                            unawaited(actions.increment(progress.habit.id)),
                        onDecrement: () =>
                            unawaited(actions.decrement(progress.habit.id)),
                        onTap: () => _openDetail(progress.habit),
                      ),
                  ],
                ),
              ),
            ];
          },
        );
      },
    );
  }
}
