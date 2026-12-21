import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_page.dart';
import 'package:habit_tracker/features/habits/presentation/habits_page.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/check_in_button.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';
import '../../../helpers/planning_overrides.dart';

import 'fake_habit_repository.dart';

// 2026-12-14 is a Monday.
final _monday = LocalDate(2026, 12, 14);

Habit _habit({
  required String id,
  required String name,
  WeekdaySchedule schedule = WeekdaySchedule.everyDay,
  int targetCount = 1,
  int sortOrder = 0,
}) {
  final now = DateTime(2026, 12, 1);
  return Habit(
    id: id,
    name: name,
    colorValue: 0xFF007AFF,
    targetCount: targetCount,
    schedule: schedule,
    sortOrder: sortOrder,
    createdAt: now,
    updatedAt: now,
  );
}

class _FakeSettingsRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async => stored = settings;
}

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
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
        ...planningOverrides,
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        todayProvider.overrideWith(() => _FixedToday()),
      ],
      child: const HabitTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FixedToday extends TodayController {
  @override
  LocalDate build() => _monday;
}

void main() {
  testWidgets('empty state prompts to add the first habit', (tester) async {
    await _pumpApp(tester, FakeHabitRepository());

    // First launch: lightweight welcome (audit M10).
    expect(find.text('Welcome to Daymark'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-habit-button')), findsOneWidget);
    // CTA + example chips instead of a dead end.
    expect(find.byKey(const ValueKey('empty-state-action')), findsOneWidget);
    expect(find.text('Add your first habit'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });

  testWidgets('example chip opens the form prefilled', (tester) async {
    await _pumpApp(tester, FakeHabitRepository());

    await tester.tap(find.text('Exercise'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitFormPage), findsOneWidget);
    final field = tester.widget<CupertinoTextField>(
      find.byKey(const ValueKey('habit-name-field')),
    );
    expect(field.controller?.text, 'Exercise');
  });

  testWidgets('today summary shows date, progress, and all-done text', (
    tester,
  ) async {
    final repository = FakeHabitRepository([
      _habit(id: 'read', name: 'Read'),
      _habit(id: 'run', name: 'Run', sortOrder: 1),
    ]);
    await _pumpApp(tester, repository);

    expect(find.textContaining('Dec 14'), findsOneWidget);
    expect(find.text('0 of 2 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('check-in-read')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('check-in-run')));
    await tester.pumpAndSettle();
    expect(find.text('All done for today'), findsOneWidget);
  });

  testWidgets('hover reveals decrement button; minus key decrements', (
    tester,
  ) async {
    final repository = FakeHabitRepository([
      _habit(id: 'read', name: 'Read', targetCount: 3),
    ]);
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('check-in-read')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    // Hover the row: the − button fades in and works.
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await gesture.moveTo(tester.getCenter(find.text('Read')));
    await tester.pumpAndSettle();
    // Nearest AnimatedOpacity ancestor is the hover fade (the
    // destination stack has one further up).
    final opacity = tester
        .widgetList<AnimatedOpacity>(
          find.ancestor(
            of: find.byKey(const ValueKey('decrement-read')),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .first;
    expect(opacity.opacity, 1);
    await tester.tap(find.byKey(const ValueKey('decrement-read')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    await gesture.removePointer();

    // Keyboard: select with arrows, Enter +1, minus −1.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.minus);
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('today shows only habits scheduled today; All shows every '
      'habit with its schedule', (tester) async {
    final repository = FakeHabitRepository([
      _habit(
        id: 'mon',
        name: 'Monday run',
        schedule: const WeekdaySchedule(0x01),
      ),
      _habit(
        id: 'tue',
        name: 'Tuesday swim',
        schedule: const WeekdaySchedule(0x02),
        sortOrder: 1,
      ),
    ]);
    await _pumpApp(tester, repository);

    expect(find.text('Monday run'), findsOneWidget);
    expect(find.text('Tuesday swim'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Monday run'), findsOneWidget);
    expect(find.text('Tuesday swim'), findsOneWidget);
    expect(find.textContaining('Mon'), findsWidgets);
  });

  testWidgets('rest day message when nothing is scheduled today', (
    tester,
  ) async {
    final repository = FakeHabitRepository([
      _habit(
        id: 'tue',
        name: 'Tuesday swim',
        schedule: const WeekdaySchedule(0x02),
      ),
    ]);
    await _pumpApp(tester, repository);

    expect(find.text('Nothing scheduled today'), findsOneWidget);

    // Rest-day CTA jumps to the All segment.
    await tester.tap(find.text('View all habits'));
    await tester.pumpAndSettle();
    expect(find.text('Tuesday swim'), findsOneWidget);
  });

  testWidgets('check-in increments progress, completes, and long-press '
      'decrements', (tester) async {
    final repository = FakeHabitRepository([
      _habit(id: 'read', name: 'Read', targetCount: 2),
    ]);
    await _pumpApp(tester, repository);

    // Count rolls as its own text next to the static " / target".
    expect(find.text('0'), findsOneWidget);
    expect(find.text(' / 2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('check-in-read')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(
      tester
          .widget<CheckInButton>(find.byKey(const ValueKey('check-in-read')))
          .isComplete,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('check-in-read')));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(
      tester
          .widget<CheckInButton>(find.byKey(const ValueKey('check-in-read')))
          .isComplete,
      isTrue,
    );

    await tester.longPress(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('create form validates name and saves a new habit', (
    tester,
  ) async {
    final repository = FakeHabitRepository();
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('add-habit-button')));
    await tester.pumpAndSettle();
    expect(find.text('New Habit'), findsOneWidget);

    // Save is dimmed until a name is entered, but still tappable
    // so tapping explains what is missing (audit Q7).
    final saveButton = tester.widget<GlassPillButton>(
      find.byKey(const ValueKey('habit-save')),
    );
    expect(saveButton.dimmed, isTrue);
    expect(saveButton.onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const ValueKey('habit-name-field')),
      'Meditate',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('habit-save')));
    await tester.pumpAndSettle();

    expect(repository.habits, hasLength(1));
    expect(repository.habits.single.name, 'Meditate');
    expect(find.byType(HabitsPage), findsOneWidget);
    expect(find.text('Meditate'), findsOneWidget);
  });

  testWidgets('edit renames a habit; delete asks for confirmation', (
    tester,
  ) async {
    final repository = FakeHabitRepository([_habit(id: 'read', name: 'Read')]);
    await _pumpApp(tester, repository);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    // Row tap opens the detail page; editing is behind its Edit button.
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('habit-detail-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Habit'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('habit-name-field')),
      'Read books',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('habit-save')));
    await tester.pumpAndSettle();
    expect(repository.habits.single.name, 'Read books');

    // Saving returns to the detail page. Reopen the form and delete,
    // cancelling first.
    expect(find.byKey(const ValueKey('habit-detail-edit')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('habit-detail-edit')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.descendant(
        of: find.byType(HabitFormPage),
        matching: find.byType(ListView),
      ),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Habit'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this habit?'), findsOneWidget);

    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(repository.habits, hasLength(1));

    await tester.tap(find.text('Delete Habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repository.habits, isEmpty);
    expect(find.text('No habits yet'), findsOneWidget);
  });

  testWidgets('All edit mode drags to reorder and persists the order', (
    tester,
  ) async {
    final repository = FakeHabitRepository([
      _habit(id: 'a', name: 'Alpha'),
      _habit(id: 'b', name: 'Beta', sortOrder: 1),
      _habit(id: 'c', name: 'Gamma', sortOrder: 2),
    ]);
    await _pumpApp(tester, repository);

    // No Edit button in Today.
    expect(find.byKey(const ValueKey('reorder-edit-button')), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reorder-edit-button')));
    await tester.pumpAndSettle();

    // Edit mode: drag handles, Done button, no add button, and rows
    // no longer navigate.
    expect(find.byIcon(CupertinoIcons.line_horizontal_3), findsNWidgets(3));
    expect(find.byKey(const ValueKey('reorder-done-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('add-habit-button')), findsNothing);
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsNothing);

    // Drag Alpha's handle down past Beta.
    final rowHeight = tester
        .getSize(find.byKey(const ValueKey('reorder-a')))
        .height;
    await tester.timedDrag(
      find.byIcon(CupertinoIcons.line_horizontal_3).first,
      Offset(0, rowHeight * 1.1),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();

    final stored = [...repository.habits]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    expect(stored.map((h) => h.name), ['Beta', 'Alpha', 'Gamma']);
    expect(stored.map((h) => h.sortOrder), [0, 1, 2]);

    // Done exits edit mode; the new order stays, and Today follows it.
    await tester.tap(find.byKey(const ValueKey('reorder-done-button')));
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.line_horizontal_3), findsNothing);
    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha')).dy),
    );

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha')).dy),
    );
    // Switching segments left edit mode behind.
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reorder-edit-button')), findsOneWidget);
  });

  testWidgets('no Edit button with a single habit', (tester) async {
    final repository = FakeHabitRepository([_habit(id: 'a', name: 'Alpha')]);
    await _pumpApp(tester, repository);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reorder-edit-button')), findsNothing);
    expect(find.byKey(const ValueKey('add-habit-button')), findsOneWidget);
  });

  testWidgets('failed reorder save reverts and shows an error', (tester) async {
    final repository = FakeHabitRepository([
      _habit(id: 'a', name: 'Alpha'),
      _habit(id: 'b', name: 'Beta', sortOrder: 1),
    ])..failReorder = true;
    await _pumpApp(tester, repository);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reorder-edit-button')));
    await tester.pumpAndSettle();

    final rowHeight = tester
        .getSize(find.byKey(const ValueKey('reorder-a')))
        .height;
    await tester.timedDrag(
      find.byIcon(CupertinoIcons.line_horizontal_3).first,
      Offset(0, rowHeight * 1.1),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();

    expect(find.text("Couldn't save the new order"), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Order is back to the stored one, still in edit mode.
    expect(
      tester.getTopLeft(find.text('Alpha')).dy,
      lessThan(tester.getTopLeft(find.text('Beta')).dy),
    );
    expect(find.byKey(const ValueKey('reorder-done-button')), findsOneWidget);
  });

  testWidgets('glass tab bar switches tabs and detail back button pops', (
    tester,
  ) async {
    final repository = FakeHabitRepository([_habit(id: 'read', name: 'Read')]);
    await _pumpApp(tester, repository);

    // Floating glass tab bar is present; switch to Settings and back.
    expect(find.byKey(const ValueKey('glass-tab-0')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('glass-tab-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('focus-start')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('glass-tab-2')));
    await tester.pumpAndSettle();
    expect(find.text('Year in Pixels'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('glass-tab-3')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('glass-tab-0')));
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsOneWidget);

    // Detail page has a glass back button that returns to the list.
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('habit-detail-back')));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsNothing);
    expect(find.text('Read'), findsOneWidget);
  });
}
