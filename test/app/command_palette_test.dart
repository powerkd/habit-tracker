import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/app/command_palette.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

import '../core/notifications/fake_reminder_scheduler.dart';
import '../features/habits/presentation/fake_habit_repository.dart';
import '../helpers/planning_overrides.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();
  @override
  Future<void> save(AppSettings settings) async {}
}

class _FixedToday extends TodayController {
  @override
  LocalDate build() => LocalDate(2026, 12, 21); // Monday
}

PaletteCommand _cmd(String id, String title, [String keywords = '']) =>
    PaletteCommand(
      id: id,
      title: title,
      subtitle: '',
      keywords: keywords,
      run: () {},
    );

void main() {
  group('filterPaletteCommands', () {
    final commands = [
      _cmd('tab:1', 'Go to Focus', '專注'),
      _cmd('checkin:a', 'Check in Read'),
      _cmd('export', 'Export backup', '備份'),
    ];

    test('substring and keyword matches, best first', () {
      expect(filterPaletteCommands(commands, 'focus').map((c) => c.id), [
        'tab:1',
      ]);
      expect(filterPaletteCommands(commands, '備份').map((c) => c.id), [
        'export',
      ]);
      expect(filterPaletteCommands(commands, 'zzz'), isEmpty);
    });

    test('fuzzy subsequence match', () {
      expect(filterPaletteCommands(commands, 'gfc').map((c) => c.id), [
        'tab:1',
      ]);
    });

    test('empty query puts recent first', () {
      expect(
        filterPaletteCommands(
          commands,
          '',
          recentIds: ['export', 'tab:1'],
        ).map((c) => c.id),
        ['export', 'tab:1', 'checkin:a'],
      );
    });
  });

  testWidgets('Ctrl+K opens palette, Enter checks in, Esc closes', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1);
    final repository = FakeHabitRepository([
      Habit(
        id: 'read',
        name: 'Read',
        colorValue: HabitColors.palette[0].toARGB32(),
        schedule: WeekdaySchedule.everyDay,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repository),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
          ...planningOverrides,
          reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
          todayProvider.overrideWith(_FixedToday.new),
        ],
        child: const HabitTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('Search commands…'), findsOneWidget);
    expect(find.text('Check in Read'), findsOneWidget);

    // Filter, then Enter runs the check-in and closes.
    await tester.enterText(
      find.byType(CupertinoTextField).last,
      'check in read',
    );
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Search commands…'), findsNothing);
    final checkIns = await repository.watchCheckInsForHabit('read').first;
    expect(checkIns.single.count, 1);

    // Reopen and close with Esc; arrow keys move selection.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('Search commands…'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Search commands…'), findsNothing);
  });
}
