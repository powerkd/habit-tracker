import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/glass_tab_bar.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/presentation/habits_page.dart';
import 'package:habit_tracker/features/settings/presentation/settings_page.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Bottom tab shell with a floating glass tab bar (iOS 26 style);
/// content scrolls under it. Each tab keeps its own navigator so
/// pushed pages stay inside the tab, as with CupertinoTabScaffold.
///
/// Also owns reminder refresh on start/resume so pending
/// notifications track date, timezone, and completion changes, and
/// routes tapped reminders to the habit's detail page.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _index = 0;
  final _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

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
    // Tapping a reminder switches to the habits tab and opens that
    // habit's detail page (payload is the habit id).
    await coordinator.initialize(
      onTap: (habitId) {
        setState(() => _index = 0);
        ref.read(pendingHabitDetailProvider.notifier).open(habitId);
      },
    );
    await coordinator.refreshAll();
  }

  void _onTabTap(int index) {
    if (index == _index) {
      // Re-tapping the current tab pops it back to its root, iOS-style.
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _index = index);
  }

  /// System back pops the current tab's navigator first.
  void _onSystemBack() {
    final navigator = _navigatorKeys[_index].currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    } else {
      unawaited(SystemNavigator.pop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onSystemBack();
      },
      child: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: [
              _tabNavigator(0, const HabitsPage()),
              _tabNavigator(1, const SettingsPage()),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassTabBar(
              currentIndex: _index,
              onTap: _onTabTap,
              items: [
                GlassTabItem(
                  icon: CupertinoIcons.check_mark_circled,
                  label: l10n.habitsTab,
                ),
                GlassTabItem(
                  icon: CupertinoIcons.settings,
                  label: l10n.settingsTab,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabNavigator(int index, Widget page) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) =>
          CupertinoPageRoute<void>(settings: settings, builder: (_) => page),
    );
  }
}
