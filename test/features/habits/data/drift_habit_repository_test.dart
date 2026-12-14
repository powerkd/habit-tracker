import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/drift_habit_repository.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

void main() {
  late AppDatabase database;
  late DriftHabitRepository repository;
  var idCounter = 0;
  final fixedNow = DateTime.utc(2026, 12, 14, 9);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    idCounter = 0;
    repository = DriftHabitRepository(
      database,
      idGenerator: () => 'habit-${++idCounter}',
      clock: () => fixedNow,
    );
  });

  tearDown(() => database.close());

  Future<Habit> createHabit({String name = 'Read', int targetCount = 1}) {
    return repository.createHabit(
      name: name,
      colorValue: 0xFF007AFF,
      targetCount: targetCount,
      schedule: WeekdaySchedule.everyDay,
    );
  }

  test('create assigns id, sort order, and timestamps', () async {
    final first = await createHabit(name: 'Read');
    final second = await createHabit(name: 'Run');

    expect(first.id, 'habit-1');
    expect(first.sortOrder, 0);
    expect(second.sortOrder, 1);
    expect(first.createdAt, fixedNow);

    final habits = await repository.getHabits();
    expect(habits.map((h) => h.name), ['Read', 'Run']);
  });

  test('update persists edits and refreshes updatedAt', () async {
    final habit = await createHabit();
    await repository.updateHabit(
      habit.copyWith(name: 'Read books', reminderMinutes: 21 * 60),
    );

    final loaded = (await repository.getHabits()).single;
    expect(loaded.name, 'Read books');
    expect(loaded.reminderMinutes, 1260);
    expect(loaded.createdAt, fixedNow);
  });

  test('reorder rewrites sort order', () async {
    final a = await createHabit(name: 'A');
    final b = await createHabit(name: 'B');
    final c = await createHabit(name: 'C');

    await repository.reorderHabits([c.id, a.id, b.id]);

    final habits = await repository.getHabits();
    expect(habits.map((h) => h.name), ['C', 'A', 'B']);
    expect(habits.map((h) => h.sortOrder), [0, 1, 2]);
  });

  test('increment creates then accumulates a check-in', () async {
    final habit = await createHabit(targetCount: 3);
    final date = LocalDate(2026, 12, 14);

    final first = await repository.incrementCheckIn(habit.id, date);
    expect(first.count, 1);
    expect(first.targetSnapshot, 3);
    expect(first.isComplete, isFalse);

    await repository.incrementCheckIn(habit.id, date);
    final third = await repository.incrementCheckIn(habit.id, date);
    expect(third.count, 3);
    expect(third.isComplete, isTrue);

    final stored = await repository.watchCheckInsForHabit(habit.id).first;
    expect(stored, hasLength(1));
  });

  test('target snapshot survives later target changes', () async {
    final habit = await createHabit(targetCount: 1);
    final date = LocalDate(2026, 12, 14);
    await repository.incrementCheckIn(habit.id, date);

    await repository.updateHabit(habit.copyWith(targetCount: 5));
    final again = await repository.incrementCheckIn(habit.id, date);

    expect(again.count, 2);
    expect(again.targetSnapshot, 1);
    expect(again.isComplete, isTrue);
  });

  test('decrement to zero deletes the row', () async {
    final habit = await createHabit();
    final date = LocalDate(2026, 12, 14);
    await repository.incrementCheckIn(habit.id, date);
    await repository.incrementCheckIn(habit.id, date);

    final afterOne = await repository.decrementCheckIn(habit.id, date);
    expect(afterOne?.count, 1);

    final afterZero = await repository.decrementCheckIn(habit.id, date);
    expect(afterZero, isNull);
    expect(await repository.watchCheckInsForHabit(habit.id).first, isEmpty);

    // Decrementing nothing is a no-op.
    expect(await repository.decrementCheckIn(habit.id, date), isNull);
  });

  test('deleting a habit cascades to its check-ins', () async {
    final habit = await createHabit();
    final other = await createHabit(name: 'Other');
    final date = LocalDate(2026, 12, 14);
    await repository.incrementCheckIn(habit.id, date);
    await repository.incrementCheckIn(other.id, date);

    await repository.deleteHabit(habit.id);

    expect((await repository.getHabits()).map((h) => h.id), [other.id]);
    expect(await repository.watchCheckInsForHabit(habit.id).first, isEmpty);
    expect(
      await repository.watchCheckInsForHabit(other.id).first,
      hasLength(1),
    );
  });

  test('watchCheckInsInRange filters by local date', () async {
    final habit = await createHabit();
    for (final day in [12, 14, 16]) {
      await repository.incrementCheckIn(habit.id, LocalDate(2026, 12, day));
    }

    final inRange = await repository
        .watchCheckInsInRange(LocalDate(2026, 12, 13), LocalDate(2026, 12, 15))
        .first;
    expect(inRange.map((c) => c.date.day), [14]);
  });

  test('increment for unknown habit throws', () async {
    expect(
      () => repository.incrementCheckIn('missing', LocalDate(2026, 12, 14)),
      throwsStateError,
    );
  });

  test('watchHabits emits after changes', () async {
    final emissions = <int>[];
    final subscription = repository.watchHabits().listen(
      (habits) => emissions.add(habits.length),
    );
    await createHabit();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(emissions, containsAllInOrder([0, 1]));
  });
}
