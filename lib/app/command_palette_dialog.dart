import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/command_palette.dart';
import 'package:habit_tracker/app/shell_state.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/settings/application/backup_controller.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/todos/application/todo_providers.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Recently used palette command ids, most recent first
/// (session-scoped; shown first when the query is empty).
class RecentCommandsController extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void record(String id) {
    state = [id, ...state.where((e) => e != id)].take(8).toList();
  }
}

final recentCommandsProvider =
    NotifierProvider<RecentCommandsController, List<String>>(
      RecentCommandsController.new,
    );

/// Ctrl+K / Cmd+K command palette: one centered glass overlay to
/// jump between tabs, check in today's habits, open a habit,
/// create a habit/task, start focus, or export a backup.
Future<void> showCommandPalette(BuildContext context) {
  return showCupertinoDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const _CommandPaletteDialog(),
  );
}

class _CommandPaletteDialog extends ConsumerStatefulWidget {
  const _CommandPaletteDialog();

  @override
  ConsumerState<_CommandPaletteDialog> createState() =>
      _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends ConsumerState<_CommandPaletteDialog> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';
  int _selected = 0;
  bool _todoEntry = false;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  List<PaletteCommand> _commands(AppLocalizations l10n) {
    final todayHabits =
        ref.watch(todayHabitsProvider).asData?.value ?? const [];
    final habits = ref.watch(habitsProvider).asData?.value ?? const [];
    final settings = ref.watch(settingsControllerProvider);
    void goTab(int index) =>
        ref.read(shellTabRequestProvider.notifier).request(index);
    return [
      for (final (index, label) in [
        (0, l10n.habitsTab),
        (1, l10n.focusTab),
        (2, l10n.reviewTab),
        (3, l10n.settingsTab),
      ])
        PaletteCommand(
          id: 'tab:$index',
          title: '${l10n.commandGoTo} $label',
          subtitle: 'Ctrl+${index + 1}',
          keywords: 'tab navigate $label',
          run: () => goTab(index),
        ),
      for (final progress in todayHabits)
        PaletteCommand(
          id: 'checkin:${progress.habit.id}',
          title: '${l10n.commandCheckIn} ${progress.habit.name}',
          subtitle: '${progress.count}/${progress.target}',
          keywords: 'check in habit ${progress.habit.name}',
          run: () => unawaited(
            ref.read(habitActionsProvider).increment(progress.habit.id),
          ),
        ),
      for (final habit in habits)
        PaletteCommand(
          id: 'open:${habit.id}',
          title: '${l10n.commandOpenHabit} ${habit.name}',
          subtitle: l10n.habitsTab,
          keywords: 'open detail habit ${habit.name}',
          run: () {
            goTab(0);
            ref.read(pendingHabitDetailProvider.notifier).open(habit.id);
          },
        ),
      PaletteCommand(
        id: 'new-habit',
        title: l10n.newHabitTitle,
        subtitle: 'Ctrl+N',
        keywords: 'new habit add create 新增習慣',
        run: () {
          goTab(0);
          ref.read(newHabitRequestProvider.notifier).request();
        },
      ),
      PaletteCommand(
        id: 'new-todo',
        title: l10n.commandNewTodo,
        subtitle: l10n.focusTab,
        keywords: 'new todo task add 待辦',
        run: () => setState(() {
          _todoEntry = true;
          _searchController.clear();
          _query = '';
        }),
      ),
      for (final minutes in [25, 50, 90])
        PaletteCommand(
          id: 'focus:$minutes',
          title: '${l10n.commandStartFocus} $minutes ${l10n.commandMinutes}',
          subtitle: l10n.focusTab,
          keywords: 'focus timer pomodoro $minutes 專注',
          run: () {
            goTab(1);
            unawaited(
              ref
                  .read(focusTimerProvider.notifier)
                  .start(plannedMinutes: minutes),
            );
          },
        ),
      PaletteCommand(
        id: 'export-backup',
        title: l10n.commandExportBackup,
        subtitle: l10n.settingsTab,
        keywords: 'export backup json 備份',
        run: () => unawaited(
          ref.read(backupControllerProvider.notifier).exportBackup(),
        ),
      ),
      PaletteCommand(
        id: 'toggle-theme',
        title: l10n.commandToggleTheme,
        subtitle: switch (settings.themeMode) {
          AppThemeMode.system => l10n.themeSystem,
          AppThemeMode.light => l10n.themeLight,
          AppThemeMode.dark => l10n.themeDark,
        },
        keywords: 'theme dark light mode 主題 深色',
        run: () {
          final next = switch (settings.themeMode) {
            AppThemeMode.system => AppThemeMode.light,
            AppThemeMode.light => AppThemeMode.dark,
            AppThemeMode.dark => AppThemeMode.system,
          };
          ref.read(settingsControllerProvider.notifier).setThemeMode(next);
        },
      ),
      PaletteCommand(
        id: 'toggle-language',
        title: l10n.commandToggleLanguage,
        subtitle: switch (settings.language) {
          AppLanguage.system => l10n.languageSystem,
          AppLanguage.traditionalChinese => l10n.languageTraditionalChinese,
          AppLanguage.english => l10n.languageEnglish,
        },
        keywords: 'language locale english chinese 語言',
        run: () {
          final next = switch (settings.language) {
            AppLanguage.system => AppLanguage.traditionalChinese,
            AppLanguage.traditionalChinese => AppLanguage.english,
            AppLanguage.english => AppLanguage.system,
          };
          ref.read(settingsControllerProvider.notifier).setLanguage(next);
        },
      ),
    ];
  }

