import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_page.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';
import '../../../helpers/planning_overrides.dart';
import 'fake_habit_repository.dart';

// 2026-12-14 is a Monday.
final _monday = LocalDate(2026, 12, 14);

class _FixedToday extends TodayController {
  @override
  LocalDate build() => _monday;
}

Habit _readHabit() {
  final created = DateTime(2026, 12, 1);
  return Habit(
    id: 'read',
    name: 'Read',
    note: 'Before bed',
    colorValue: 0xFF007AFF,
    targetCount: 2,
    schedule: WeekdaySchedule.everyDay,
    reminderMinutes: 21 * 60,
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
  );
}

CheckIn _checkIn(int day, int count) => CheckIn(
  habitId: 'read',
  date: LocalDate(2026, 12, day),
  count: count,
  targetSnapshot: 2,
);

Future<void> _pumpApp(
  WidgetTester tester,
  FakeHabitRepository repository,
) async {
  tester.view.physicalSize = const Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repository),
        ...planningOverrides,
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        todayProvider.overrideWith(_FixedToday.new),
      ],
      child: const HabitTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollToDayDetail(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const ValueKey('calendar-day-detail')),
    200,
    scrollable: find.descendant(
      of: find.byType(HabitDetailPage),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('row tap opens detail with stats, calendar, and edit', (
    tester,
  ) async {
    final repository = FakeHabitRepository(
      [_readHabit()],
      [
        _checkIn(12, 1), // partial
        _checkIn(13, 2), // completed
        _checkIn(14, 2), // completed today
      ],
    );
    await _pumpApp(tester, repository);

    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();

    // Header + summary line.
    expect(find.text('Before bed'), findsOneWidget);
    expect(find.textContaining('21:00'), findsOneWidget);

    // Stats: created 12-01, denominator 12-01..12-13 (13) + completed
    // today = 14; completed 2 -> 14%. Total check-ins 1+2+2 = 5.
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('14%'), findsNWidgets(2)); // all time + last 30 days
    expect(find.text('Completed days'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('Total check-ins'), findsOneWidget);
    // '5' also appears as a calendar day number.
    expect(find.text('5'), findsWidgets);

    // Calendar shows December 2026; next month is disabled.
    // Trend bars push the calendar down; scroll it into view.
    await tester.scrollUntilVisible(
      find.text('December 2026'),
      200,
      scrollable: find.descendant(
        of: find.byType(HabitDetailPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    final nextButton = tester.widget<CupertinoButton>(
      find.byKey(const ValueKey('calendar-next-month')),
    );
    expect(nextButton.onPressed, isNull);

    // Today is selected by default and completed.
    await _scrollToDayDetail(tester);
    final dayDetail = tester.widget<Text>(
      find.byKey(const ValueKey('calendar-day-detail')),
    );
    expect(dayDetail.data, contains('Completed'));
    expect(dayDetail.data, contains('2 / 2'));

    // Edit opens the existing form.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('habit-detail-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Habit'), findsOneWidget);
  });

  testWidgets('calendar day tap shows read-only day detail; month '
      'navigation works', (tester) async {
    final repository = FakeHabitRepository(
      [_readHabit()],
      [_checkIn(12, 1), _checkIn(13, 2)],
    );
    await _pumpApp(tester, repository);
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('calendar-day-2026-12-12')),
      200,
      scrollable: find.descendant(
        of: find.byType(HabitDetailPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-12-12')));
    await tester.pumpAndSettle();
    // Trend bars push the day detail below the fold.
    await _scrollToDayDetail(tester);
    expect(find.textContaining('In progress'), findsOneWidget);
    expect(find.textContaining('1 / 2'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('calendar-day-2026-12-11')),
      -200,
      scrollable: find.descendant(
        of: find.byType(HabitDetailPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-12-11')));
    await tester.pumpAndSettle();
    await _scrollToDayDetail(tester);
    // Scoped to the day-detail line: the calendar legend also
    // contains a "Missed" label.
    final dayDetail = tester.widget<Text>(
      find.byKey(const ValueKey('calendar-day-detail')),
    );
    expect(dayDetail.data, contains('Missed'));
    expect(dayDetail.data, contains('Target that day: 2'));

    await tester.ensureVisible(
      find.byKey(const ValueKey('calendar-previous-month')),
    );
    await tester.tap(find.byKey(const ValueKey('calendar-previous-month')));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('calendar-next-month')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('new habit detail shows dash rate and zero stats', (
    tester,
  ) async {
    final created = DateTime(2026, 12, 14, 9);
    final repository = FakeHabitRepository([
      Habit(
        id: 'new',
        name: 'Meditate',
        colorValue: 0xFF34C759,
        schedule: WeekdaySchedule.everyDay,
        sortOrder: 0,
        createdAt: created,
        updatedAt: created,
      ),
    ]);
    await _pumpApp(tester, repository);

    await tester.tap(find.text('Meditate'));
    await tester.pumpAndSettle();

    expect(find.text('—'), findsNWidgets(2));
    await _scrollToDayDetail(tester);
    expect(find.textContaining('Not yet today'), findsOneWidget);
  });
}
