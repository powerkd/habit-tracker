import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_page.dart';
import 'package:habit_tracker/features/habits/presentation/onboarding.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reminder_row.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';
import '../../../helpers/planning_overrides.dart';
import 'fake_habit_repository.dart';

// 2026-12-14 is a Monday.
final _monday = LocalDate(2026, 12, 14);

class _FixedToday extends TodayController {
  @override
  LocalDate build() => _monday;
}

class _FakeSettingsRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async => stored = settings;
}

Habit _habit({
  required String id,
  required String name,
  int sortOrder = 0,
  int? reminderMinutes,
  DateTime? createdAt,
}) {
  final now = createdAt ?? DateTime(2026, 12, 1);
  return Habit(
    id: id,
    name: name,
    colorValue: HabitColors.palette[sortOrder % 8].toARGB32(),
    schedule: WeekdaySchedule.everyDay,
    reminderMinutes: reminderMinutes,
    sortOrder: sortOrder,
    createdAt: now,
    updatedAt: now,
  );
}

Future<_FakeSettingsRepository> _pumpApp(
  WidgetTester tester,
  FakeHabitRepository repository, {
  AppSettings initialSettings = const AppSettings(),
}) async {
  final settingsRepository = _FakeSettingsRepository();
  tester.view.physicalSize = const Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        initialSettingsProvider.overrideWithValue(initialSettings),
        ...planningOverrides,
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        todayProvider.overrideWith(_FixedToday.new),
      ],
      child: const HabitTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
  return settingsRepository;
}

