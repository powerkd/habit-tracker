import 'dart:io';

import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/core/backup/backup_service.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

/// Auto backup + local-folder sync detection.
///
/// Files written by auto backup are named
/// `daymark-backup-YYYYMMDD-HHmmss.json`. Rotation only ever
/// deletes files matching that exact pattern, so pointing the
/// folder at a synced drive (OneDrive / Google Drive / Dropbox)
/// can never delete unrelated user files.
///
/// Folder sync is prompt-only by design: when the newest backup
/// in the folder is newer than anything this device produced or
/// imported, the UI asks before importing. Nothing is ever
/// auto-overwritten.
class AutoBackupService {
  AutoBackupService(this._backupService, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final BackupService _backupService;
  final DateTime Function() _clock;

  static final RegExp fileNamePattern = RegExp(
    r'^daymark-backup-\d{8}-\d{6}\.json$',
  );

  static String fileNameFor(DateTime at) {
    String two(int v) => v.toString().padLeft(2, '0');
    final local = at.toLocal();
    return 'daymark-backup-${local.year}${two(local.month)}${two(local.day)}'
        '-${two(local.hour)}${two(local.minute)}${two(local.second)}.json';
  }

  static bool isAutoBackupFileName(String name) =>
      fileNamePattern.hasMatch(name);

  /// Whether a scheduled backup is due. A never-backed-up device
  /// is due immediately; afterwards daily means a new calendar
  /// day, weekly means 7 days elapsed.
  static bool isDue({
    required int? lastAutoBackupAt,
    required AutoBackupFrequency frequency,
    required DateTime now,
  }) {
    if (lastAutoBackupAt == null) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(lastAutoBackupAt);
    return switch (frequency) {
      AutoBackupFrequency.daily =>
        last.year != now.year || last.month != now.month || last.day != now.day,
      AutoBackupFrequency.weekly =>
        now.difference(last) >= const Duration(days: 7),
    };
  }

  /// Names to delete so only the [retention] newest auto backups
  /// remain. Only pattern-matching names are ever returned, and
  /// the timestamped names sort chronologically.
  static List<String> rotationDeletions(
    List<String> fileNames, {
    required int retention,
  }) {
    final backups = fileNames.where(isAutoBackupFileName).toList()..sort();
    if (backups.length <= retention) return const [];
    return backups.sublist(0, backups.length - retention);
  }

  /// Writes a fresh backup into [directory] and rotates old ones.
  /// Returns the written file. Throws on IO failure; the caller
  /// records the error quietly in settings.
  Future<File> writeBackup({
    required String directory,
    required int retention,
  }) async {
    final dir = Directory(directory);
    await dir.create(recursive: true);
    final contents = await _backupService.exportBackup();
    // Validate before writing: a backup that cannot be decoded
    // must never replace good ones in the rotation.
    BackupCodec.decode(contents);
    final target = File(
      '${dir.path}${Platform.pathSeparator}${fileNameFor(_clock())}',
    );
    // Write-then-rename so a sync client never sees a half file.
    final temp = File('${target.path}.tmp');
    await temp.writeAsString(contents, flush: true);
    await temp.rename(target.path);
    await _rotate(dir, retention: retention);
    return target;
  }

  Future<void> _rotate(Directory dir, {required int retention}) async {
    final names = <String>[];
    await for (final entity in dir.list()) {
      if (entity is File) {
        names.add(entity.uri.pathSegments.last);
      }
    }
    for (final name in rotationDeletions(names, retention: retention)) {
      try {
        await File('${dir.path}${Platform.pathSeparator}$name').delete();
      } on Object {
        // A locked/syncing file stays; next rotation retries.
      }
    }
  }

  /// Scans [directory] for the newest decodable Daymark backup
  /// (auto-backup naming or any `.json` the user dropped there is
  /// NOT considered — only our pattern, to avoid prompting on
  /// unrelated files). Returns null when none qualifies.
  Future<SyncCandidate?> scanForNewerBackup({
    required String directory,
    required int? lastAutoBackupAt,
    required int? lastImportedBackupAt,
    required String? dismissedKey,
  }) async {
    final dir = Directory(directory);
    if (!await dir.exists()) return null;
    SyncCandidate? newest;
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!isAutoBackupFileName(name)) continue;
      try {
        final stat = await entity.stat();
        if (stat.size > 64 * 1024 * 1024) continue;
        final data = BackupCodec.decode(await entity.readAsString());
        final candidate = SyncCandidate(
          fileName: name,
          path: entity.path,
          data: data,
        );
        if (newest == null || candidate.exportedAtMs > newest.exportedAtMs) {
          newest = candidate;
        }
      } on Object {
        // Unreadable/corrupt file: skip, never prompt on it.
        continue;
      }
    }
    if (newest == null) return null;
    return shouldPrompt(
          candidate: newest,
          lastAutoBackupAt: lastAutoBackupAt,
          lastImportedBackupAt: lastImportedBackupAt,
          dismissedKey: dismissedKey,
        )
        ? newest
        : null;
  }

  /// Prompt only when the folder backup is strictly newer than
  /// both this device's last auto backup (with a small clock-skew
  /// grace, so our own just-written file never prompts) and the
  /// last imported backup, and the user has not dismissed it.
  static bool shouldPrompt({
    required SyncCandidate candidate,
    required int? lastAutoBackupAt,
    required int? lastImportedBackupAt,
    required String? dismissedKey,
  }) {
    if (candidate.key == dismissedKey) return false;
    const graceMs = 5 * 60 * 1000;
    if (lastAutoBackupAt != null &&
        candidate.exportedAtMs <= lastAutoBackupAt + graceMs) {
      return false;
    }
    if (lastImportedBackupAt != null &&
        candidate.exportedAtMs <= lastImportedBackupAt) {
      return false;
    }
    return true;
  }
}

/// A newer backup found in the sync folder, awaiting the user's
/// decision. Importing is always explicit.
class SyncCandidate {
  const SyncCandidate({
    required this.fileName,
    required this.path,
    required this.data,
  });

  final String fileName;
  final String path;
  final BackupData data;

  int get exportedAtMs => data.exportedAt.millisecondsSinceEpoch;

  /// Stable identity for dismissal.
  String get key => '$fileName:$exportedAtMs';
}
