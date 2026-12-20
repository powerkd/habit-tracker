import 'dart:ui' show Rect;

/// Thrown when a picked backup file cannot be read as UTF-8 text.
class BackupFileException implements Exception {
  BackupFileException(this.message);

  final String message;

  @override
  String toString() => 'BackupFileException: $message';
}

/// Platform boundary for backup files: system share sheet on export,
/// system file picker on import. The application layer depends only
/// on this interface; tests substitute a fake.
abstract interface class BackupFileGateway {
  /// Writes [contents] to a temporary file named [fileName] and
  /// presents the system share sheet so the user can save it to
  /// Files/Drive or send it. Returns true when the share completed,
  /// false when the user dismissed the sheet.
  ///
  /// [sharePositionOrigin] anchors the share popover on iPad; pass the
  /// tapped widget's global rect when available.
  Future<bool> shareBackupFile({
    required String fileName,
    required String contents,
    Rect? sharePositionOrigin,

    /// MIME type of [contents]; JSON backup by default, CSV /
    /// Markdown for data exports through the same channel.
    String mimeType = 'application/json',
  });

  /// Lets the user pick a backup file and returns its text contents,
  /// or null when the picker was cancelled. Throws
  /// [BackupFileException] when the file cannot be read.
  Future<String?> pickBackupContents();
}
