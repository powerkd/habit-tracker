import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/countdowns/application/countdown_providers.dart';
import 'package:habit_tracker/features/countdowns/data/drift_countdown_repository.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/countdowns/presentation/widgets/countdown_section.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/application/reminder_coordinator.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/reminder_schedule.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/features/todos/data/drift_todo_repository.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';
import 'package:habit_tracker/features/todos/presentation/widgets/todo_section.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

import '../core/notifications/fake_reminder_scheduler.dart';
import 'habits/presentation/fake_habit_repository.dart';

final _now = DateTime(2026, 12, 21, 8); // Monday 08:00 local.

Todo _todo({
  LocalDate? due,
  int? reminderMinutes = 9 * 60,
  DateTime? completedAt,
}) => Todo(
  id: 't1',
  title: 'Homework',
  dueDate: due ?? LocalDate(2026, 12, 21),
  reminderMinutes: reminderMinutes,
  completedAt: completedAt,
  sortOrder: 0,
  createdAt: DateTime.utc(2026, 12, 20),
  updatedAt: DateTime.utc(2026, 12, 20),
);

Countdown _countdown({
  DateTime? target,
  int? daysBefore = 1,
  int? reminderMinutes,
  CountdownRepeat repeat = CountdownRepeat.none,
  DateTime? archivedAt,
}) => Countdown(
  id: 'c1',
  title: 'Exam',
  targetAt: (target ?? DateTime(2026, 12, 25)).toUtc(),
  repeat: repeat,
  colorValue: 0xFF007AFF,
  reminderDaysBefore: daysBefore,
  reminderMinutes: reminderMinutes,
  archivedAt: archivedAt,
  sortOrder: 0,
  createdAt: DateTime.utc(2026, 12, 1),
  updatedAt: DateTime.utc(2026, 12, 1),
);

class _FixedToday extends TodayController {
  @override
  LocalDate build() => LocalDate(2026, 12, 21);
}