  void _run(PaletteCommand command) {
    ref.read(recentCommandsProvider.notifier).record(command.id);
    if (command.id == 'new-todo') {
      command.run(); // switches to todo entry, stays open
      return;
    }
    _close();
    command.run();
  }

  Future<void> _submitTodo() async {
    final title = _searchController.text.trim();
    if (title.isEmpty) return;
    await ref.read(todoActionsProvider).create(title: title);
    if (mounted) _close();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event, int count) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        if (count > 0) {
          setState(() => _selected = (_selected + 1) % count);
          _scrollToSelected();
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        if (count > 0) {
          setState(() => _selected = (_selected - 1 + count) % count);
          _scrollToSelected();
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _close();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients) return;
    const rowHeight = 52.0;
    final target = _selected * rowHeight;
    final offset = _scrollController.offset;
    final viewport = _scrollController.position.viewportDimension;
    if (target < offset) {
      _scrollController.jumpTo(target);
    } else if (target + rowHeight > offset + viewport) {
      _scrollController.jumpTo(target + rowHeight - viewport);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final commands = filterPaletteCommands(
      _commands(l10n),
      _todoEntry ? '' : _query,
      recentIds: ref.watch(recentCommandsProvider),
    );
    if (_selected >= commands.length) _selected = 0;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: GlassSurface(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            child: Semantics(
              label: l10n.commandPaletteTitle,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Focus(
                      onKeyEvent: (node, event) =>
                          _onKey(node, event, commands.length),
                      child: CupertinoTextField(
                        controller: _searchController,
                        autofocus: true,
                        placeholder: _todoEntry
                            ? l10n.commandTodoHint
                            : l10n.commandPaletteHint,
                        prefix: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            _todoEntry
                                ? CupertinoIcons.check_mark_circled
                                : CupertinoIcons.search,
                            size: 18,
                            color: secondary,
                          ),
                        ),
                        textInputAction: TextInputAction.done,
                        onChanged: (value) => setState(() {
                          _query = value;
                          _selected = 0;
                        }),
                        onSubmitted: (_) {
                          if (_todoEntry) {
                            unawaited(_submitTodo());
                          } else if (commands.isNotEmpty) {
                            _run(commands[_selected]);
                          }
                        },
                      ),
                    ),
                  ),
                  if (!_todoEntry)
                    Flexible(
                      child: commands.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                l10n.commandPaletteEmpty,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.footnote.copyWith(
                                  color: secondary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              shrinkWrap: true,
                              itemCount: commands.length,
                              itemBuilder: (context, i) {
                                final command = commands[i];
                                final selected = i == _selected;
                                return GestureDetector(
                                  onTap: () => _run(command),
                                  child: MouseRegion(
                                    onEnter: (_) =>
                                        setState(() => _selected = i),
                                    child: Container(
                                      height: 52,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      color: selected
                                          ? accent.withValues(alpha: 0.14)
                                          : null,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              command.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.bodySmall
                                                  .copyWith(color: label),
                                            ),
                                          ),
                                          Text(
                                            command.subtitle,
                                            style: AppTextStyles.footnote
                                                .copyWith(color: secondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
