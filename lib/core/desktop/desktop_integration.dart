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

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart'
    show isWindowsPlatform;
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
  String? _lastLocale;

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
    } on Object catch (error) {
      debugPrint('Desktop integration init failed: $error');
    }
  }

  // --- Tray ---

  Future<String> _trayIconPath() async {
    // No binary icon asset is committed to the repo, so draw the
    // Daymark tray icon at runtime, matching assets/icon.svg:
    // blue-to-teal gradient rounded square, white check, amber dot.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 64.0;
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(size, size),
        const [Color(0xFF0A84FF), Color(0xFF12B5A5)],
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 2, size - 4, size - 4),
        const Radius.circular(14),
      ),
      paint,
    );
    canvas.drawCircle(
      const Offset(size * 0.735, size * 0.255),
      size * 0.052,
      Paint()..color = const Color(0xFFFFC24B),
    );
    final check = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.105
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size * 0.285, size * 0.545)
      ..lineTo(size * 0.44, size * 0.695)
      ..lineTo(size * 0.685, size * 0.415);
    canvas.drawPath(path, check);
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
    _lastLocale = l10n.localeName;
    try {
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(
              key: 'remaining',
              label: trayRemainingLabel(
                remaining: remaining,
                allDone: l10n.trayAllDone,
                remainingText: l10n.trayRemaining,
              ),
              disabled: true,
            ),
            MenuItem.separator(),
            MenuItem(key: 'open', label: l10n.trayOpen),
            MenuItem(key: 'quit', label: l10n.trayQuit),
          ],
        ),
      );
    } on Object catch (error) {
      debugPrint('Tray menu update failed: $error');
    }
  }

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
  void onTrayIconMouseDown() => unawaited(_showWindow());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        unawaited(_showWindow());
      case 'quit':
        unawaited(_quit());
    }
  }

  // --- Window ---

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
    if (!_ready) return;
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
        if (_ready && _remainingToday() != _lastRemaining) {
          unawaited(_refreshTrayMenu());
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