void main() {
  group('todo reminder scheduling', () {
    test('due today, time ahead: today', () {
      expect(_todo().nextReminder(_now), DateTime(2026, 12, 21, 9));
    });

    test('due today, time passed: tomorrow (carry-over keeps it)', () {
      expect(
        _todo().nextReminder(DateTime(2026, 12, 21, 10)),
        DateTime(2026, 12, 22, 9),
      );
    });

    test('overdue open todo reminds today, then tomorrow', () {
      final overdue = _todo(due: LocalDate(2026, 12, 18));
      expect(overdue.nextReminder(_now), DateTime(2026, 12, 21, 9));
      expect(
        overdue.nextReminder(DateTime(2026, 12, 21, 9, 30)),
        DateTime(2026, 12, 22, 9),
      );
    });

    test('future-due todo reminds on its due date', () {
      expect(
        _todo(due: LocalDate(2026, 12, 24)).nextReminder(_now),
        DateTime(2026, 12, 24, 9),
      );
    });

    test('completed or reminder off: none', () {
      expect(_todo(completedAt: _now).nextReminder(_now), isNull);
      expect(_todo(reminderMinutes: null).nextReminder(_now), isNull);
    });

    test('invalid reminder minutes rejected', () {
      expect(() => _todo(reminderMinutes: 1440), throwsArgumentError);
    });
  });

  group('countdown reminder scheduling', () {
    test('advance days at default 09:00', () {
      // Target Dec 25, 1 day before -> Dec 24 09:00.
      expect(_countdown().nextReminder(_now), DateTime(2026, 12, 24, 9));
    });

    test('missed one-off advance reminder is skipped', () {
      expect(_countdown(daysBefore: 7).nextReminder(_now), isNull);
      expect(
        _countdown(
          target: DateTime(2026, 12, 21),
          daysBefore: 0,
        ).nextReminder(DateTime(2026, 12, 21, 10)),
        isNull,
      );
    });

    test('same-day at chosen time', () {
      expect(
        _countdown(
          target: DateTime(2026, 12, 21),
          daysBefore: 0,
          reminderMinutes: 17 * 60,
        ).nextReminder(_now),
        DateTime(2026, 12, 21, 17),
      );
    });

    test('yearly rolls to next year once the moment passes', () {
      final yearly = _countdown(
        target: DateTime(2020, 12, 25),
        daysBefore: 3,
        repeat: CountdownRepeat.yearly,
      );
      expect(yearly.nextReminder(_now), DateTime(2026, 12, 22, 9));
      expect(
        yearly.nextReminder(DateTime(2026, 12, 23, 10)),
        DateTime(2027, 12, 22, 9),
      );
    });

    test('archived or off: none; invalid offset rejected', () {
      expect(_countdown(archivedAt: _now).nextReminder(_now), isNull);
      expect(_countdown(daysBefore: null).nextReminder(_now), isNull);
      expect(() => _countdown(daysBefore: 2), throwsArgumentError);
      expect(() => _countdown(reminderMinutes: -1), throwsArgumentError);
    });
  });

  test('coordinator schedules todo/countdown, completion cancels', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final todoRepository = DriftTodoRepository(database);
    final countdownRepository = DriftCountdownRepository(database);
    final scheduler = FakeReminderScheduler();
    final coordinator = ReminderCoordinator(
      repository: FakeHabitRepository(const []),
      scheduler: scheduler,
      todoRepository: todoRepository,
      countdownRepository: countdownRepository,
      strings: ReminderStrings(
        channelName: 'Habits',
        planningChannelName: 'Planning',
        checkInActionLabel: 'Check in',
        progressBody: (r, c, t) => '$r to go',
        todoBody: 'Task reminder',
        countdownBody: (days) => '$days days left',
      ),
      clock: () => _now,
    );
    final todo = await todoRepository.createTodo(
      title: 'Homework',
      dueDate: LocalDate(2026, 12, 21),
      reminderMinutes: 9 * 60,
    );
    final countdown = await countdownRepository.createCountdown(
      title: 'Exam',
      targetAt: DateTime(2026, 12, 25).toUtc(),
      colorValue: 0xFF007AFF,
      reminderDaysBefore: 1,
    );

    await coordinator.refreshAll();
    expect(scheduler.scheduled, hasLength(2));
    final todoCall = scheduler.scheduled.firstWhere(
      (c) => c.payload == 'todo:${todo.id}',
    );
    expect(todoCall.id, todoReminderNotificationId(todo.id));
    expect(todoCall.when, DateTime(2026, 12, 21, 9));
    expect(todoCall.showCheckInAction, isFalse);
    final countdownCall = scheduler.scheduled.firstWhere(
      (c) => c.payload == 'countdown:${countdown.id}',
    );
    expect(countdownCall.when, DateTime(2026, 12, 24, 9));
    expect(countdownCall.body, '4 days left');
    expect(countdownCall.showCheckInAction, isFalse);

    await todoRepository.setCompleted(todo.id, true);
    await coordinator.refreshTodo(todo.id);
    expect(
      scheduler.scheduled.map((c) => c.payload),
      isNot(contains('todo:${todo.id}')),
    );
    await coordinator.cancelCountdown(countdown.id);
    expect(scheduler.scheduled, isEmpty);
  });

  testWidgets('todo list shows bell; edit dialog can turn reminder off', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final scheduler = FakeReminderScheduler();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayProvider.overrideWith(_FixedToday.new),
          appDatabaseProvider.overrideWithValue(database),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          todosProvider.overrideWith((ref) => Stream.value([_todo()])),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CupertinoPageScaffold(
            child: SingleChildScrollView(child: TodoSection()),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('todo-reminder-bell-t1')), findsOneWidget);
    expect(find.textContaining('Reminder 09:00'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.pencil));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const ValueKey('todo-reminder-switch'));
    expect(toggle, findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(toggle).value, isFalse);
  });

  testWidgets('countdown list shows bell and advance label; form chips', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final scheduler = FakeReminderScheduler();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayProvider.overrideWith(_FixedToday.new),
          appDatabaseProvider.overrideWithValue(database),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          countdownsProvider.overrideWith(
            (ref) => Stream.value([_countdown()]),
          ),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CupertinoPageScaffold(
            child: SingleChildScrollView(child: CountdownSection()),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('countdown-reminder-bell-c1')),
      findsOneWidget,
    );
    expect(find.textContaining('1 days before 09:00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('countdown-c1')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('countdown-reminder-switch')),
      findsOneWidget,
    );
    for (final days in [0, 1, 3, 7]) {
      expect(
        find.byKey(ValueKey('countdown-reminder-days-$days')),
        findsOneWidget,
      );
    }
  });
}
