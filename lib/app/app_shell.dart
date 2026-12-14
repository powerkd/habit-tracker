import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/presentation/habits_page.dart';
import 'package:habit_tracker/features/settings/presentation/settings_page.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Bottom tab shell. Intentionally router-less for now; navigation
/// structure will be revisited when habit detail/statistics pages
/// land. Also owns reminder refresh on start/resume so pending
/// notifications track date, timezone, and completion changes.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshReminders());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationPermissionProvider);
      unawaited(_refreshReminders());
    }
  }

  Future<void> _refreshReminders() async {
    final coordinator = ref.read(reminderCoordinatorProvider);
    // Tapping a reminder opens the app to the habits tab (the
    // default tab). Deep-linking to a specific habit is future work;
    // the payload is already the habit id.
    await coordinator.initialize(onTap: (_) {});
    await coordinator.refreshAll();
  }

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
