import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/calendar_month.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_stats.dart';
import 'package:habit_tracker/features/habits/domain/habit_trend.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// All check-ins for one habit, updating live.
final habitCheckInsProvider = StreamProvider.family<List<CheckIn>, String>((
  ref,
  habitId,
) {
  return ref.watch(habitRepositoryProvider).watchCheckInsForHabit(habitId);
});

/// Everything the habit detail page renders, derived from the habit
/// and its check-ins. [habit] is null after the habit is deleted, so
/// the page can pop itself instead of showing stale data.
class HabitDetailState {
  const HabitDetailState({
    required this.habit,
    required this.checkInsByDate,
    required this.allTimeStats,
    required this.last30DaysStats,
    required this.previous30DaysStats,
    required this.last7Days,
    required this.weekdayDistribution,
    required this.today,
  });

  final Habit? habit;
  final Map<LocalDate, CheckIn> checkInsByDate;
  final HabitStats allTimeStats;
  final HabitStats last30DaysStats;

  /// The 30 days before the last-30 window, for the delta.
  final HabitStats previous30DaysStats;
  final List<HabitDayFraction> last7Days;
  final List<WeekdayRate> weekdayDistribution;
  final LocalDate today;

  /// Last-30 rate minus previous-30 rate, in percentage points.
  /// Null when either window has no countable days.
  double? get rateDeltaPoints {
    final current = last30DaysStats.completionRate;
    final previous = previous30DaysStats.completionRate;
    if (current == null || previous == null) return null;
    return (current - previous) * 100;
  }

  CheckIn? checkInOn(LocalDate date) => checkInsByDate[date];

  HabitDayStatus statusOn(LocalDate date) {
    final habit = this.habit;
    if (habit == null) return HabitDayStatus.beforeCreation;
    return classifyHabitDay(
      habit: habit,
      date: date,
      today: today,
      checkIn: checkInsByDate[date],
    );
  }
}

final habitDetailProvider =
    Provider.family<AsyncValue<HabitDetailState>, String>((ref, habitId) {
      final today = ref.watch(todayProvider);
      final habits = ref.watch(habitsProvider);
      final checkIns = ref.watch(habitCheckInsProvider(habitId));
      return habits.when(
        data: (habits) => checkIns.when(
          data: (checkIns) {
            Habit? habit;
            for (final candidate in habits) {
              if (candidate.id == habitId) habit = candidate;
            }
            const empty = HabitStats(
              completedDays: 0,
              scheduledDays: 0,
              totalCheckIns: 0,
            );
            return AsyncValue.data(
              HabitDetailState(
                habit: habit,
                checkInsByDate: {for (final c in checkIns) c.date: c},
                allTimeStats: habit == null
                    ? empty
                    : computeHabitStats(
                        habit: habit,
                        checkIns: checkIns,
                        today: today,
                      ),
                last30DaysStats: habit == null
                    ? empty
                    : computeHabitStats(
                        habit: habit,
                        checkIns: checkIns,
                        today: today,
                        windowStart: today.addDays(-29),
                      ),
                previous30DaysStats: habit == null
                    ? empty
                    : computeHabitStats(
                        habit: habit,
                        checkIns: checkIns,
                        today: today,
                        windowStart: today.addDays(-59),
                        windowEnd: today.addDays(-30),
                      ),
                last7Days: habit == null
                    ? const []
                    : computeLast7Days(
                        habit: habit,
                        checkIns: checkIns,
                        today: today,
                      ),
                weekdayDistribution: habit == null
                    ? const []
                    : computeWeekdayDistribution(
                        habit: habit,
                        checkIns: checkIns,
                        today: today,
                      ),
                today: today,
              ),
            );
          },
          error: AsyncValue.error,
          loading: AsyncValue.loading,
        ),
        error: AsyncValue.error,
        loading: AsyncValue.loading,
      );
    });

/// Month shown by the detail calendar. Starts at the current month
/// and never navigates past it.
class DetailMonthController extends Notifier<CalendarMonth> {
  @override
  CalendarMonth build() => CalendarMonth.of(ref.watch(todayProvider));

  void previous() => state = state.previous;

  void next() {
    final current = CalendarMonth.of(ref.read(todayProvider));
    if (state.isBefore(current)) state = state.next;
  }

  bool get canGoNext =>
      state.isBefore(CalendarMonth.of(ref.read(todayProvider)));
}

// Auto-disposed so each visit to a detail page starts on the
// current month again.
final detailMonthProvider =
    NotifierProvider.autoDispose<DetailMonthController, CalendarMonth>(
      DetailMonthController.new,
    );

/// Habit id from a tapped reminder notification, waiting for the
/// habits tab to open its detail page. Set by the app shell, consumed
/// (and cleared) by the habits page.
class PendingHabitDetailController extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String habitId) => state = habitId;

  void clear() => state = null;
}

final pendingHabitDetailProvider =
    NotifierProvider<PendingHabitDetailController, String?>(
      PendingHabitDetailController.new,
    );

/// "New habit" requests from the app shell's Ctrl+N shortcut,
/// consumed by the habits page which owns the form presentation.
/// A counter so repeated presses each register.
class NewHabitRequestController extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}

final newHabitRequestProvider =
    NotifierProvider<NewHabitRequestController, int>(
      NewHabitRequestController.new,
    );
