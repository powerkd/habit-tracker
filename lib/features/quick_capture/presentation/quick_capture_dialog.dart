import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

enum _CaptureMode { todo, mark, checkIn, focus }

/// Compact quick-capture sheet summoned by the global hotkey or
/// the tray menu: add a todo, leave today's line, check in a
/// habit, or start focus — Enter saves and closes, Esc closes.
Future<void> showQuickCaptureDialog(BuildContext context) {
  return showCupertinoDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const _QuickCaptureDialog(),
  );
}

class _QuickCaptureDialog extends ConsumerStatefulWidget {
  const _QuickCaptureDialog();

  @override
  ConsumerState<_QuickCaptureDialog> createState() =>
      _QuickCaptureDialogState();
}

class _QuickCaptureDialogState extends ConsumerState<_QuickCaptureDialog> {
  _CaptureMode _mode = _CaptureMode.todo;
  final _todoController = TextEditingController();
  final _markController = TextEditingController();
  bool _markPrefilled = false;

  @override
  void dispose() {
    _todoController.dispose();
    _markController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  Future<void> _submitTodo() async {
    final title = _todoController.text.trim();
    if (title.isEmpty) return;
    await ref.read(todoActionsProvider).create(title: title);
    if (mounted) _close();
  }

  Future<void> _submitMark() async {
    final today = ref.read(todayProvider);
    final existing = ref.read(todayNoteProvider).asData?.value;
    await ref
        .read(dailyNoteActionsProvider)
        .save(
          date: today,
          text: _markController.text.trim().isEmpty
              ? null
              : _markController.text.trim(),
          mood: existing?.mood,
          energy: existing?.energy,
        );
    if (mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_markPrefilled) {
      final note = ref.watch(todayNoteProvider).asData?.value;
      if (note != null) {
        _markController.text = note.text ?? '';
        _markPrefilled = true;
      }
    }
    return CupertinoAlertDialog(
      title: Text(l10n.quickCaptureTitle),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CupertinoSlidingSegmentedControl<_CaptureMode>(
              groupValue: _mode,
              onValueChanged: (mode) {
                if (mode != null) setState(() => _mode = mode);
              },
              children: {
                _CaptureMode.todo: Text(l10n.quickCaptureTodo),
                _CaptureMode.mark: Text(l10n.quickCaptureMark),
                _CaptureMode.checkIn: Text(l10n.quickCaptureCheckIn),
                _CaptureMode.focus: Text(l10n.quickCaptureFocus),
              },
            ),
            const SizedBox(height: 14),
            switch (_mode) {
              _CaptureMode.todo => CupertinoTextField(
                controller: _todoController,
                autofocus: true,
                placeholder: l10n.quickCaptureTodoHint,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submitTodo()),
              ),
              _CaptureMode.mark => CupertinoTextField(
                controller: _markController,
                autofocus: true,
                placeholder: l10n.quickCaptureMarkHint,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submitMark()),
              ),
              _CaptureMode.checkIn => _checkInList(l10n),
              _CaptureMode.focus => _focusButtons(l10n),
            },
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(onPressed: _close, child: Text(l10n.cancel)),
        if (_mode == _CaptureMode.todo || _mode == _CaptureMode.mark)
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => unawaited(
              _mode == _CaptureMode.todo ? _submitTodo() : _submitMark(),
            ),
            child: Text(l10n.save),
          ),
      ],
    );
  }

  Widget _checkInList(AppLocalizations l10n) {
    final today = ref.watch(todayHabitsProvider);
    return today.when(
      loading: () => const CupertinoActivityIndicator(),
      error: (_, _) => Text(l10n.quickCaptureAllDone),
      data: (habits) {
        final incomplete = habits.where((h) => !h.isComplete).toList();
        if (incomplete.isEmpty) return Text(l10n.quickCaptureAllDone);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final progress in incomplete)
              CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 6),
                onPressed: () async {
                  await ref
                      .read(habitActionsProvider)
                      .increment(progress.habit.id);
                  if (mounted) _close();
                },
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.plus_circle),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        progress.habit.name,
                        textAlign: TextAlign.left,
                      ),
                    ),
                    Text('${progress.count}/${progress.target}'),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _focusButtons(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final minutes in [25, 50, 90])
          CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 6),
            onPressed: () async {
              await ref
                  .read(focusTimerProvider.notifier)
                  .start(plannedMinutes: minutes);
              if (mounted) _close();
            },
            child: Row(
              children: [
                const Icon(CupertinoIcons.timer),
                const SizedBox(width: 8),
                Text(l10n.quickCaptureStartFocus(minutes)),
              ],
            ),
          ),
      ],
    );
  }
}
