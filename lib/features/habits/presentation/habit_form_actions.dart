part of 'habit_form_page.dart';

/// Save/delete orchestration for [HabitFormPage], split out to
/// keep the form file readable.
extension _HabitFormActions on _HabitFormPageState {
  Future<void> _save() async {
    if (!_isValid || _saving) return;
    _markSaving();
    final actions = ref.read(habitActionsProvider);
    final name = _nameController.text.trim();
    final note = _noteController.text.trim();
    final existing = widget.habit;
    if (existing == null) {
      await actions.create(
        name: name,
        note: note.isEmpty ? null : note,
        colorValue: _colorValue,
        targetCount: _targetCount,
        schedule: _schedule,
        reminderMinutes: _reminderMinutes,
      );
    } else {
      await actions.update(
        existing.copyWith(
          name: name,
          note: note.isEmpty ? null : note,
          clearNote: note.isEmpty,
          colorValue: _colorValue,
          targetCount: _targetCount,
          schedule: _schedule,
          reminderMinutes: _reminderMinutes,
          clearReminder: _reminderMinutes == null,
        ),
      );
    }
    // Permission is requested only when a reminder is enabled. The
    // habit is saved either way; if permission is denied, explain
    // that reminders will not appear until it is allowed.
    var permissionDenied = false;
    if (_reminderMinutes != null) {
      final granted = await ref
          .read(reminderCoordinatorProvider)
          .requestPermission();
      permissionDenied = !granted;
      ref.invalidate(notificationPermissionProvider);
    }
    if (!mounted) return;
    if (permissionDenied) {
      final l10n = AppLocalizations.of(context);
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Text(l10n.notificationPermissionDeniedTitle),
          content: Text(l10n.notificationPermissionDeniedMessage),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.deleteHabitConfirmTitle),
        content: Text(l10n.deleteHabitConfirmMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(habitActionsProvider).delete(widget.habit!.id);
    if (mounted) Navigator.of(context).pop();
  }
}
