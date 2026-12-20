import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/data/drift_focus_repository.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';

void main() {
  late AppDatabase database;
  late FakeReminderScheduler scheduler;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    scheduler = FakeReminderScheduler();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 50));

  test('start, pause, resume, cancel persist session state', () async {
    final controller = container.read(focusTimerProvider.notifier);
    await controller.start(plannedMinutes: 25);
    await pump();
    expect(container.read(focusTimerProvider).isRunning, isTrue);

    await controller.pause();
    await pump();
    expect(container.read(focusTimerProvider).isPaused, isTrue);

    await controller.resume();
    await pump();
    expect(container.read(focusTimerProvider).isRunning, isTrue);

    await controller.extendFiveMinutes();
    await pump();
    expect(container.read(focusTimerProvider).session!.plannedMinutes, 30);

    await controller.cancel();
    await pump();
    expect(container.read(focusTimerProvider).session, isNull);
    final recent = await DriftFocusRepository(database)
        .watchRecentSessions()
        .first;
    expect(recent.single.status, FocusStatus.cancelled);
  });

  test('session that ended while app was closed completes on launch, '
      'checks in the linked habit, and notifies', () async {
    final habit = await container
        .read(habitActionsProvider)
        .create(
          name: 'Calculus',
          colorValue: 0xFF007AFF,
          targetCount: 1,
          schedule: WeekdaySchedule.everyDay,
        );
    // Simulate a session started 30 minutes ago for 25 minutes,
    // i.e. it finished while the app was not running.
    final past = DateTime.now().toUtc().subtract(const Duration(minutes: 30));
    await database
        .into(database.focusSessions)
        .insert(
          FocusSessionsCompanion.insert(
            id: 'past-session',
            habitId: Value(habit.id),
            startedAt: past.millisecondsSinceEpoch,
            plannedMinutes: 25,
            lastResumedAt: Value(past.millisecondsSinceEpoch),
            status: FocusStatus.running.name,
            createdAt: past.millisecondsSinceEpoch,
            updatedAt: past.millisecondsSinceEpoch,
          ),
        );

    // Reading the provider starts the controller, which sees the
    // overdue session and completes it.
    container.read(focusTimerProvider);
    await pump();
    await pump();

    expect(container.read(focusTimerProvider).session, isNull);
    final recent = await DriftFocusRepository(database)
        .watchRecentSessions()
        .first;
    expect(recent.single.status, FocusStatus.completed);
    expect(recent.single.actualSeconds, 25 * 60);
    final checkIns = await container
        .read(habitRepositoryProvider)
        .watchCheckInsForHabit(habit.id)
        .first;
    expect(checkIns.single.count, 1);
    expect(scheduler.shownInstant, hasLength(1));
  });
}
