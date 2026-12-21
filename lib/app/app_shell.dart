// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, LogicalKeyboardKey, SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/command_palette_dialog.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/app/glass_sidebar.dart';
import 'package:habit_tracker/app/glass_tab_bar.dart';
import 'package:habit_tracker/app/shell_state.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/presentation/focus_page.dart';
import 'package:habit_tracker/features/habits/presentation/habits_page.dart';
import 'package:habit_tracker/features/review/presentation/review_page.dart';
import 'package:habit_tracker/features/settings/presentation/settings_page.dart';
import 'package:habit_tracker/app/tray_mini_panel.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart'
    show isWindowsPlatform;
import 'package:habit_tracker/features/quick_capture/presentation/quick_capture_dialog.dart';
import 'package:habit_tracker/features/settings/application/auto_backup_controller.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:window_manager/legacy.dart';

/// Adaptive shell: bottom floating glass tab bar (iOS 26 style)
/// on narrow windows, left glass sidebar on wide (desktop)
/// windows. Content scrolls under the chrome. Each destination
/// keeps its own navigator so pushed pages stay inside it, as
/// with CupertinoTabScaffold. Desktop shortcuts: Ctrl+1/Ctrl+2
/// switch destinations, Ctrl+N starts a new habit, Ctrl+F jumps
/// to focus, Esc goes back.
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
  bool _paletteOpen = false;
  bool _tabBarMinimized = false;
  final _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Global handler: focus-based shortcuts break when the
    // IndexedStack hides the focused destination.
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    unawaited(_refreshReminders());
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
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
      onTap: (payload) {
        // Payloads: habit id, `todo:<id>`, `countdown:<id>`.
        if (payload.startsWith('todo:')) {
          _selectTab(0);
        } else if (payload.startsWith('countdown:')) {
          _selectTab(1);
        } else {
          setState(() => _index = 0);
          ref.read(pendingHabitDetailProvider.notifier).open(payload);
        }
      },
      // The notification's check-in button records the check-in
      // directly (and reschedules the reminder) without opening
      // the detail page.
      onCheckIn: (habitId) {
        setState(() => _index = 0);
        unawaited(ref.read(habitActionsProvider).increment(habitId));
      },
    );
    await coordinator.refreshAll();
  }

  /// iOS 26 tab bar minimize: scrolling down shrinks the bar to a
  /// compact pill; scrolling up or reaching the top restores it.
  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final atTop = notification.metrics.pixels <= 8;
    final minimized =
        !atTop && notification.direction == ScrollDirection.reverse
        ? true
        : atTop || notification.direction == ScrollDirection.forward
        ? false
        : _tabBarMinimized;
    if (minimized != _tabBarMinimized) {
      setState(() => _tabBarMinimized = minimized);
    }
    return false;
  }

  /// Ctrl+1/Ctrl+2/Ctrl+N/Esc, scoped away from modal routes
  /// (form dialog/sheet handle their own Escape and text input).
  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    // Ctrl+K / Cmd+K opens the command palette from anywhere,
    // including while a text field has focus; pressing it again
    // while open closes it.
    final keyboard0 = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyK &&
        (keyboard0.isControlPressed || keyboard0.isMetaPressed)) {
      if (_paletteOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      } else if (!ref.read(trayPanelProvider)) {
        _paletteOpen = true;
        unawaited(
          showCommandPalette(context).whenComplete(() => _paletteOpen = false),
        );
      }
      return true;
    }
    if (Navigator.of(context, rootNavigator: true).canPop()) return false;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _onSystemBack(fromEscape: true);
      return true;
    }
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.isControlPressed && !keyboard.isMetaPressed) {
      return false;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.digit1:
        _onTabTap(0);
      case LogicalKeyboardKey.digit2:
        _onTabTap(1);
      case LogicalKeyboardKey.digit3:
        _onTabTap(2);
      case LogicalKeyboardKey.digit4:
        _onTabTap(3);
      case LogicalKeyboardKey.keyF:
        _onTabTap(1);
      case LogicalKeyboardKey.keyR:
        _onTabTap(2);
      case LogicalKeyboardKey.keyN:
        if (_index != 0) _selectTab(0);
        ref.read(newHabitRequestProvider.notifier).request();
      default:
        return false;
    }
    return true;
  }

  void _selectTab(int index) {
    setState(() {
      _index = index;
      _tabBarMinimized = false;
    });
    ref.read(activeDestinationProvider.notifier).select(index);
  }

  void _onTabTap(int index) {
    if (index == _index) {
      // Re-tapping the current tab pops it back to its root, iOS-style.
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    _selectTab(index);
  }

  /// System back pops the current tab's navigator first. On
  /// desktop, Escape does the same and never exits the app.
  void _onSystemBack({bool fromEscape = false}) {
    final navigator = _navigatorKeys[_index].currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    } else if (!fromEscape) {
      unawaited(SystemNavigator.pop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = isWideLayout(context);
    // Keep the focus timer ticking (and completing) even when
    // another destination is visible or the window is in the tray.
    ref.watch(focusTimerProvider);
    // Auto backup / folder-sync checks run while alive (tray too).
    ref.watch(autoBackupControllerProvider);
    ref.listen(quickCaptureRequestProvider, (_, request) {
      if (request == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        ref.read(quickCaptureRequestProvider.notifier).clear();
        if (!mounted) return;
        await showQuickCaptureDialog(context);
        // Summoned from the tray: go back there after capture.
        if (request.wasHidden && isWindowsPlatform && mounted) {
          try {
            await windowManager.hide();
          } on Object {
            // Leaving the window up is harmless.
          }
        }
      });
    });
    ref.listen(
      autoBackupControllerProvider.select((s) => s.syncCandidate?.key),
      (_, key) {
        if (key == null) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_promptSyncImport());
        });
      },
    );
    if (ref.watch(trayPanelProvider)) {
      return const TrayMiniPanel();
    }
    ref.listen(shellTabRequestProvider, (_, index) {
      if (index == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(shellTabRequestProvider.notifier).clear();
        if (mounted) _selectTab(index);
      });
    });
    final items = [
      GlassTabItem(
        icon: CupertinoIcons.check_mark_circled,
        label: l10n.habitsTab,
      ),
      GlassTabItem(icon: CupertinoIcons.timer, label: l10n.focusTab),
      GlassTabItem(
        icon: CupertinoIcons.chart_bar_square,
        label: l10n.reviewTab,
      ),
      GlassTabItem(icon: CupertinoIcons.settings, label: l10n.settingsTab),
    ];
    final content = NotificationListener<UserScrollNotification>(
      onNotification: _onScroll,
      child: _AnimatedDestinationStack(
        index: _index,
        children: [
          _tabNavigator(0, const HabitsPage()),
          _tabNavigator(1, const FocusPage()),
          _tabNavigator(2, const ReviewPage()),
          _tabNavigator(3, const SettingsPage()),
        ],
      ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onSystemBack();
      },
      child: Stack(
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSidebar(
                  items: items,
                  currentIndex: _index,
                  onTap: _onTabTap,
                ),
                Expanded(child: content),
              ],
            )
          else
            content,
          Positioned(
            left: wide ? GlassSidebar.width : 0,
            right: 0,
            top: 0,
            child: const GlassScrollEdge(
              edge: VerticalDirection.up,
              height: 72,
            ),
          ),
          if (!wide) ...[
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassScrollEdge(edge: VerticalDirection.down, height: 120),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassTabBar(
                minimized: _tabBarMinimized,
                currentIndex: _index,
                onTap: _onTabTap,
                items: items,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Folder-sync prompt: a newer backup exists in the chosen
  /// folder. Importing is explicit and whole-replace; "Later"
  /// re-prompts next launch, dismiss silences this exact file.
  Future<void> _promptSyncImport() async {
    final candidate = ref.read(autoBackupControllerProvider).syncCandidate;
    if (candidate == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMd(l10n.localeName)
        .add_Hm()
        .format(candidate.data.exportedAt.toLocal());
    final choice = await showCupertinoDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.syncPromptTitle),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.syncPromptBody(
              candidate.fileName,
              date,
              candidate.data.habits.length,
            ),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop('dismiss'),
            child: Text(l10n.syncPromptDismiss),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop('later'),
            child: Text(l10n.syncPromptLater),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop('import'),
            child: Text(l10n.syncPromptImport),
          ),
        ],
      ),
    );
    if (!mounted) return;
    final controller = ref.read(autoBackupControllerProvider.notifier);
    switch (choice) {
      case 'dismiss':
        controller.dismissSyncCandidate();
      case 'import':
        final ok = await controller.importSyncCandidate();
        if (!mounted) return;
        await showCupertinoDialog<void>(
          context: context,
          builder: (dialogContext) => CupertinoAlertDialog(
            content: Text(ok ? l10n.syncImported : l10n.syncImportFailed),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.done),
              ),
            ],
          ),
        );
      default:
        controller.postponeSyncPrompt();
    }
  }

  Widget _tabNavigator(int index, Widget page) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) =>
          CupertinoPageRoute<void>(settings: settings, builder: (_) => page),
    );
  }
}

