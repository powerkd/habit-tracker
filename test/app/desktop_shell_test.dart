import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

import '../core/notifications/fake_reminder_scheduler.dart';
import '../helpers/planning_overrides.dart';

import '../features/habits/presentation/fake_habit_repository.dart';

// 2026-12-14 is a Monday.
final _monday = LocalDate(2026, 12, 14);

class _FixedToday extends TodayController {
  @override
  LocalDate build() => _monday;
}

Habit _habit(String id, String name, {int sortOrder = 0}) {
  final now = DateTime(2026, 12, 1);
  return Habit(
    id: id,
    name: name,
    colorValue: 0xFF007AFF,
    targetCount: 1,
    schedule: WeekdaySchedule.everyDay,
    sortOrder: sortOrder,
    createdAt: now,
    updatedAt: now,
  );
}

Future<void> _pumpWideApp(
  WidgetTester tester,
  FakeHabitRepository repository,
) async {
  tester.view.physicalSize = const Size(1280, 800);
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

Future<void> _ctrlKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('wide window uses sidebar instead of bottom tab bar', (
    tester,
  ) async {
    await _pumpWideApp(tester, FakeHabitRepository());

    expect(find.byKey(const ValueKey('glass-sidebar-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('glass-sidebar-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('glass-sidebar-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('glass-sidebar-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('glass-tab-0')), findsNothing);

    // Sidebar navigation switches destinations (3 = settings).
    await tester.tap(find.byKey(const ValueKey('glass-sidebar-3')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('two-pane: placeholder first, tapping a habit fills the '
      'detail pane without pushing a page', (tester) async {
    await _pumpWideApp(
      tester,
      FakeHabitRepository([
        _habit('read', 'Read'),
        _habit('run', 'Run', sortOrder: 1),
      ]),
    );

    expect(
      find.byKey(const ValueKey('detail-pane-placeholder')),
      findsOneWidget,
    );

    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail-pane-placeholder')), findsNothing);
    // List row + detail large title; no back button in the pane.
    expect(find.text('Read'), findsNWidgets(2));
    expect(find.textContaining('All time'), findsOneWidget);
    expect(find.byKey(const ValueKey('habit-detail-back')), findsNothing);
    expect(find.byKey(const ValueKey('habit-detail-edit')), findsOneWidget);

    // Selecting another habit swaps the pane content.
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(find.text('Run'), findsNWidgets(2));
    expect(find.text('Read'), findsOneWidget);
  });

  testWidgets('Ctrl+1..Ctrl+4 switch destinations, Ctrl+N opens the '
      'centered form dialog, Esc closes it', (tester) async {
    await _pumpWideApp(tester, FakeHabitRepository([_habit('read', 'Read')]));

    await _ctrlKey(tester, LogicalKeyboardKey.digit2);
    expect(find.byKey(const ValueKey('focus-start')), findsOneWidget);

    await _ctrlKey(tester, LogicalKeyboardKey.digit3);
    expect(find.text('Year in Pixels'), findsOneWidget);

    await _ctrlKey(tester, LogicalKeyboardKey.digit4);
    expect(find.text('Appearance'), findsOneWidget);

    await _ctrlKey(tester, LogicalKeyboardKey.digit1);
    // IndexedStack keeps Settings built but offstage.
    expect(find.text('Appearance', skipOffstage: false), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await _ctrlKey(tester, LogicalKeyboardKey.keyN);
    expect(find.byKey(const ValueKey('habit-name-field')), findsOneWidget);
    expect(find.text('New Habit'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('habit-name-field')), findsNothing);
  });

  testWidgets('arrow keys move selection and Enter checks in', (tester) async {
    await _pumpWideApp(
      tester,
      FakeHabitRepository([
        _habit('read', 'Read'),
        _habit('run', 'Run', sortOrder: 1),
      ]),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsNWidgets(2));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Run'), findsNWidgets(2));

    expect(find.text(' / 1'), findsNWidgets(2));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final counts = tester
        .widgetList<RollingNumber>(find.byType(RollingNumber))
        .map((number) => number.value)
        .toList();
    expect(counts, containsAll(<int>[0, 1]));
  });
}
