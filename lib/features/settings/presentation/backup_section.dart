import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Backup section of the settings page: export via the system share
/// sheet, import via the system file picker with a whole-replace
/// confirmation. All orchestration lives in [BackupController]; this
/// widget only renders rows and dialogs.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final working = ref.watch(backupControllerProvider).isWorking;
    final lastExportAt = ref.watch(
      settingsControllerProvider.select((settings) => settings.lastExportAt),
    );

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.backupSection),
      footer: Text(l10n.backupFooterV4),
      children: [
        CupertinoListTile(
          leading: const Icon(CupertinoIcons.share),
          title: Text(l10n.exportBackup),
          trailing: working
              ? const CupertinoActivityIndicator()
              : const CupertinoListTileChevron(),
          onTap: working ? null : () => unawaited(_export(context, ref)),
        ),
        CupertinoListTile(
          leading: const Icon(CupertinoIcons.clock),
          title: Text(
            lastExportAt == null
                ? l10n.lastExportNever
                : l10n.lastExportLabel(
                    DateFormat(
                      'yyyy-MM-dd HH:mm',
                    ).format(DateTime.fromMillisecondsSinceEpoch(lastExportAt)),
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        CupertinoListTile(
          leading: const Icon(CupertinoIcons.folder),
          title: Text(l10n.importBackup),
          trailing: const CupertinoListTileChevron(),
          onTap: working ? null : () => unawaited(_import(context, ref)),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    // Anchor the iPad share popover to this section.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final result = await ref
        .read(backupControllerProvider.notifier)
        .exportBackup(sharePositionOrigin: origin);
    if (!context.mounted) return;
    if (result == ExportResult.failed) {
      await _showMessage(
        context,
        title: l10n.backupFailedTitle,
        message: l10n.exportFailedMessage,
      );
    } else if (result == ExportResult.shared && _isDesktop) {
      // Desktop export is a save dialog: once it closes there is
      // no other feedback, so confirm explicitly (audit Q9).
      // Mobile's share sheet is its own feedback.
      final fileName =
          ref.read(backupControllerProvider).lastExportFileName ?? '';
      await _showMessage(
        context,
        title: l10n.exportSuccessTitle,
        message: l10n.exportSuccessMessage(fileName),
      );
    }
  }

  bool get _isDesktop =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(backupControllerProvider.notifier);
    final picked = await controller.pickImport();
    if (!context.mounted) return;
    switch (picked) {
      case ImportPickCancelled() || ImportPickBusy():
        return;
      case ImportPickFailed(:final failure):
        await _showMessage(
          context,
          title: l10n.backupFailedTitle,
          message: _failureMessage(l10n, failure),
        );
      case ImportPickReady(:final data):
        final confirmed = await _confirmReplace(context, data);
        if (!confirmed || !context.mounted) return;
        final result = await controller.confirmImport(data);
        if (!context.mounted) return;
        switch (result) {
          case ImportConfirmResult.restored:
            await _showMessage(
              context,
              title: l10n.importSuccessTitle,
              message: l10n.importSuccessMessage,
            );
          case ImportConfirmResult.failed:
            await _showMessage(
              context,
              title: l10n.backupFailedTitle,
              message: l10n.importFailedMessage,
            );
          case ImportConfirmResult.busy:
            return;
        }
    }
  }

  Future<bool> _confirmReplace(BuildContext context, BackupData data) async {
    final l10n = AppLocalizations.of(context);
    final exported = DateFormat('yyyy-MM-dd HH:mm')
        .format(data.exportedAt.toLocal());
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(l10n.importConfirmTitle),
        content: Text(
          l10n.importConfirmMessage(
            exported,
            data.habits.length,
            data.checkIns.length,
            data.todos.length,
            data.countdowns.length,
            data.dailyNotes.length,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.importReplaceAction),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _showMessage(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context);
    return showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  String _failureMessage(AppLocalizations l10n, BackupFailure failure) {
    return switch (failure.kind) {
      BackupErrorKind.invalidFile => l10n.importInvalidMessage,
      BackupErrorKind.unsupportedVersion =>
        l10n.importUnsupportedVersionMessage(failure.version ?? 0),
      BackupErrorKind.unreadableFile => l10n.importUnreadableMessage,
      BackupErrorKind.unknown => l10n.importFailedMessage,
    };
  }
}
