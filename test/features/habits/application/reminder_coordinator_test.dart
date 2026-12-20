import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/application/reminder_coordinator.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';
import '../presentation/fake_habit_repository.dart';

// Monday 2026-12-14, 08:00 local.
final _now = DateTime(2026, 12, 14, 8);

Habit _habit({int? reminderMinutes = 9 * 60, int targetCount = 1}) {
  final created = DateTime(2026, 12, 1);
  return Habit(
    id: 'read',
    name: 'Read',
    colorValue: 0xFF007AFF,
    targetCount: targetCount,
    schedule: WeekdaySchedule.everyDay,
    reminderMinutes: reminderMinutes,
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
  );
}

void main() {
  late FakeHabitRepository repository;
  late FakeReminderScheduler scheduler;
  late ReminderCoordinator coordinator;
  late HabitActions actions;

  setUp(() {
    repository = FakeHabitRepository([_habit()]);
    scheduler = FakeReminderScheduler();
    coordinator = ReminderCoordinator(
      repository: repository,
      scheduler: scheduler,
      strings: ReminderStrings(
        channelName: 'Reminders',
        checkInActionLabel: 'Check in',
        progressBody: (remaining, count, target) =>
            '$remaining to go ($count/$target)',
      ),
      clock: () => _now,
    );
    actions = HabitActions(
      repository,
      () => LocalDate(2026, 12, 14),
      coordinator,
    );
  });

  test('refreshAll schedules the next occurrence with habit payload', () async {
    await coordinator.refreshAll();
    expect(scheduler.scheduled, hasLength(1));
    final call = scheduler.scheduled.single;
    expect(call.id, reminderNotificationId('read'));
    expect(call.title, 'Read');
    expect(call.when, DateTime(2026, 12, 14, 9));
    expect(call.payload, 'read');
    // Progress body + check-in action label ride along.
    expect(call.body, '1 to go (0/1)');
    expect(call.checkInActionLabel, 'Check in');
  });

  test('partial progress today is reflected in the body; '
      'tomorrow resets to 0/target', () async {
    repository = FakeHabitRepository([_habit(targetCount: 2)]);
    coordinator = ReminderCoordinator(
      repository: repository,
      scheduler: scheduler,
      strings: ReminderStrings(
        channelName: 'Reminders',
        checkInActionLabel: 'Check in',
        progressBody: (remaining, count, target) =>
            '$remaining to go ($count/$target)',
      ),
      clock: () => _now,
    );
    actions = HabitActions(
      repository,
      () => LocalDate(2026, 12, 14),
      coordinator,
    );
    await actions.increment('read');
    expect(scheduler.scheduled.single.body, '1 to go (1/2)');
    await actions.increment('read');
    // Completed: reminder moves to tomorrow with a fresh count.
    expect(scheduler.scheduled.single.when, DateTime(2026, 12, 15, 9));
    expect(scheduler.scheduled.single.body, '2 to go (0/2)');
  });

  test('habit without reminder is cancelled, not scheduled', () async {
    repository = FakeHabitRepository([_habit(reminderMinutes: null)]);
    coordinator = ReminderCoordinator(
      repository: repository,
      scheduler: scheduler,
      strings: ReminderStrings(
        channelName: 'c',
        checkInActionLabel: 'Check in',
        progressBody: (remaining, count, target) => 'b',
      ),
      clock: () => _now,
    );
    await coordinator.refreshAll();
    expect(scheduler.scheduled, isEmpty);
    expect(scheduler.cancelled, [reminderNotificationId('read')]);
  });

  test('completing today moves the reminder to tomorrow; '
      'decrementing restores today', () async {
    await coordinator.refreshAll();
    expect(scheduler.scheduled.single.when, DateTime(2026, 12, 14, 9));

    await actions.increment('read');
    expect(scheduler.scheduled.single.when, DateTime(2026, 12, 15, 9));

    await actions.decrement('read');
    expect(scheduler.scheduled.single.when, DateTime(2026, 12, 14, 9));
  });

  test('create schedules, update reschedules, delete cancels', () async {
    final created = await actions.create(
      name: 'Run',
      colorValue: 0xFF34C759,
      targetCount: 1,
      schedule: WeekdaySchedule.everyDay,
      reminderMinutes: 18 * 60,
    );
    expect(scheduler.scheduled.map((c) => c.payload), contains(created.id));

    await actions.update(created.copyWith(clearReminder: true));
    expect(
      scheduler.scheduled.map((c) => c.payload),
      isNot(contains(created.id)),
    );

    await actions.update(created);
    expect(scheduler.scheduled.map((c) => c.payload), contains(created.id));

    await actions.delete(created.id);
    expect(
      scheduler.scheduled.map((c) => c.payload),
      isNot(contains(created.id)),
    );
    expect(scheduler.cancelled, contains(reminderNotificationId(created.id)));
  });
}
