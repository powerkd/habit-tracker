import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/countdowns/application/countdown_providers.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/review/application/review_providers.dart';
import 'package:habit_tracker/features/review/presentation/review_page.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

import '../../habits/presentation/fake_habit_repository.dart';

// 2026-12-14 is a Monday.
final _monday = LocalDate(2026, 12, 14);

class _FixedToday extends TodayController {
  @override
  LocalDate build() => _monday;
}

class _IdleFocusTimer extends FocusTimerController {
  @override
  FocusTimerState build() => FocusTimerState(now: DateTime(2026, 12, 14));
}

void main() {
  testWidgets('review shows week summary, pixels, and day detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final habit = Habit(
      id: 'read',
      name: 'Read',
      colorValue: 0xFF007AFF,
      schedule: WeekdaySchedule.everyDay,
      sortOrder: 0,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
    final note = DailyNote(
      date: _monday,
      text: 'A calm Monday',
      mood: Mood.calm,
      createdAt: DateTime.utc(2026, 12, 14, 22),
      updatedAt: DateTime.utc(2026, 12, 14, 22),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(
            FakeHabitRepository([habit]),
          ),
          todayProvider.overrideWith(_FixedToday.new),
          focusTimerProvider.overrideWith(_IdleFocusTimer.new),
          recentFocusSessionsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          allFocusSessionsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          allCheckInsProvider.overrideWith(
            (ref) => Stream.value([
              CheckIn(
                habitId: 'read',
                date: _monday,
                count: 1,
                targetSnapshot: 1,
              ),
            ]),
          ),
          todosProvider.overrideWith((ref) => Stream.value(const [])),
          countdownsProvider.overrideWith((ref) => Stream.value(const [])),
          dailyNotesProvider.overrideWith((ref) => Stream.value([note])),
          weeklyReflectionsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReviewPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review'), findsWidgets);
    expect(find.text('100%'), findsWidgets); // week completion
    expect(find.text('A calm Monday'), findsWidgets);
    expect(find.text('Year in Pixels'), findsOneWidget);
    expect(find.byKey(const ValueKey('pixel-2026-12-14')), findsOneWidget);
    expect(find.byKey(const ValueKey('export-checkInsCsv')), findsOneWidget);

    // Tapping today's pixel opens the day detail with the mark.
    await tester.ensureVisible(find.byKey(const ValueKey('pixel-2026-12-14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pixel-2026-12-14')));
    await tester.pumpAndSettle();
    expect(find.text('Habits 1/1'), findsOneWidget);
    expect(find.text('A calm Monday'), findsWidgets);
  });
}
