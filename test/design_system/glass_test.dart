import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/glass_tab_bar.dart';
import 'package:habit_tracker/design_system/glass.dart';

Widget _wrap(Widget child) => CupertinoApp(
  home: CupertinoPageScaffold(child: Center(child: child)),
);

void main() {
  testWidgets('minimized tab bar hides labels but stays tappable', (
    tester,
  ) async {
    var tapped = -1;
    await tester.pumpWidget(
      _wrap(
        GlassTabBar(
          minimized: true,
          currentIndex: 0,
          onTap: (i) => tapped = i,
          items: const [
            GlassTabItem(
              icon: CupertinoIcons.check_mark_circled,
              label: 'Habits',
            ),
            GlassTabItem(icon: CupertinoIcons.settings, label: 'Settings'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('glass-tab-1')));
    expect(tapped, 1);
  });

  testWidgets('expanded tab bar shows labels', (tester) async {
    await tester.pumpWidget(
      _wrap(
        GlassTabBar(
          currentIndex: 0,
          onTap: (_) {},
          items: const [
            GlassTabItem(
              icon: CupertinoIcons.check_mark_circled,
              label: 'Habits',
            ),
            GlassTabItem(icon: CupertinoIcons.settings, label: 'Settings'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('glass button scales up while pressed', (tester) async {
    await tester.pumpWidget(
      _wrap(GlassPillButton(label: 'Done', prominent: true, onPressed: () {})),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Done')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.scale, greaterThan(1));
    await gesture.up();
    await tester.pumpAndSettle();
    final restored = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(restored.scale, 1);
  });
}
