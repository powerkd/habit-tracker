// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Legacy APIs are the stable, documented surface of these leanflutter
// packages; the native-API rewrite is still settling.
import 'package:launch_at_startup/legacy.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tray_manager/legacy.dart';
import 'package:window_manager/legacy.dart';

import 'package:habit_tracker/app/shell_state.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/desktop/hotkey_config.dart';
import 'package:habit_tracker/core/desktop/hotkey_gateway.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart'
    show isWindowsPlatform;
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Pure helper for the tray menu's remaining-count label, split out
/// for unit tests.
String trayRemainingLabel({
  required int remaining,
  required String allDone,
  required String Function(int count) remainingText,
}) => remaining <= 0 ? allDone : remainingText(remaining);

/// Live global-hotkey registration status for Settings feedback.
class HotkeyStatusController extends Notifier<HotkeyStatus> {
  @override
  HotkeyStatus build() => HotkeyStatus.unavailable;
  void set(HotkeyStatus value) => state = value;
}

final hotkeyStatusProvider =
    NotifierProvider<HotkeyStatusController, HotkeyStatus>(
      HotkeyStatusController.new,
    );

/// Windows desktop integration: system tray, close-to-tray,
/// launch-at-startup sync, and window bounds persistence.
///
/// A no-op wrapper on every other platform, so mobile behavior is
/// unchanged. All plugin calls are best-effort: a tray/window
/// failure must never break habit tracking.
class DesktopIntegration extends ConsumerStatefulWidget {
  const DesktopIntegration({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DesktopIntegration> createState() => _DesktopIntegrationState();
}

class _DesktopIntegrationState extends ConsumerState<DesktopIntegration>
    with TrayListener, WindowListener {
  bool _ready = false;
  bool _quitting = false;
  Timer? _boundsSaveTimer;
  int? _lastRemaining;
  String? _lastTraySignature;
  String? _lastLocale;
  String? _lastFocusSignature;
  final HotkeyGateway _hotkeyGateway = HotkeyGateway();
  Rect? _boundsBeforePanel;
  bool _panelVisible = false;

  @override
  void initState() {
    super.initState();
    if (isWindowsPlatform) unawaited(_init());
  }

  @override
  void dispose() {
    _boundsSaveTimer?.cancel();
    if (isWindowsPlatform && _ready) {
      trayManager.removeListener(this);
      windowManager.removeListener(this);
      unawaited(_hotkeyGateway.unregister());
    }
    super.dispose();
  }

  Future<void> _init() async {
    try {
      await windowManager.ensureInitialized();
      windowManager.addListener(this);
      await windowManager.setPreventClose(true);
      await _restoreWindowBounds();
      trayManager.addListener(this);
      await trayManager.setIcon(await _trayIconPath());
      await trayManager.setToolTip('Daymark');
      _ready = true;
      await _refreshTrayMenu();
      await _syncAutostartFromOs();
      _hotkeyGateway.setHandler(() => unawaited(_onHotkeyPressed()));
      await _applyHotkey();
    } on Object catch (error) {
      debugPrint('Desktop integration init failed: $error');
    }
  }

  // --- Tray ---

  Future<String> _trayIconPath() async {
    // No binary icon asset is committed to the repo, so draw the
    // Daymark "Horizon" tray icon at runtime, matching
    // assets/icon.svg: deep ink rounded square, off-white horizon
    // line, muted terracotta half-sun, faint reflections.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 64.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 2, size - 4, size - 4),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFF232A33),
    );
    const horizonY = size * 0.55;
    // Terracotta half-sun resting on the horizon.
    canvas.drawArc(
      Rect.fromCircle(
        center: const Offset(size / 2, horizonY),
        radius: size * 0.085,
      ),
      3.141592653589793,
      3.141592653589793,
      true,
      Paint()..color = const Color(0xFFC99A68),
    );
    // Off-white horizon line.
    canvas.drawRect(
      const Rect.fromLTWH(
        size * 0.25,
        horizonY - size * 0.007,
        size * 0.5,
        size * 0.014,
      ),
      Paint()..color = const Color(0xFFD8D2C8),
    );
    // Faint reflection lines below.
    for (final (y, half, opacity) in [
      (0.628, 0.062, 0.55),
      (0.678, 0.038, 0.38),
    ]) {
      canvas.drawRect(
        Rect.fromLTWH(
          size * (0.5 - half),
          size * y - size * 0.007,
          size * half * 2,
          size * 0.014,
        ),
        Paint()..color = Color(0xFF78808A).withValues(alpha: opacity),
      );
    }
    final image = await recorder.endRecording().toImage(64, 64);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}\\habit_tracker_tray.png');
    await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
    return file.path;
  }

