import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';

final countdownRepositoryProvider = Provider<DriftCountdownRepository>((ref) {
  return DriftCountdownRepository(ref.watch(appDatabaseProvider));
});

final countdownsProvider = StreamProvider<List<Countdown>>((ref) {
  return ref.watch(countdownRepositoryProvider).watchCountdowns();
});

/// Active countdowns sorted by soonest occurrence, for the Today
/// strip and the focus page.
final upcomingCountdownsProvider = Provider<AsyncValue<List<Countdown>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(countdownsProvider).whenData((countdowns) {
    final active = countdowns.where((c) => !c.isArchived).toList();
    active.sort((a, b) => a.daysUntil(today).compareTo(b.daysUntil(today)));
    return active;
  });
});

class CountdownActions {
  CountdownActions(this._repository);

  final DriftCountdownRepository _repository;

  Future<Countdown> create({
    required String title,
    required DateTime targetAt,
    bool allDay = true,
    CountdownRepeat repeat = CountdownRepeat.none,
    required int colorValue,
    String? note,
  }) => _repository.createCountdown(
    title: title,
    targetAt: targetAt,
    allDay: allDay,
    repeat: repeat,
    colorValue: colorValue,
    note: note,
  );

  Future<void> update(Countdown countdown) =>
      _repository.updateCountdown(countdown);

  Future<void> setArchived(Countdown countdown, bool archived) =>
      _repository.updateCountdown(
        archived
            ? countdown.copyWith(archivedAt: DateTime.now().toUtc())
            : countdown.copyWith(clearArchivedAt: true),
      );

  Future<void> delete(String countdownId) =>
      _repository.deleteCountdown(countdownId);
}

final countdownActionsProvider = Provider<CountdownActions>((ref) {
  return CountdownActions(ref.watch(countdownRepositoryProvider));
});
