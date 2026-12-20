import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/features/countdowns/presentation/widgets/countdown_section.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/focus/presentation/widgets/focus_card.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/todos/presentation/widgets/todo_section.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Focus destination: focus timer, today's tasks, and countdowns
/// — the "today workbench" beside the habits list.
class FocusPage extends ConsumerWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.focusTab),
            backgroundColor: glassNavBarBackground(context),
            border: null,
          ),
          const SliverToBoxAdapter(child: FocusCard()),
          const SliverToBoxAdapter(child: TodoSection()),
          const SliverToBoxAdapter(child: CountdownSection()),
          const SliverToBoxAdapter(child: _RecentSessions()),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomScrollClearance(context)),
          ),
        ],
      ),
    );
  }
}

class _RecentSessions extends ConsumerWidget {
  const _RecentSessions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recent =
        ref.watch(recentFocusSessionsProvider).asData?.value ?? const [];
    final completed = recent
        .where((s) => s.status == FocusStatus.completed)
        .take(5)
        .toList();
    if (completed.isEmpty) return const SizedBox.shrink();
    final habits = ref.watch(habitsProvider).asData?.value ?? const [];
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoListSection.insetGrouped(
      header: Text(l10n.focusRecent),
      children: [
        for (final session in completed)
          CupertinoListTile(
            leading: const Icon(CupertinoIcons.timer, size: 20),
            title: Text(
              habits.where((h) => h.id == session.habitId).firstOrNull?.name ??
                  l10n.focusSection,
            ),
            subtitle: Text(
              DateFormat.MMMEd(l10n.localeName)
                  .format(session.startedAt.toLocal()),
              style: TextStyle(color: secondary),
            ),
            trailing: Text(
              l10n.focusMinutesUnit(session.actualSeconds ~/ 60),
              style: TextStyle(color: secondary),
            ),
          ),
      ],
    );
  }
}
