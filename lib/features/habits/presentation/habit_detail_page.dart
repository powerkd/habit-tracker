import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/app/shell_state.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_presentation.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habit_calendar.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habit_stats_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Habit detail: header, completion statistics, and a month
/// calendar. Read-only apart from the Edit button — tapping a day
/// shows that day's record, there is no make-up check-in editing.
///
/// Pushed as a page on narrow windows; [embedded] in the right
/// pane of the two-pane desktop layout, where there is no back
/// button and deletion reports through [onDeleted] instead of
/// popping a route.
class HabitDetailPage extends ConsumerStatefulWidget {
  const HabitDetailPage({
    super.key,
    required this.habitId,
    this.embedded = false,
    this.onDeleted,
  });

  final String habitId;
  final bool embedded;
  final VoidCallback? onDeleted;

  @override
  ConsumerState<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends ConsumerState<HabitDetailPage> {
  LocalDate? _selectedDate;
  bool _poppedAfterDelete = false;

  void _openEdit(Habit habit) => showHabitForm(context, habit: habit);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(habitDetailProvider(widget.habitId));
    final month = ref.watch(detailMonthProvider);
    final monthController = ref.read(detailMonthProvider.notifier);

    return detail.when(
      loading: () => const CupertinoPageScaffold(
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (_, _) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          backgroundColor: glassNavBarBackground(context),
          border: null,
          leading: widget.embedded ? null : _backButton(context),
        ),
        child: Center(child: Text(l10n.loadErrorMessage)),
      ),
      data: (state) {
        final habit = state.habit;
        if (habit == null) {
          // Deleted from the edit form: leave instead of showing a
          // stale habit.
          if (!_poppedAfterDelete) {
            _poppedAfterDelete = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (widget.embedded) {
                widget.onDeleted?.call();
              } else {
                Navigator.of(context).pop();
              }
            });
          }
          return const CupertinoPageScaffold(
            child: Center(child: CupertinoActivityIndicator()),
          );
        }

        final selectedDate = _selectedDate ?? state.today;
        final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
        final summary =
            '${scheduleSummary(l10n, habit.schedule)}'
            ' · ${l10n.targetPerDay(habit.targetCount)}'
            '${habit.reminderMinutes == null ? '' : ' · ${formatReminderMinutes(habit.reminderMinutes!)}'}';

        return CupertinoPageScaffold(
          child: CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(habit.name),
                backgroundColor: glassNavBarBackground(context),
                border: null,
                automaticallyImplyLeading: false,
                leading: widget.embedded ? null : _backButton(context),
                trailing: GlassPillButton(
                  key: const ValueKey('habit-detail-edit'),
                  label: l10n.edit,
                  onPressed: () => _openEdit(habit),
                ),
              ),
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  children: [
                    CupertinoListTile(
                      leading: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Color(habit.colorValue),
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        habit.note == null || habit.note!.isEmpty
                            ? summary
                            : habit.note!,
                      ),
                      subtitle: habit.note == null || habit.note!.isEmpty
                          ? null
                          : Text(summary),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GlassPillButton(
                      key: const ValueKey('habit-detail-start-focus'),
                      label: l10n.startFocusForHabit,
                      onPressed: () {
                        ref
                            .read(pendingFocusHabitProvider.notifier)
                            .select(habit.id);
                        ref.read(shellTabRequestProvider.notifier).request(1);
                      },
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: HabitStatsSummary(
                  allTime: state.allTimeStats,
                  last30Days: state.last30DaysStats,
                  color: Color(habit.colorValue),
                  rateDeltaPoints: state.rateDeltaPoints,
                  last7Days: state.last7Days,
                  weekdayDistribution: state.weekdayDistribution,
                ),
              ),
              SliverToBoxAdapter(
                child: HabitCalendar(
                  month: month,
                  today: state.today,
                  selectedDate: selectedDate,
                  habitColor: Color(habit.colorValue),
                  statusOf: state.statusOn,
                  onSelectDate: (date) => setState(() => _selectedDate = date),
                  onPreviousMonth: monthController.previous,
                  onNextMonth: monthController.next,
                  canGoNext: monthController.canGoNext,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    32,
                    4,
                    32,
                    bottomScrollClearance(context),
                  ),
                  child: CrossfadeSlide(
                    child: KeyedSubtree(
                      key: ValueKey('day-detail-$selectedDate'),
                      child: Text(
                        _dayDetailLine(l10n, state, selectedDate),
                        key: const ValueKey('calendar-day-detail'),
                        style: TextStyle(color: secondary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// iOS 26-style glass circle back button.
  Widget _backButton(BuildContext context) {
    return GlassIconButton(
      key: const ValueKey('habit-detail-back'),
      icon: CupertinoIcons.chevron_left,
      semanticLabel: CupertinoLocalizations.of(context).backButtonLabel,
      onPressed: () => Navigator.of(context).pop(),
    );
  }

  String _dayDetailLine(
    AppLocalizations l10n,
    HabitDetailState state,
    LocalDate date,
  ) {
    final dateLabel = DateFormat.yMMMd(l10n.localeName)
        .format(DateTime(date.year, date.month, date.day));
    final status = state.statusOn(date);
    final statusLabel = switch (status) {
      HabitDayStatus.completed => l10n.dayStatusCompleted,
      HabitDayStatus.partial => l10n.dayStatusPartial,
      HabitDayStatus.missed => l10n.dayStatusMissed,
      HabitDayStatus.rest => l10n.dayStatusRest,
      HabitDayStatus.todayPending => l10n.dayStatusTodayPending,
      HabitDayStatus.future => l10n.dayStatusFuture,
      HabitDayStatus.beforeCreation => l10n.dayStatusBeforeCreation,
    };
    final checkIn = state.checkInOn(date);
    if (checkIn == null) {
      // No record that day: still show what the target was (the
      // habit's current target; snapshots only exist with a
      // check-in), for scheduled days where it means something.
      final scheduled =
          status == HabitDayStatus.missed ||
          status == HabitDayStatus.todayPending;
      final target = state.habit?.targetCount;
      if (scheduled && target != null) {
        return '$dateLabel · $statusLabel · '
            '${l10n.dayDetailTarget(target)}';
      }
      return '$dateLabel · $statusLabel';
    }
    return '$dateLabel · $statusLabel · '
        '${checkIn.count} / ${checkIn.targetSnapshot}';
  }
}
