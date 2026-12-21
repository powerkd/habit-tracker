import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_page.dart';

import '../../../core/notifications/fake_reminder_scheduler.dart';
import '../../../helpers/planning_overrides.dart';
import 'fake_habit_repository.dart';

class _FixedToday extends TodayController {
  @override
  LocalDate build() => LocalDate(2026, 12, 14);
}

void main() {
  testWidgets('saving with a reminder while permission is denied still saves '
      'and explains', (tester) async {
    final repository = FakeHabitRepository();
    final scheduler = FakeReminderScheduler(permissionGranted: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repository),
          ...planningOverrides,
          reminderSchedulerProvider.overrideWithValue(scheduler),
          todayProvider.overrideWith(_FixedToday.new),
        ],
        child: const HabitTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-habit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('habit-name-field')),
      'Meditate',
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.descendant(
        of: find.byType(HabitFormPage),
        matching: find.byType(ListView),
      ),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-switch')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('habit-save')));
    await tester.pumpAndSettle();

    // Habit saved despite denial; explanatory dialog shown.
    expect(repository.habits, hasLength(1));
    expect(repository.habits.single.reminderMinutes, isNotNull);
    expect(scheduler.permissionRequests, 1);
    expect(find.text('Notifications are off'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Meditate'), findsOneWidget);
  });
}
