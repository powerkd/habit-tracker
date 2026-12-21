import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/backup/backup_file_gateway.dart';
import 'package:habit_tracker/core/backup/backup_service.dart';
import 'package:habit_tracker/core/backup/platform_backup_file_gateway.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(appDatabaseProvider));
});

/// Platform share-sheet / file-picker access. Tests override with a
/// fake.
final backupFileGatewayProvider = Provider<BackupFileGateway>((ref) {
  return PlatformBackupFileGateway();
});

/// Clock for the export file name. Tests pin a fixed time.
final backupClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

/// `habit-tracker-backup-20261214-1530.json` for [time] (local).
String backupFileName(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  final date = '${time.year}${two(time.month)}${two(time.day)}';
  return 'habit-tracker-backup-$date-${two(time.hour)}${two(time.minute)}.json';
}

enum ExportResult { shared, dismissed, failed, busy }

enum ImportConfirmResult { restored, failed, busy }

/// Why picking/decoding a backup failed, for localized messages.
enum BackupErrorKind {
  invalidFile,
  unsupportedVersion,
  unreadableFile,
  unknown,
}

class BackupFailure {
  const BackupFailure(this.kind, {this.version});

  final BackupErrorKind kind;

  /// Unsupported format version, when [kind] is unsupportedVersion.
  final int? version;
}

/// Outcome of picking a backup file: nothing is imported yet, the UI
/// confirms with the preview first.
sealed class ImportPickResult {
  const ImportPickResult();
}

class ImportPickCancelled extends ImportPickResult {
  const ImportPickCancelled();
}

class ImportPickBusy extends ImportPickResult {
  const ImportPickBusy();
}

class ImportPickReady extends ImportPickResult {
  const ImportPickReady(this.data);

  /// Fully validated backup, ready for the confirmation summary.
  final BackupData data;
}

class ImportPickFailed extends ImportPickResult {
  const ImportPickFailed(this.failure);

  final BackupFailure failure;
}

class BackupState {
  const BackupState({this.isWorking = false, this.lastExportFileName});

  /// True while exporting, picking, or importing; rows disable and
  /// repeat taps are ignored.
  final bool isWorking;

  /// File name of the most recent successful export this session,
  /// for the desktop "exported to …" confirmation.
  final String? lastExportFileName;

  BackupState copyWith({bool? isWorking, String? lastExportFileName}) =>
      BackupState(
        isWorking: isWorking ?? this.isWorking,
        lastExportFileName: lastExportFileName ?? this.lastExportFileName,
      );
}

/// Orchestrates backup export/import for the settings page.
///
/// Import is two-step: [pickImport] reads and fully validates the
/// file without touching current data, then [confirmImport] performs
/// the whole-replace restore and refreshes appearance settings and
/// reminder notifications to match the restored data.
class BackupController extends Notifier<BackupState> {
  @override
  BackupState build() => const BackupState();

  Future<ExportResult> exportBackup({Rect? sharePositionOrigin}) async {
    if (state.isWorking) return ExportResult.busy;
    state = state.copyWith(isWorking: true);
    try {
      final json = await ref.read(backupServiceProvider).exportBackup();
      final now = ref.read(backupClockProvider)();
      final fileName = backupFileName(now);
      final shared = await ref
          .read(backupFileGatewayProvider)
          .shareBackupFile(
            fileName: fileName,
            contents: json,
            sharePositionOrigin: sharePositionOrigin,
          );
      if (shared) {
        // Persist freshness for Settings → Backup ("last export")
        // and remember the name for the success confirmation.
        state = state.copyWith(lastExportFileName: fileName);
        ref
            .read(settingsControllerProvider.notifier)
            .recordExport(now.millisecondsSinceEpoch);
      }
      return shared ? ExportResult.shared : ExportResult.dismissed;
    } on Object {
      return ExportResult.failed;
    } finally {
      state = state.copyWith(isWorking: false);
    }
  }

  Future<ImportPickResult> pickImport() async {
    if (state.isWorking) return const ImportPickBusy();
    state = state.copyWith(isWorking: true);
    try {
      final contents = await ref
          .read(backupFileGatewayProvider)
          .pickBackupContents();
      if (contents == null) return const ImportPickCancelled();
      return ImportPickReady(BackupCodec.decode(contents));
    } on BackupFileException {
      return const ImportPickFailed(
        BackupFailure(BackupErrorKind.unreadableFile),
      );
    } on BackupFormatException catch (error) {
      return ImportPickFailed(
        BackupFailure(
          error.error == BackupFormatError.unsupportedVersion
              ? BackupErrorKind.unsupportedVersion
              : BackupErrorKind.invalidFile,
          version: error.version,
        ),
      );
    } on Object {
      return const ImportPickFailed(BackupFailure(BackupErrorKind.unknown));
    } finally {
      state = state.copyWith(isWorking: false);
    }
  }

  Future<ImportConfirmResult> confirmImport(BackupData data) async {
    if (state.isWorking) return ImportConfirmResult.busy;
    state = state.copyWith(isWorking: true);
    try {
      final habits = ref.read(habitRepositoryProvider);
      final oldIds = (await habits.getHabits()).map((h) => h.id).toSet();
      await ref.read(backupServiceProvider).importData(data);
      // Data is replaced from here on; refresh failures must not
      // report the restore as failed. Appearance reloads on next
      // launch and reminders refresh on resume if these hiccup.
      try {
        await ref.read(settingsControllerProvider.notifier).reloadFromStorage();
        final coordinator = ref.read(reminderCoordinatorProvider);
        final restoredIds = data.habits.map((h) => h.id).toSet();
        for (final staleId in oldIds.difference(restoredIds)) {
          await coordinator.cancelHabit(staleId);
        }
        await coordinator.refreshAll();
      } on Object {
        // Best effort only; see above.
      }
      return ImportConfirmResult.restored;
    } on Object {
      return ImportConfirmResult.failed;
    } finally {
      state = state.copyWith(isWorking: false);
    }
  }
}

final backupControllerProvider =
    NotifierProvider<BackupController, BackupState>(BackupController.new);
