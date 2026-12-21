import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/reminder_row.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' as material;

/// Today's one-off tasks: quick-add field, check off, edit,
/// delete, drag to reorder. Open tasks due earlier carry over
/// (marked overdue); completed ones stay as today's record.
class TodoSection extends ConsumerStatefulWidget {
  const TodoSection({super.key});

  @override
  ConsumerState<TodoSection> createState() => _TodoSectionState();
}

class _TodoSectionState extends ConsumerState<TodoSection> {
  final _addController = TextEditingController();

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _addController.text.trim();
    if (title.isEmpty) return;
    _addController.clear();
    await ref.read(todoActionsProvider).create(title: title);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final todos = ref.watch(todayTodosProvider).asData?.value ?? const [];
    final today = ref.watch(todayProvider);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.todosSection),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: CupertinoTextField(
                  key: const ValueKey('todo-add-field'),
                  controller: _addController,
                  placeholder: l10n.todoAddPlaceholder,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => unawaited(_add()),
                ),
              ),
              GlassIconButton(
                key: const ValueKey('todo-add-button'),
                icon: CupertinoIcons.add,
                semanticLabel: l10n.todoAdd,
                onPressed: () => unawaited(_add()),
              ),
            ],
          ),
        ),
        if (todos.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Text(l10n.todoEmptyHint, style: TextStyle(color: secondary)),
          )
        else
          material.ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: todos.length,
            onReorderItem: (oldIndex, newIndex) {
              final reordered = [...todos];
              reordered.insert(newIndex, reordered.removeAt(oldIndex));
              unawaited(
                ref.read(todoActionsProvider).reorder([
                  for (final todo in reordered) todo.id,
                ]),
              );
            },
            itemBuilder: (context, index) {
              final todo = todos[index];
              return _TodoTile(
                key: ValueKey('todo-${todo.id}'),
                todo: todo,
                index: index,
                overdue: todo.isOverdueOn(today),
                onToggle: () => unawaited(
                  ref
                      .read(todoActionsProvider)
                      .setCompleted(todo.id, !todo.isCompleted),
                ),
                onEdit: () => unawaited(_edit(context, l10n, todo)),
                onDelete: () => unawaited(_confirmDelete(context, l10n, todo)),
              );
            },
          ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    AppLocalizations l10n,
    Todo todo,
  ) async {
    final controller = TextEditingController(text: todo.title);
    var priority = todo.priority;
    var dueTomorrow = false;
    var reminderMinutes = todo.reminderMinutes;
    final today = ref.read(todayProvider);
    final saved = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => CupertinoAlertDialog(
          title: Text(l10n.todoEditTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              CupertinoTextField(controller: controller, autofocus: true),
              const SizedBox(height: 12),
              CupertinoSlidingSegmentedControl<TodoPriority>(
                groupValue: priority,
                onValueChanged: (value) {
                  if (value != null) {
                    setDialogState(() => priority = value);
                  }
                },
                children: {
                  TodoPriority.low: Text(l10n.todoPriorityLow),
                  TodoPriority.normal: Text(l10n.todoPriorityNormal),
                  TodoPriority.high: Text(l10n.todoPriorityHigh),
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.todoDueTomorrow),
                  const SizedBox(width: 8),
                  CupertinoSwitch(
                    value: dueTomorrow,
                    onChanged: (value) =>
                        setDialogState(() => dueTomorrow = value),
                  ),
                ],
              ),
              ReminderRow(
                keyPrefix: 'todo-reminder',
                reminderMinutes: reminderMinutes,
                explanation: l10n.todoReminderExplanation,
                onChanged: (value) {
                  // Permission only when enabling a reminder.
                  if (value != null && reminderMinutes == null) {
                    unawaited(
                      ref.read(reminderCoordinatorProvider).requestPermission(),
                    );
                  }
                  setDialogState(() => reminderMinutes = value);
                },
              ),
            ],
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final title = controller.text.trim();
    if (title.isEmpty) return;
    await ref
        .read(todoActionsProvider)
        .update(
          todo.copyWith(
            title: title,
            priority: priority,
            dueDate: dueTomorrow ? today.addDays(1) : todo.dueDate,
            reminderMinutes: reminderMinutes,
            clearReminder: reminderMinutes == null,
          ),
        );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppLocalizations l10n,
    Todo todo,
  ) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.todoDeleteConfirmTitle),
        content: Text(todo.title),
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
    if (confirmed == true) {
      await ref.read(todoActionsProvider).delete(todo.id);
    }
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    super.key,
    required this.todo,
    required this.index,
    required this.overdue,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Todo todo;
  final int index;
  final bool overdue;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    final subtitle = [
      if (overdue) l10n.todoOverdue,
      if (todo.priority == TodoPriority.high) l10n.todoPriorityHigh,
      if (todo.reminderMinutes != null && !todo.isCompleted)
        l10n.reminderAt(formatReminderMinutes(todo.reminderMinutes!)),
      if (todo.note != null && todo.note!.isNotEmpty) todo.note!,
    ].join(' · ');
    return CupertinoListTile(
      leading: GestureDetector(
        key: ValueKey('todo-toggle-${todo.id}'),
        onTap: onToggle,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: todo.isCompleted ? accent : null,
                border: Border.all(
                  color: todo.isCompleted
                      ? accent
                      : CupertinoColors.systemGrey.resolveFrom(context),
                  width: 1.6,
                ),
              ),
              child: todo.isCompleted
                  ? const Icon(
                      CupertinoIcons.check_mark,
                      size: 15,
                      color: CupertinoColors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          color: todo.isCompleted ? secondary : null,
          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (todo.reminderMinutes != null && !todo.isCompleted)
            Icon(
              CupertinoIcons.bell,
              key: ValueKey('todo-reminder-bell-${todo.id}'),
              size: 16,
              color: secondary,
            ),
          GlassIconButton(
            icon: CupertinoIcons.pencil,
            semanticLabel: l10n.edit,
            onPressed: onEdit,
          ),
          GlassIconButton(
            icon: CupertinoIcons.trash,
            semanticLabel: l10n.delete,
            onPressed: onDelete,
          ),
          material.ReorderableDragStartListener(
            index: index,
            child: const SizedBox.square(
              dimension: 44,
              child: Icon(CupertinoIcons.line_horizontal_3, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
