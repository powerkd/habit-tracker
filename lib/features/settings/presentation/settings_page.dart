import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/app/keyboard_shortcuts_dialog.dart';
import 'package:habit_tracker/core/app_version.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/core/notifications/reminder_scheduler.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/review/presentation/widgets/export_section.dart';
import 'package:habit_tracker/core/desktop/desktop_integration.dart'
    show hotkeyStatusProvider;
import 'package:habit_tracker/core/desktop/hotkey_config.dart';
import 'package:habit_tracker/features/settings/presentation/auto_backup_section.dart';
import 'package:habit_tracker/features/settings/presentation/backup_section.dart';
import 'package:habit_tracker/features/settings/presentation/hotkey_record_dialog.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Appearance settings: theme mode and accent color, wired through
/// [SettingsController]. Choices apply immediately and persist.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.settingsTab),
            backgroundColor: glassNavBarBackground(context),
            border: null,
          ),
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              header: Text(l10n.appearanceSection),
              children: [
                CupertinoListTile(
                  title: Text(l10n.themeModeLabel),
                  trailing: CupertinoSlidingSegmentedControl<AppThemeMode>(
                    groupValue: settings.themeMode,
                    onValueChanged: (mode) {
                      if (mode != null) controller.setThemeMode(mode);
                    },
                    children: {
                      AppThemeMode.system: Text(
                        l10n.themeSystem,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppThemeMode.light: Text(
                        l10n.themeLight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppThemeMode.dark: Text(
                        l10n.themeDark,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    },
                  ),
                ),
                CupertinoListTile(
                  title: Text(
                    l10n.accentColorLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary.copyWith(
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                ),
                for (final color in AccentColor.values)
                  HoverRegion(
                    builder: (context, hovered) => AnimatedRowBackground(
                      color: rowBackgroundColor(
                        context,
                        hovered: hovered,
                        selected: settings.accentColor == color,
                      ),
                      child: CupertinoListTile(
                        backgroundColor: CupertinoColors.transparent,
                        leading: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppTheme.accentColor(color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        title: Text(_accentName(l10n, color)),
                        trailing: SizedBox(
                          width: 24,
                          child: AnimatedScale(
                            scale: settings.accentColor == color ? 1 : 0.5,
                            duration: AppMotion.duration(
                              context,
                              AppMotion.standard,
                            ),
                            curve: AppMotion.spring,
                            child: AnimatedOpacity(
                              opacity: settings.accentColor == color ? 1 : 0,
                              duration: AppMotion.duration(
                                context,
                                AppMotion.fast,
                              ),
                              child: Icon(
                                CupertinoIcons.check_mark,
                                color: AppTheme.accentTextColor(context),
                              ),
                            ),
                          ),
                        ),
                        onTap: () => controller.setAccentColor(color),
                      ),
                    ),
                  ),
                CupertinoListTile(
                  title: Text(
                    l10n.languageLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary.copyWith(
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                ),
                for (final language in AppLanguage.values)
                  HoverRegion(
                    builder: (context, hovered) => AnimatedRowBackground(
                      color: rowBackgroundColor(
                        context,
                        hovered: hovered,
                        selected: settings.language == language,
                      ),
                      child: CupertinoListTile(
                        backgroundColor: CupertinoColors.transparent,
                        title: Text(_languageName(l10n, language)),
                        trailing: SizedBox(
                          width: 24,
                          child: AnimatedScale(
                            scale: settings.language == language ? 1 : 0.5,
                            duration: AppMotion.duration(
                              context,
                              AppMotion.standard,
                            ),
                            curve: AppMotion.spring,
                            child: AnimatedOpacity(
                              opacity: settings.language == language ? 1 : 0,
                              duration: AppMotion.duration(
                                context,
                                AppMotion.fast,
                              ),
                              child: Icon(
                                CupertinoIcons.check_mark,
                                color: AppTheme.accentTextColor(context),
                              ),
                            ),
                          ),
                        ),
                        onTap: () => controller.setLanguage(language),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              header: Text(l10n.notificationsSection),
              footer: isWindowsPlatform
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l10n.notificationsDesktopFooter),
                    )
                  : null,
              children: [
                CupertinoListTile(
                  title: Text(l10n.notificationsPermissionLabel),
                  additionalInfo: Text(
                    !remindersSupportedOnThisPlatform
                        ? l10n.notificationsUnavailable
                        : ref
                              .watch(notificationPermissionProvider)
                              .when(
                                data: (enabled) => enabled
                                    ? l10n.notificationsEnabled
                                    : l10n.notificationsDisabled,
                                loading: () => '…',
                                error: (_, _) => l10n.notificationsDisabled,
                              ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: remindersSupportedOnThisPlatform
                      ? const CupertinoListTileChevron()
                      : null,
                  onTap: remindersSupportedOnThisPlatform
                      ? () => unawaited(_openNotificationSettings(ref))
                      : null,
                ),
              ],
            ),
          ),
          if (isWindowsPlatform)
            SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
                header: Text(l10n.desktopSection),
                footer: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${l10n.closeToTrayFooter}\n${l10n.hotkeyFooter}',
                  ),
                ),
                children: [
                  CupertinoListTile(
                    title: Text(l10n.closeToTrayLabel),
                    trailing: CupertinoSwitch(
                      value: settings.closeToTray,
                      onChanged: controller.setCloseToTray,
                    ),
                  ),
                  CupertinoListTile(
                    title: Text(l10n.launchAtStartupLabel),
                    trailing: CupertinoSwitch(
                      value: settings.launchAtStartup,
                      onChanged: controller.setLaunchAtStartup,
                    ),
                  ),
                  CupertinoListTile(
                    title: Text(l10n.hotkeyLabel),
                    subtitle: Text(switch (ref.watch(hotkeyStatusProvider)) {
                      HotkeyStatus.registered => l10n.hotkeyRegistered,
                      HotkeyStatus.conflict => l10n.hotkeyConflict,
                      HotkeyStatus.disabled => l10n.hotkeyDisabledStatus,
                      HotkeyStatus.unavailable => l10n.hotkeyDisabledStatus,
                    }),
                    trailing: CupertinoSwitch(
                      value: settings.hotkeyEnabled,
                      onChanged: controller.setHotkeyEnabled,
                    ),
                  ),
                  CupertinoListTile(
                    title: Text(
                      HotkeyConfig.parseOrDefault(settings.quickCaptureHotkey)
                          .label,
                    ),
                    trailing: Text(l10n.hotkeyRecord),
                    onTap: () =>
                        unawaited(showHotkeyRecordDialog(context, ref)),
                  ),
                  CupertinoListTile(
                    title: Text(l10n.keyboardShortcutsLabel),
                    subtitle: Text(l10n.commandPaletteSettingsHint),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => showKeyboardShortcutsDialog(
                      context,
                      quickCaptureHotkeyLabel: HotkeyConfig.parseOrDefault(
                        settings.quickCaptureHotkey,
                      ).label,
                    ),
                  ),
                ],
              ),
            ),
          const SliverToBoxAdapter(child: BackupSection()),
          if (isWindowsPlatform)
            const SliverToBoxAdapter(child: AutoBackupSection()),
          const SliverToBoxAdapter(child: ExportSection()),
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              header: Text(l10n.aboutSection),
              children: [
                CupertinoListTile(
                  title: Text(l10n.appTitle),
                  additionalInfo: Text(
                    '${l10n.versionLabel} $appVersion',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomScrollClearance(context)),
          ),
        ],
      ),
    );
  }

  Future<void> _openNotificationSettings(WidgetRef ref) async {
    final coordinator = ref.read(reminderCoordinatorProvider);
    final enabled = await coordinator.areNotificationsEnabled();
    if (!enabled) {
      // First ask in-app; if the OS will not prompt again, fall
      // through to system settings.
      final granted = await coordinator.requestPermission();
      if (!granted) await coordinator.openNotificationSettings();
    } else {
      await coordinator.openNotificationSettings();
    }
    ref.invalidate(notificationPermissionProvider);
  }

  String _languageName(AppLocalizations l10n, AppLanguage language) {
    return switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.traditionalChinese => l10n.languageTraditionalChinese,
      AppLanguage.english => l10n.languageEnglish,
    };
  }

  String _accentName(AppLocalizations l10n, AccentColor color) {
    return switch (color) {
      AccentColor.blue => l10n.accentBlue,
      AccentColor.green => l10n.accentGreen,
      AccentColor.orange => l10n.accentOrange,
      AccentColor.purple => l10n.accentPurple,
      AccentColor.pink => l10n.accentPink,
    };
  }
}
