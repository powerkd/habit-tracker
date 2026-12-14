import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/features/habits/presentation/habits_page.dart';
import 'package:habit_tracker/features/settings/presentation/settings_page.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Bottom tab shell. Intentionally router-less for the scaffold stage;
/// navigation structure will be revisited when habit detail/statistics
/// pages land.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.check_mark_circled),
            label: l10n.habitsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.settings),
            label: l10n.settingsTab,
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return switch (index) {
          0 => const HabitsPage(),
          _ => const SettingsPage(),
        };
      },
    );
  }
}
