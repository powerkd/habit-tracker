import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/core/backup/backup_file_gateway.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// [BackupFileGateway] backed by share_plus (mobile export),
/// file_picker's save dialog (desktop export, where share sheets
/// are unreliable), and file_picker (import). Neither flow needs
/// extra permissions: the share sheet and the system picker grant
/// access to exactly what the user picks.
class PlatformBackupFileGateway implements BackupFileGateway {
  @override
  Future<bool> shareBackupFile({
    required String fileName,
    required String contents,
    Rect? sharePositionOrigin,
    String mimeType = 'application/json',
  }) async {
    final desktop =
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
    if (desktop) {
      final saved = await FilePicker.saveFile(
        fileName: fileName,
        bytes: utf8.encode(contents),
        mimeType: mimeType,
      );
      return saved != null;
    }
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(contents, flush: true);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: fileName,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return result.status == ShareResultStatus.success;
  }

  @override
  Future<String?> pickBackupContents() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;
    try {
      final bytes = await picked.readAsBytes();
      return utf8.decode(bytes);
    } on Object catch (error) {
      throw BackupFileException('could not read picked file: $error');
    }
  }
}
