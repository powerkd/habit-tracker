import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/backup/auto_backup.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart'
    show isWindowsPlatform;
import 'package:habit_tracker/features/settings/application/backup_controller.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';

final autoBackupServiceProvider = Provider<AutoBackupService>((ref) {
  return AutoBackupService(ref.watch(backupServiceProvider));
});

class AutoBackupState {
  const AutoBackupState({this.isWorking = false, this.syncCandidate});

  final bool isWorking;

  /// A newer backup found in the sync folder. The shell prompts
  /// once per candidate; importing is always explicit.
  final SyncCandidate? syncCandidate;

  AutoBackupState copyWith({
    bool? isWorking,
    SyncCandidate? syncCandidate,
    bool clearSyncCandidate = false,
  }) {
    return AutoBackupState(
      isWorking: isWorking ?? this.isWorking,
      syncCandidate: clearSyncCandidate
          ? null
          : syncCandidate ?? this.syncCandidate,
    );
  }
}

/// Runs scheduled auto backup and folder-sync detection while the
/// app is alive (including minimized to tray). Checks on start
/// and hourly; failures are recorded quietly in settings, never
/// as modal errors. Windows-first: a no-op on mobile, where
/// folder access is sandboxed.
class AutoBackupController extends Notifier<AutoBackupState> {
  Timer? _timer;

  @override
  AutoBackupState build() {
    if (isWindowsPlatform) {
      _timer = Timer.periodic(
        const Duration(hours: 1),
        (_) => unawaited(check()),
      );
      ref.onDispose(() => _timer?.cancel());
      // First check shortly after start so the shell can prompt.
      Timer(const Duration(seconds: 3), () => unawaited(check()));
    }
    return const AutoBackupState();
  }

  /// Scheduled check: write if due, then look for a newer backup
  /// from another device in the same folder.
  Future<void> check() async {
    final settings = ref.read(settingsControllerProvider);
    final directory = settings.autoBackupDirectory;
    if (directory == null || directory.isEmpty) return;
    if (settings.autoBackupEnabled &&
        AutoBackupService.isDue(
          lastAutoBackupAt: settings.lastAutoBackupAt,
          frequency: settings.autoBackupFrequency,
          now: DateTime.now(),
        )) {
      await runNow();
    }
    await scanSyncFolder();
  }

  /// Writes a backup immediately (also used by "Back up now").
  /// Returns true on success.
  Future<bool> runNow() async {
    final settings = ref.read(settingsControllerProvider);
    final directory = settings.autoBackupDirectory;
    if (directory == null || directory.isEmpty || state.isWorking) {
      return false;
    }
    state = state.copyWith(isWorking: true);
    try {
      await ref
          .read(autoBackupServiceProvider)
          .writeBackup(
            directory: directory,
            retention: settings.autoBackupRetention,
          );
      ref
          .read(settingsControllerProvider.notifier)
          .recordAutoBackup(at: DateTime.now().millisecondsSinceEpoch);
      return true;
    } on Object catch (error) {
      ref
          .read(settingsControllerProvider.notifier)
          .recordAutoBackup(error: '$error');
      return false;
    } finally {
      state = state.copyWith(isWorking: false);
    }
  }

  Future<void> scanSyncFolder() async {
    final settings = ref.read(settingsControllerProvider);
    final directory = settings.autoBackupDirectory;
    if (directory == null || directory.isEmpty) return;
    try {
      final candidate = await ref
          .read(autoBackupServiceProvider)
          .scanForNewerBackup(
            directory: directory,
            lastAutoBackupAt: settings.lastAutoBackupAt,
            lastImportedBackupAt: settings.lastImportedBackupAt,
            dismissedKey: settings.syncDismissedKey,
          );
      if (candidate != null && candidate.key != state.syncCandidate?.key) {
        state = state.copyWith(syncCandidate: candidate);
      }
    } on Object {
      // Folder unavailable (drive unplugged etc.): stay quiet.
    }
  }

  /// User chose "Later": hide the prompt for this session only;
  /// it may reappear next launch.
  void postponeSyncPrompt() {
    state = state.copyWith(clearSyncCandidate: true);
  }

  /// User chose to never be prompted about this exact file again.
  void dismissSyncCandidate() {
    final candidate = state.syncCandidate;
    if (candidate != null) {
      ref
          .read(settingsControllerProvider.notifier)
          .setSyncDismissedKey(candidate.key);
    }
    state = state.copyWith(clearSyncCandidate: true);
  }

  /// Explicit whole-replace import of the prompted backup.
  /// Returns true on success. Device-local settings (including
  /// the folder itself) are preserved by [BackupService].
  Future<bool> importSyncCandidate() async {
    final candidate = state.syncCandidate;
    if (candidate == null || state.isWorking) return false;
    state = state.copyWith(isWorking: true);
    try {
      await ref.read(backupServiceProvider).importData(candidate.data);
      await ref.read(settingsControllerProvider.notifier).reloadFromStorage();
      ref
          .read(settingsControllerProvider.notifier)
          .setLastImportedBackupAt(candidate.exportedAtMs);
      state = state.copyWith(isWorking: false, clearSyncCandidate: true);
      return true;
    } on Object {
      state = state.copyWith(isWorking: false);
      return false;
    }
  }
}

final autoBackupControllerProvider =
    NotifierProvider<AutoBackupController, AutoBackupState>(
      AutoBackupController.new,
    );