  Future<void> _refreshTrayMenu() async {
    if (!_ready || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final remaining = _remainingToday();
    _lastRemaining = remaining;
    _lastTraySignature = _traySignature();
    _lastLocale = l10n.localeName;
    final status = trayRemainingLabel(
      remaining: remaining,
      allDone: l10n.trayAllDone,
      remainingText: l10n.trayRemaining,
    );
    try {
      // Hovering the tray icon shows today's status directly.
      final focusLabel = _focusLabel(l10n);
      await trayManager.setToolTip(
        focusLabel == null
            ? 'Daymark — $status'
            : 'Daymark — $status · $focusLabel',
      );
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: 'remaining', label: status, disabled: true),
            ..._focusMenuItems(l10n),
            MenuItem.separator(),
            // Check in without opening the window.
            for (final progress in _incompleteToday())
              MenuItem(
                key: 'checkin:${progress.habit.id}',
                label: l10n.trayCheckInHabit(progress.habit.name),
              ),
            if (_incompleteToday().isNotEmpty) MenuItem.separator(),
            MenuItem(
              key: 'quick-capture',
              label:
                  '${l10n.trayQuickCapture} (${HotkeyConfig.parseOrDefault(ref.read(settingsControllerProvider).quickCaptureHotkey).label})',
            ),
            MenuItem(key: 'mini-panel', label: l10n.trayMiniPanel),
            MenuItem(key: 'new', label: l10n.trayNewHabit),
            MenuItem(key: 'open', label: l10n.trayOpen),
            MenuItem(key: 'quit', label: l10n.trayQuit),
          ],
        ),
      );
    } on Object catch (error) {
      debugPrint('Tray menu update failed: $error');
    }
  }

  String? _focusLabel(AppLocalizations l10n) {
    final timer = ref.read(focusTimerProvider);
    if (timer.session == null) return null;
    final remaining = formatFocusRemaining(timer.remainingSeconds);
    return timer.isPaused
        ? l10n.trayFocusPaused(remaining)
        : l10n.trayFocusRemaining(remaining);
  }

  List<MenuItem> _focusMenuItems(AppLocalizations l10n) {
    final timer = ref.read(focusTimerProvider);
    if (timer.session == null) {
      return [MenuItem(key: 'focus-start-25', label: l10n.trayStartFocus25)];
    }
    return [
      MenuItem(key: 'focus-status', label: _focusLabel(l10n), disabled: true),
      MenuItem(
        key: timer.isPaused ? 'focus-resume' : 'focus-pause',
        label: timer.isPaused ? l10n.focusResume : l10n.focusPause,
      ),
    ];
  }

  List<HabitDayProgress> _incompleteToday() {
    final today = ref.read(todayHabitsProvider);
    return today.maybeWhen(
      data: (habits) => habits.where((h) => !h.isComplete).toList(),
      orElse: () => const [],
    );
  }

  /// Incomplete habit ids + counts, so the menu refreshes when a
  /// check-in changes progress even if the remaining count of
  /// habits stays the same.
  String _traySignature() => _incompleteToday()
      .map((progress) => '${progress.habit.id}:${progress.count}')
      .join(',');

  int _remainingToday() {
    final today = ref.read(todayHabitsProvider);
    return today.maybeWhen(
      data: (habits) => habits.where((h) => !h.isComplete).length,
      orElse: () => 0,
    );
  }

  Future<void> _showWindow() async {
    try {
      await windowManager.show();
      await windowManager.focus();
    } on Object catch (error) {
      debugPrint('Showing window failed: $error');
    }
  }

  Future<void> _quit() async {
    _quitting = true;
    await _saveWindowBounds();
    try {
      await trayManager.destroy();
    } on Object {
      // Exiting anyway.
    }
    await windowManager.destroy();
  }

  @override
  void onTrayIconMouseDown() => unawaited(_toggleMiniPanel());

  /// Left-click toggles the compact mini panel: the same window
  /// shrinks to ~360x540 at the bottom-right, always on top, and
  /// hides on blur. "Open Daymark" restores the saved bounds.
  Future<void> _toggleMiniPanel() async {
    if (_panelVisible) {
      await _hideMiniPanel();
      return;
    }
    try {
      _boundsBeforePanel = await windowManager.getBounds();
      final display = ui.PlatformDispatcher.instance.views.first.display;
      final logical = display.size / display.devicePixelRatio;
      const panelSize = Size(360, 540);
      ref.read(trayPanelProvider.notifier).set(true);
      _panelVisible = true;
      await windowManager.setAlwaysOnTop(true);
      await windowManager.setBounds(
        Rect.fromLTWH(
          logical.width - panelSize.width - 16,
          logical.height - panelSize.height - 64,
          panelSize.width,
          panelSize.height,
        ),
      );
      await windowManager.show();
      await windowManager.focus();
    } on Object catch (error) {
      debugPrint('Mini panel failed: $error');
      _panelVisible = false;
      ref.read(trayPanelProvider.notifier).set(false);
      await _showWindow();
    }
  }

  Future<void> _hideMiniPanel() async {
    _panelVisible = false;
    ref.read(trayPanelProvider.notifier).set(false);
    try {
      await windowManager.setAlwaysOnTop(false);
      await windowManager.hide();
      final bounds = _boundsBeforePanel;
      if (bounds != null) await windowManager.setBounds(bounds);
    } on Object catch (error) {
      debugPrint('Hiding mini panel failed: $error');
    }
  }

  /// Restores the full window from mini-panel mode.
  Future<void> _openFullWindow() async {
    _panelVisible = false;
    try {
      await windowManager.setAlwaysOnTop(false);
      final bounds = _boundsBeforePanel;
      if (bounds != null) await windowManager.setBounds(bounds);
    } on Object {
      // Fall through to showing whatever size we have.
    }
    await _showWindow();
  }

  // --- Global hotkey ---

  Future<void> _applyHotkey() async {
    if (!_ready) return;
    final settings = ref.read(settingsControllerProvider);
    if (!settings.hotkeyEnabled) {
      await _hotkeyGateway.unregister();
      ref.read(hotkeyStatusProvider.notifier).set(HotkeyStatus.disabled);
      return;
    }
    final config = HotkeyConfig.parseOrDefault(settings.quickCaptureHotkey);
    final ok = await _hotkeyGateway.register(config);
    if (!mounted) return;
    ref
        .read(hotkeyStatusProvider.notifier)
        .set(ok ? HotkeyStatus.registered : HotkeyStatus.conflict);
  }

  Future<void> _onHotkeyPressed() async {
    var wasHidden = true;
    try {
      wasHidden = !(await windowManager.isVisible()) || _panelVisible;
    } on Object {
      // Assume hidden; hiding again after capture is harmless.
    }
    if (_panelVisible) {
      _panelVisible = false;
      ref.read(trayPanelProvider.notifier).set(false);
      try {
        await windowManager.setAlwaysOnTop(false);
        final bounds = _boundsBeforePanel;
        if (bounds != null) await windowManager.setBounds(bounds);
      } on Object {
        // Show at panel size rather than not at all.
      }
    }
    await _showWindow();
    if (!mounted) return;
    ref
        .read(quickCaptureRequestProvider.notifier)
        .request(wasHidden: wasHidden);
  }

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final key = menuItem.key ?? '';
    if (key.startsWith('checkin:')) {
      unawaited(ref.read(habitActionsProvider).increment(key.substring(8)));
      return;
    }
    switch (key) {
      case 'quick-capture':
        unawaited(_onHotkeyPressed());
      case 'mini-panel':
        unawaited(_toggleMiniPanel());
      case 'focus-start-25':
        unawaited(
          ref.read(focusTimerProvider.notifier).start(plannedMinutes: 25),
        );
      case 'focus-pause':
        unawaited(ref.read(focusTimerProvider.notifier).pause());
      case 'focus-resume':
        unawaited(ref.read(focusTimerProvider.notifier).resume());
      case 'new':
        unawaited(_showWindow());
        ref.read(newHabitRequestProvider.notifier).request();
      case 'open':
        ref.read(trayPanelProvider.notifier).set(false);
        unawaited(_openFullWindow());
      case 'quit':
        unawaited(_quit());
    }
  }

  // --- Window ---

  @override
  void onWindowBlur() {
    if (_panelVisible) unawaited(_hideMiniPanel());
  }

  @override
  void onWindowClose() {
    if (_quitting) return;
    final closeToTray = ref.read(settingsControllerProvider).closeToTray;
    if (closeToTray) {
      unawaited(_saveWindowBounds());
      unawaited(windowManager.hide());
    } else {
      unawaited(_quit());
    }
  }

  @override
  void onWindowResized() => _scheduleBoundsSave();

  @override
  void onWindowMoved() => _scheduleBoundsSave();

  @override
  void onWindowMaximize() => _scheduleBoundsSave();

  @override
  void onWindowUnmaximize() => _scheduleBoundsSave();

  void _scheduleBoundsSave() {
    _boundsSaveTimer?.cancel();
    _boundsSaveTimer = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_saveWindowBounds()),
    );
  }

  static const _boundsKey = 'windowBounds';
  static const _maximizedKey = 'windowMaximized';

  Future<void> _saveWindowBounds() async {
    if (!_ready || _panelVisible) return;
    try {
      final database = ref.read(appDatabaseProvider);
      final maximized = await windowManager.isMaximized();
      await _putSetting(database, _maximizedKey, maximized.toString());
      if (!maximized) {
        final bounds = await windowManager.getBounds();
        await _putSetting(
          database,
          _boundsKey,
          '${bounds.left},${bounds.top},${bounds.width},${bounds.height}',
        );
      }
    } on Object catch (error) {
      debugPrint('Saving window bounds failed: $error');
    }
  }

  Future<void> _restoreWindowBounds() async {
    try {
      final database = ref.read(appDatabaseProvider);
      final rows = await database.select(database.settings).get();
      final values = {for (final row in rows) row.key: row.value};
      final parts = values[_boundsKey]?.split(',').map(double.tryParse);
      if (parts != null && parts.length == 4 && parts.every((p) => p != null)) {
        final list = parts.cast<double>().toList();
        // Ignore implausible sizes (e.g. from a disconnected monitor
        // the runner already clamped); width/height sanity only.
        if (list[2] >= 420 && list[3] >= 420) {
          await windowManager.setBounds(
            Rect.fromLTWH(list[0], list[1], list[2], list[3]),
          );
        }
      }
      if (values[_maximizedKey] == 'true') {
        await windowManager.maximize();
      }
    } on Object catch (error) {
      debugPrint('Restoring window bounds failed: $error');
    }
  }

  Future<void> _putSetting(AppDatabase database, String key, String value) {
    return database
        .into(database.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }

  // --- Autostart ---

  void _setupAutostart() {
    // Registry Run value name stays the pre-rename "Habit Tracker"
    // so existing autostart entries keep syncing after the Daymark
    // rename; it is not user-visible. The installer matches this.
    launchAtStartup.setup(
      appName: 'Habit Tracker',
      appPath: Platform.resolvedExecutable,
    );
  }

  /// The OS is the source of truth at startup (the installer can
  /// also create the autostart entry); reflect it in settings.
  Future<void> _syncAutostartFromOs() async {
    try {
      _setupAutostart();
      final enabled = await launchAtStartup.isEnabled();
      if (!mounted) return;
      final settings = ref.read(settingsControllerProvider);
      if (settings.launchAtStartup != enabled) {
        ref
            .read(settingsControllerProvider.notifier)
            .setLaunchAtStartup(enabled);
      }
    } on Object catch (error) {
      debugPrint('Autostart sync failed: $error');
    }
  }

  Future<void> _applyAutostart(bool enabled) async {
    try {
      _setupAutostart();
      if (enabled) {
        await launchAtStartup.enable();
      } else {
        await launchAtStartup.disable();
      }
    } on Object catch (error) {
      debugPrint('Autostart change failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isWindowsPlatform) {
      // Keep the tray menu's remaining count and language current,
      // and apply autostart toggles from settings.
      ref.listen(todayHabitsProvider, (_, _) {
        if (_ready &&
            (_remainingToday() != _lastRemaining ||
                _traySignature() != _lastTraySignature)) {
          unawaited(_refreshTrayMenu());
        }
      });
      ref.listen(focusTimerProvider, (_, timer) {
        if (!_ready) return;
        // Refresh the menu when the displayed minute or state
        // changes, not every second.
        final signature = timer.session == null
            ? 'none'
            : '${timer.session!.status.name}:${timer.remainingSeconds ~/ 60}';
        if (signature != _lastFocusSignature) {
          _lastFocusSignature = signature;
          unawaited(_refreshTrayMenu());
        }
      });
      ref.listen(
        settingsControllerProvider.select(
          (s) => (s.hotkeyEnabled, s.quickCaptureHotkey),
        ),
        (previous, next) {
          if (_ready && previous != null && previous != next) {
            unawaited(_applyHotkey());
            unawaited(_refreshTrayMenu());
          }
        },
      );
      ref.listen(trayPanelProvider, (previous, next) {
        // Panel's "Open Daymark" button flips this off.
        if (_ready && _panelVisible && !next) {
          unawaited(_openFullWindow());
        }
      });
      ref.listen(settingsControllerProvider.select((s) => s.launchAtStartup), (
        previous,
        next,
      ) {
        if (_ready && previous != null && previous != next) {
          unawaited(_applyAutostart(next));
        }
      });
      final locale = AppLocalizations.of(context).localeName;
      if (_ready && locale != _lastLocale) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(_refreshTrayMenu()),
        );
      }
    }
    return widget.child;
  }
}
