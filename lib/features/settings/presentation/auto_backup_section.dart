import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/settings/application/auto_backup_controller.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Auto backup + folder-sync settings (Windows). The folder can
/// be a OneDrive/Google Drive/Dropbox sync folder; Daymark itself
/// never signs in anywhere.
class AutoBackupSection extends ConsumerWidget {
  const AutoBackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final working = ref.watch(autoBackupControllerProvider).isWorking;
    final lastAt = settings.lastAutoBackupAt;

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.autoBackupSection),
      footer: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(l10n.autoBackupFooter),
      ),
      children: [
        CupertinoListTile(
          title: Text(l10n.autoBackupLabel),
          trailing: CupertinoSwitch(
            value: settings.autoBackupEnabled,
            onChanged: controller.setAutoBackupEnabled,
          ),
        ),
        CupertinoListTile(
          title: Text(l10n.autoBackupFolder),
          subtitle: Text(
            settings.autoBackupDirectory ?? l10n.autoBackupNoFolder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(l10n.autoBackupChooseFolder),
          onTap: () => unawaited(_chooseFolder(ref)),
        ),
        CupertinoListTile(
          title: Text(l10n.autoBackupFrequencyLabel),
          trailing: CupertinoSlidingSegmentedControl<AutoBackupFrequency>(
            groupValue: settings.autoBackupFrequency,
            onValueChanged: (value) {
              if (value != null) controller.setAutoBackupFrequency(value);
            },
            children: {
              AutoBackupFrequency.daily: Text(l10n.autoBackupDaily),
              AutoBackupFrequency.weekly: Text(l10n.autoBackupWeekly),
            },
          ),
        ),
        CupertinoListTile(
          title: Text(l10n.autoBackupRetentionLabel),
          trailing: CupertinoSlidingSegmentedControl<int>(
            groupValue: settings.autoBackupRetention,
            onValueChanged: (value) {
              if (value != null) controller.setAutoBackupRetention(value);
            },
            children: const {7: Text('7'), 14: Text('14'), 30: Text('30')},
          ),
        ),
        CupertinoListTile(
          title: Text(
            lastAt == null
                ? l10n.autoBackupNever
                : l10n.autoBackupLast(
                    DateFormat.yMd(l10n.localeName)
                        .add_Hm()
                        .format(DateTime.fromMillisecondsSinceEpoch(lastAt)),
                  ),
          ),
          subtitle: settings.lastAutoBackupError == null
              ? null
              : Text(
                  l10n.autoBackupFailed(settings.lastAutoBackupError!),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: working
              ? const CupertinoActivityIndicator()
              : Text(l10n.autoBackupNow),
          onTap: working || settings.autoBackupDirectory == null
              ? null
              : () => unawaited(
                  ref.read(autoBackupControllerProvider.notifier).runNow(),
                ),
        ),
      ],
    );
  }

  Future<void> _chooseFolder(WidgetRef ref) async {
    final uri = await FilePicker.pickDirectory();
    if (uri == null) return;
    final path = uri.toFilePath();
    ref.read(settingsControllerProvider.notifier).setAutoBackupDirectory(path);
    // Check right away: back up if due, prompt if the folder
    // already holds a newer backup from another device.
    await ref.read(autoBackupControllerProvider.notifier).check();
  }
}
