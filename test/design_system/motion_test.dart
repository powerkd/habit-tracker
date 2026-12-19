import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/animated_grouped_section.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/check_in_button.dart';

Widget _wrap(Widget child, {bool reducedMotion = false}) => CupertinoApp(
  home: CupertinoPageScaffold(
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: Center(child: child),
    ),
  ),
);

void main() {
  testWidgets('check-in button animates to complete and back', (tester) async {
    var count = 1;
    late StateSetter setState;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return CheckInButton(
              color: CupertinoColors.systemBlue,
              count: count,
              target: 2,
              onTap: () => setState(() => count++),
            );
          },
        ),
      ),
    );
    await tester.tap(find.byType(CheckInButton));
    // Mid-animation frames render without error, then settle.
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(count, 2);

    // Decrementing out of complete reverses gracefully.
    setState(() => count = 1);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('rolling number shows the new value after settling', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const RollingNumber(
          value: 1,
          suffix: ' / 3',
          style: TextStyle(fontSize: 15),
        ),
      ),
    );
    await tester.pumpWidget(
      _wrap(
        const RollingNumber(
          value: 2,
          suffix: ' / 3',
          style: TextStyle(fontSize: 15),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    expect(find.text(' / 3'), findsOneWidget);
  });

  testWidgets('crossfade slide swaps keyed children', (tester) async {
    Widget pane(String label) =>
        CrossfadeSlide(direction: 1, child: Text(label, key: ValueKey(label)));
    await tester.pumpWidget(_wrap(pane('First')));
    await tester.pumpWidget(_wrap(pane('Second')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  testWidgets('grouped section animates row insertion and removal', (
    tester,
  ) async {
    Widget section(List<String> items) => _wrap(
      AnimatedGroupedSection<String>(
        items: items,
        idOf: (item) => item,
        itemBuilder: (context, item) => CupertinoListTile(title: Text(item)),
      ),
    );
    await tester.pumpWidget(section(['A']));
    await tester.pumpAndSettle();
    await tester.pumpWidget(section(['A', 'B']));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('B'), findsOneWidget);

    await tester.pumpWidget(section(['A']));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('B'), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('reduced motion collapses durations to zero', (tester) async {
    late Duration resolved;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) {
            resolved = AppMotion.duration(context, AppMotion.standard);
            return const SizedBox();
          },
        ),
        reducedMotion: true,
      ),
    );
    expect(resolved, Duration.zero);
  });
}
