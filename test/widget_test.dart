import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';

import 'features/habits/presentation/fake_habit_repository.dart';

void main() {
  testWidgets('app renders localized habits tab and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(FakeHabitRepository()),
        ],
        child: const HabitTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Default test locale is en.
    expect(find.text('Habits'), findsWidgets);
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
  });
}
