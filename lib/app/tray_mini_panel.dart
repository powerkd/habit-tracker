import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/shell_state.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Compact tray mini panel (~360×540 window): today's progress,
/// remaining habits with quick check-in, focus status, and open
/// todos. Shown instead of the full shell when the tray icon is
/// clicked; "Open Daymark" restores the full window (handled by
/// DesktopIntegration listening to [trayPanelProvider]).
class TrayMiniPanel extends ConsumerStatefulWidget {
  const TrayMiniPanel({super.key});

  @override
  ConsumerState<TrayMiniPanel> createState() => _TrayMiniPanelState();
}

class _TrayMiniPanelState extends ConsumerState<TrayMiniPanel> {
  final _todoController = TextEditingController();

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final habits = ref.watch(todayHabitsProvider).asData?.value ?? const [];
    final completed = habits.where((h) => h.isComplete).length;
    final incomplete = habits.where((h) => !h.isComplete).toList();
    final todos = (ref.watch(todayTodosProvider).asData?.value ?? const [])
        .where((t) => !t.isCompleted)
        .toList();
    final timer = ref.watch(focusTimerProvider);

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Daymark',
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .navTitleTextStyle,
                  ),
                  const Spacer(),
                  Text(
                    '${l10n.miniPanelToday} $completed/${habits.length}',
                    style: TextStyle(
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Horizon progress line, matching the Today summary.
              LayoutBuilder(
                builder: (context, constraints) {
                  final fraction = habits.isEmpty
                      ? 0.0
                      : completed / habits.length;
                  return Stack(
                    children: [
                      Container(
                        height: 2,
                        color: CupertinoColors.separator.resolveFrom(context),
                      ),
                      Container(
                        height: 2,
                        width: constraints.maxWidth * fraction,
                        color: const Color(0xFFC99A68),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              if (timer.session != null)
                GlassSurface(
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(CupertinoIcons.timer, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          timer.isPaused
                              ? l10n.trayFocusPaused(
                                  formatFocusRemaining(timer.remainingSeconds),
                                )
                              : l10n.trayFocusRemaining(
                                  formatFocusRemaining(timer.remainingSeconds),
                                ),
                        ),
                        const Spacer(),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => unawaited(
                            timer.isPaused
                                ? ref.read(focusTimerProvider.notifier).resume()
                                : ref.read(focusTimerProvider.notifier).pause(),
                          ),
                          child: Text(
                            timer.isPaused ? l10n.focusResume : l10n.focusPause,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                CupertinoButton.filled(
                  onPressed: () => unawaited(
                    ref
                        .read(focusTimerProvider.notifier)
                        .start(plannedMinutes: 25),
                  ),
                  child: Text(l10n.trayStartFocus25),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: [
                    if (incomplete.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l10n.quickCaptureAllDone),
                      ),
                    for (final progress in incomplete)
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.plus_circle),
                        title: Text(progress.habit.name),
                        additionalInfo: Text(
                          '${progress.count}/${progress.target}',
                        ),
                        onTap: () => unawaited(
                          ref
                              .read(habitActionsProvider)
                              .increment(progress.habit.id),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (todos.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          l10n.miniPanelNoTodos,
                          style: TextStyle(
                            color: CupertinoColors.secondaryLabel.resolveFrom(
                              context,
                            ),
                          ),
                        ),
                      ),
                    for (final todo in todos)
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.circle),
                        title: Text(todo.title),
                        onTap: () => unawaited(
                          ref
                              .read(todoActionsProvider)
                              .setCompleted(todo.id, true),
                        ),
                      ),
                  ],
                ),
              ),
              CupertinoTextField(
                controller: _todoController,
                placeholder: l10n.quickCaptureTodoHint,
                textInputAction: TextInputAction.done,
                onSubmitted: (value) async {
                  final title = value.trim();
                  if (title.isEmpty) return;
                  _todoController.clear();
                  await ref.read(todoActionsProvider).create(title: title);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      onPressed: () => ref
                          .read(quickCaptureRequestProvider.notifier)
                          .request(wasHidden: false),
                      child: Text(l10n.trayQuickCapture),
                    ),
                  ),
                  Expanded(
                    child: CupertinoButton.filled(
                      onPressed: () =>
                          ref.read(trayPanelProvider.notifier).set(false),
                      child: Text(l10n.miniPanelOpenApp),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
