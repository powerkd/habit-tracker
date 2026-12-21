import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Desktop keyboard shortcut reference, shared by the sidebar
/// hint and the settings page so the two never drift apart.
Future<void> showKeyboardShortcutsDialog(
  BuildContext context, {
  String quickCaptureHotkeyLabel = 'Ctrl+Shift+D',
}) {
  final l10n = AppLocalizations.of(context);
  final rows = <(String, String)>[
    ('Ctrl+K', l10n.shortcutCommandPalette),
    (quickCaptureHotkeyLabel, l10n.shortcutQuickCapture),
    ('Ctrl+N', l10n.shortcutNewHabit),
    ('Ctrl+1 / Ctrl+2 / Ctrl+3 / Ctrl+4', l10n.shortcutSwitchTab),
    ('Ctrl+F', l10n.shortcutStartFocus),
    ('Ctrl+R', l10n.shortcutReview),
    ('↑ / ↓', l10n.shortcutMoveSelection),
    ('Enter / Space', l10n.shortcutCheckIn),
    ('- / Backspace', l10n.shortcutDecrement),
    ('Esc', l10n.shortcutBack),
  ];
  final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
  return showCupertinoDialog<void>(
    context: context,
    builder: (dialogContext) => CupertinoAlertDialog(
      title: Text(l10n.keyboardShortcutsLabel),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (keys, description) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        description,
                        textAlign: TextAlign.left,
                        style: AppTextStyles.footnote,
                      ),
                    ),
                    Text(
                      keys,
                      style: AppTextStyles.secondary.copyWith(
                        color: secondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.ok),
        ),
      ],
    ),
  );
}
