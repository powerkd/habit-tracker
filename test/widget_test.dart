import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/app.dart';

void main() {
  testWidgets('app renders localized habits tab and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HabitTrackerApp()));
    await tester.pumpAndSettle();

    // Default test locale is en.
    expect(find.text('Habits'), findsWidgets);
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
  });
}
