import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
});

/// Settings loaded before the first frame (see main). Defaults when not
/// overridden, e.g. in tests.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

/// Holds the current [AppSettings] and persists every change through
/// the [SettingsRepository]. Persistence failures are swallowed so a
/// storage hiccup never blocks changing the appearance; the in-memory
/// state remains the source of truth for the session.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  void setThemeMode(AppThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _persist();
  }

  void setAccentColor(AccentColor color) {
    state = state.copyWith(accentColor: color);
    _persist();
  }

  void setLanguage(AppLanguage language) {
    state = state.copyWith(language: language);
    _persist();
  }

  void setCloseToTray(bool value) {
    state = state.copyWith(closeToTray: value);
    _persist();
  }

  void setLaunchAtStartup(bool value) {
    state = state.copyWith(launchAtStartup: value);
    _persist();
  }

  void setHotkeyEnabled(bool value) {
    state = state.copyWith(hotkeyEnabled: value);
    _persist();
  }

  void setQuickCaptureHotkey(String encoded) {
    state = state.copyWith(quickCaptureHotkey: encoded);
    _persist();
  }

  void setAutoBackupEnabled(bool value) {
    state = state.copyWith(autoBackupEnabled: value);
    _persist();
  }

  void setAutoBackupFrequency(AutoBackupFrequency value) {
    state = state.copyWith(autoBackupFrequency: value);
    _persist();
  }

  void setAutoBackupRetention(int value) {
    state = state.copyWith(autoBackupRetention: value);
    _persist();
  }

  void setAutoBackupDirectory(String? path) {
    state = path == null
        ? state.copyWith(clearAutoBackupDirectory: true)
        : state.copyWith(autoBackupDirectory: path);
    _persist();
  }

  /// Records an auto-backup outcome. [error] null clears the
  /// previous failure; [at] null keeps the last success time.
  void recordAutoBackup({int? at, String? error}) {
    state = state.copyWith(
      lastAutoBackupAt: at,
      lastAutoBackupError: error,
      clearLastAutoBackupError: error == null,
    );
    _persist();
  }

  void setSyncDismissedKey(String key) {
    state = state.copyWith(syncDismissedKey: key);
    _persist();
  }

  void setLastImportedBackupAt(int epochMs) {
    state = state.copyWith(lastImportedBackupAt: epochMs);
    _persist();
  }

  void recordExport(int epochMs) {
    state = state.copyWith(lastExportAt: epochMs);
    _persist();
  }

  void markOnboardingSeen() {
    if (state.onboardingSeen) return;
    state = state.copyWith(onboardingSeen: true);
    _persist();
  }

  void setListPaneWidth(double width) {
    final clamped = width.clamp(280, 520).toDouble();
    if (clamped == state.listPaneWidth) return;
    state = state.copyWith(listPaneWidth: clamped);
    _persist();
  }

  /// Re-reads persisted settings into state, e.g. after a backup
  /// restore replaced the settings table. Does not persist — storage
  /// is already the source of truth here.
  Future<void> reloadFromStorage() async {
    state = await ref.read(settingsRepositoryProvider).load();
  }

  void _persist() {
    unawaited(
      ref
          .read(settingsRepositoryProvider)
          .save(state)
          .catchError((Object _) {}),
    );
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
