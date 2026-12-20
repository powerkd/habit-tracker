import 'dart:async';
import 'dart:ui' show Rect;

import 'package:habit_tracker/core/backup/backup_file_gateway.dart';

/// In-memory [BackupFileGateway] recording shares and returning a
/// scripted pick result.
class FakeBackupFileGateway implements BackupFileGateway {
  /// Contents the next pick returns; null simulates cancelling.
  String? pickContents;

  /// When set, picking throws this instead of returning contents.
  Object? pickError;

  /// When set, sharing throws this.
  Object? shareError;

  /// Result of the next share: true = shared, false = dismissed.
  bool shareResult = true;

  /// When set, sharing waits for this completer (busy-state tests).
  Completer<void>? shareGate;

  String? sharedFileName;
  String? sharedContents;
  Rect? sharedOrigin;
  String? sharedMimeType;
  int shareCalls = 0;
  int pickCalls = 0;

  @override
  Future<bool> shareBackupFile({
    required String fileName,
    required String contents,
    Rect? sharePositionOrigin,
    String mimeType = 'application/json',
  }) async {
    shareCalls++;
    sharedFileName = fileName;
    sharedContents = contents;
    sharedOrigin = sharePositionOrigin;
    sharedMimeType = mimeType;
    if (shareGate != null) await shareGate!.future;
    if (shareError != null) throw shareError!;
    return shareResult;
  }

  @override
  Future<String?> pickBackupContents() async {
    pickCalls++;
    if (pickError != null) throw pickError!;
    return pickContents;
  }
}