/// IndexedStack with a calm crossfade + slight rise between
/// destinations. Both stay mounted (scroll positions and pushed
/// pages survive); the outgoing one goes offstage once the fade
/// finishes so it never intercepts touches, semantics, or
/// finders while hidden.
class _AnimatedDestinationStack extends StatefulWidget {
  const _AnimatedDestinationStack({
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<_AnimatedDestinationStack> createState() =>
      _AnimatedDestinationStackState();
}

class _AnimatedDestinationStackState extends State<_AnimatedDestinationStack> {
  final Set<int> _visible = {};
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _visible.add(widget.index);
  }

  @override
  void didUpdateWidget(_AnimatedDestinationStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _visible
      ..add(oldWidget.index)
      ..add(widget.index);
    _hideTimer?.cancel();
    final duration = AppMotion.duration(context, AppMotion.standard);
    if (duration == Duration.zero) {
      _visible.remove(oldWidget.index);
    } else {
      _hideTimer = Timer(duration, () {
        if (mounted) {
          setState(() => _visible.remove(oldWidget.index));
        }
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.duration(context, AppMotion.standard);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: !_visible.contains(i),
            child: IgnorePointer(
              ignoring: i != widget.index,
              child: ExcludeSemantics(
                excluding: i != widget.index,
                child: AnimatedOpacity(
                  opacity: i == widget.index ? 1 : 0,
                  duration: duration,
                  curve: AppMotion.standardCurve,
                  child: AnimatedSlide(
                    offset: i == widget.index
                        ? Offset.zero
                        : const Offset(0, 0.012),
                    duration: duration,
                    curve: AppMotion.enter,
                    child: widget.children[i],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
