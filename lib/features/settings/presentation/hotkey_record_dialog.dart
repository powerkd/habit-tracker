import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/desktop/hotkey_config.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Records a new global hotkey: the next key combination pressed
/// (with Ctrl/Alt/Win) becomes the quick-capture hotkey. Esc
/// cancels. Registration/conflict feedback happens in Settings
/// via the hotkey status once the value is saved.
Future<void> showHotkeyRecordDialog(BuildContext context, WidgetRef ref) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (dialogContext) => _HotkeyRecordDialog(
      onRecorded: (config) {
        ref
            .read(settingsControllerProvider.notifier)
            .setQuickCaptureHotkey(config.encode());
        Navigator.of(dialogContext).pop();
      },
    ),
  );
}

class _HotkeyRecordDialog extends StatefulWidget {
  const _HotkeyRecordDialog({required this.onRecorded});

  final void Function(HotkeyConfig config) onRecorded;

  @override
  State<_HotkeyRecordDialog> createState() => _HotkeyRecordDialogState();
}

class _HotkeyRecordDialogState extends State<_HotkeyRecordDialog> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return true;
    }
    final key = _keyName(event.logicalKey);
    if (key == null) return false; // Modifier-only press: keep waiting.
    final keyboard = HardwareKeyboard.instance;
    var modifiers = 0;
    if (keyboard.isControlPressed) modifiers |= HotkeyConfig.modControl;
    if (keyboard.isAltPressed) modifiers |= HotkeyConfig.modAlt;
    if (keyboard.isShiftPressed) modifiers |= HotkeyConfig.modShift;
    if (keyboard.isMetaPressed) modifiers |= HotkeyConfig.modWin;
    final config = HotkeyConfig(modifiers: modifiers, key: key);
    if (!config.isValid) return true; // Needs Ctrl/Alt/Win; keep waiting.
    widget.onRecorded(config);
    return true;
  }

  String? _keyName(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.space) return 'space';
    final label = key.keyLabel.toLowerCase();
    if (label.length == 1 &&
        ((label.codeUnitAt(0) >= 0x61 && label.codeUnitAt(0) <= 0x7A) ||
            (label.codeUnitAt(0) >= 0x30 && label.codeUnitAt(0) <= 0x39))) {
      return label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoAlertDialog(
      title: Text(l10n.hotkeyRecord),
      content: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(l10n.hotkeyRecordHint),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