void main() {
  group('color rotation (M7)', () {
    test('picks the first unused palette color', () {
      final used = [
        HabitColors.palette[0].toARGB32(),
        HabitColors.palette[1].toARGB32(),
      ];
      expect(HabitColors.nextUnusedColor(used), HabitColors.palette[2]);
      expect(HabitColors.nextUnusedColor(const []), HabitColors.palette[0]);
    });

    test('picks the least-used color when all are taken', () {
      final used = [
        for (final color in HabitColors.palette) color.toARGB32(),
        HabitColors.palette[0].toARGB32(),
      ];
      expect(HabitColors.nextUnusedColor(used), HabitColors.palette[1]);
    });
  });

  group('contrast helpers (M8)', () {
    test('bright accents darken to at least 4.5:1 on white', () {
      for (final accent in [
        CupertinoColors.systemOrange,
        CupertinoColors.systemPink,
        CupertinoColors.systemGreen,
        CupertinoColors.systemBlue,
      ]) {
        final readable = AppTheme.readableOnWhite(accent);
        expect(
          AppTheme.contrastRatio(readable, CupertinoColors.white),
          greaterThanOrEqualTo(4.5),
          reason: '$accent',
        );
      }
    });

    test('check color is dark on bright fills, white on deep fills', () {
      expect(
        AppTheme.onFillColor(CupertinoColors.systemOrange),
        isNot(CupertinoColors.white),
      );
      expect(
        AppTheme.onFillColor(CupertinoColors.systemIndigo),
        CupertinoColors.white,
      );
    });
  });

  group('onboarding gate (M10)', () {
    test('only first launch with no habits', () {
      expect(
        shouldShowOnboarding(
          onboardingSeen: false,
          hasHabits: false,
          sawHabitsThisSession: false,
        ),
        isTrue,
      );
      expect(
        shouldShowOnboarding(
          onboardingSeen: true,
          hasHabits: false,
          sawHabitsThisSession: false,
        ),
        isFalse,
      );
      expect(
        shouldShowOnboarding(
          onboardingSeen: false,
          hasHabits: true,
          sawHabitsThisSession: true,
        ),
        isFalse,
      );
      // Delete-all after having habits: no welcome.
      expect(
        shouldShowOnboarding(
          onboardingSeen: false,
          hasHabits: false,
          sawHabitsThisSession: true,
        ),
        isFalse,
      );
    });
  });

  group('reminder time parsing (Q8)', () {
    test('parses valid 24h times and rejects invalid ones', () {
      expect(ReminderRow.parseTimeText('07:00'), 420);
      expect(ReminderRow.parseTimeText('21:30'), 1290);
      expect(ReminderRow.parseTimeText('24:00'), isNull);
      expect(ReminderRow.parseTimeText('9:60'), isNull);
      expect(ReminderRow.parseTimeText('nine'), isNull);
    });
  });

  testWidgets('first launch shows welcome; skip persists seen flag', (
    tester,
  ) async {
    final settings = await _pumpApp(tester, FakeHabitRepository());

    expect(find.text('Welcome to Daymark'), findsOneWidget);
    expect(find.text('Add your first habit'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('empty-state-skip')));
    await tester.pumpAndSettle();

    expect(find.text('No habits yet'), findsOneWidget);
    expect(settings.stored.onboardingSeen, isTrue);
  });

  testWidgets('existing user with habits never sees the welcome', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      FakeHabitRepository([_habit(id: 'a', name: 'Read')]),
    );
    expect(find.text('Welcome to Daymark'), findsNothing);
    expect(find.text('Read'), findsOneWidget);
  });

  testWidgets('check-in semantics label carries name and progress', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(
      tester,
      FakeHabitRepository([_habit(id: 'a', name: 'Read')]),
    );

    expect(
      find.bySemanticsLabel('Read, check in, currently 0 of 1'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('form: name hint on save tap, note collapsed, reminder chips', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      FakeHabitRepository(),
      initialSettings: const AppSettings(onboardingSeen: true),
    );
    await tester.tap(find.byKey(const ValueKey('add-habit-button')));
    await tester.pumpAndSettle();

    // Note starts collapsed behind "Add a note".
    expect(find.byKey(const ValueKey('habit-note-field')), findsNothing);
    expect(find.byKey(const ValueKey('habit-add-note')), findsOneWidget);

    // Tapping dimmed Save with an empty name explains why.
    await tester.tap(find.byKey(const ValueKey('habit-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('habit-name-hint')), findsOneWidget);
    expect(find.text('Enter a habit name.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('habit-name-field')),
      'Meditate',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('habit-name-hint')), findsNothing);

    // Reminder chips + explanation appear once enabled.
    await tester.tap(find.byKey(const ValueKey('reminder-switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reminder-chip-420')), findsOneWidget);
    expect(find.byKey(const ValueKey('reminder-chip-1260')), findsOneWidget);
    expect(find.text("You'll be reminded every day at 09:00."), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('reminder-chip-1260')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-chip-1260')));
    await tester.pumpAndSettle();
    expect(find.text("You'll be reminded every day at 21:00."), findsOneWidget);
  });

  testWidgets('All tile shows reminder + 30d rate; long-press menu works', (
    tester,
  ) async {
    final repository = FakeHabitRepository(
      [
        _habit(id: 'a', name: 'Alpha', reminderMinutes: 540),
        _habit(id: 'b', name: 'Beta', sortOrder: 1),
      ],
      [
        // Alpha completed yesterday and the day before.
        CheckIn(
          habitId: 'a',
          date: LocalDate(2026, 12, 13),
          count: 1,
          targetSnapshot: 1,
        ),
        CheckIn(
          habitId: 'a',
          date: LocalDate(2026, 12, 12),
          count: 1,
          targetSnapshot: 1,
        ),
      ],
    );
    await _pumpApp(tester, repository);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    // 2 completed of 13 countable days (Dec 1..13) = 15%.
    expect(find.textContaining('09:00'), findsOneWidget);
    expect(find.textContaining('15% · 30 days'), findsOneWidget);

    // Long-press Beta -> move to top.
    await tester.longPress(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('habit-menu-top-b')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('habit-menu-top-b')));
    await tester.pumpAndSettle();
    final bySortOrder = [...repository.habits]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    expect(bySortOrder.first.id, 'b');
  });

  testWidgets('calendar shows missed dot and legend', (tester) async {
    final repository = FakeHabitRepository([
      _habit(id: 'a', name: 'Read', createdAt: DateTime(2026, 12, 10)),
    ]);
    await _pumpApp(tester, repository);
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('calendar-missed-dot-2026-12-11')),
      200,
      scrollable: find.descendant(
        of: find.byType(HabitDetailPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    // Dec 11-13 are missed scheduled days (created Dec 10, today 14th).
    expect(
      find.byKey(const ValueKey('calendar-missed-dot-2026-12-11')),
      findsOneWidget,
    );
    // Legend names the states.
    expect(find.text('Partial'), findsOneWidget);
    expect(find.text('Rest'), findsOneWidget);
  });
}
