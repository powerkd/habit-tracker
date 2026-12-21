import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, LogicalKeyboardKey;
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/app/shell_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/application/habit_detail_state.dart';
import 'package:habit_tracker/features/habits/application/habit_list_state.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/application/optimistic_order.dart';
import 'package:habit_tracker/features/countdowns/presentation/widgets/countdown_section.dart';
import 'package:habit_tracker/features/daily_notes/presentation/widgets/daily_note_section.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_page.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_presentation.dart';
import 'package:habit_tracker/features/habits/presentation/onboarding.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habit_detail_pane.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habit_list_sections.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/habits_empty_state.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/today_summary.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/two_pane_divider.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

part 'habits_page_sections.dart';

enum _HabitsSegment { today, all }

/// Habits tab: today's scheduled habits with check-in, and an All
/// list of every habit. Tapping a row opens the habit detail
/// (statistics + calendar); editing lives behind its Edit button.
/// The All list has an iOS-style edit mode (Edit/Done in the nav bar)
/// for drag-to-reorder; Today always follows the saved order.
///
/// On wide (desktop) windows the list becomes the left pane of a
/// two-pane view and tapping selects into the right detail pane
/// instead of pushing a page; narrow windows keep push navigation
/// exactly as on mobile. Desktop keyboard: arrow keys move the
/// selection, Enter/Space checks the selected habit in.
class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});

  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage>
    with WidgetsBindingObserver {
  _HabitsSegment _segment = _HabitsSegment.today;

  /// Slide direction for the segment-switch transition.
  int _segmentDirection = 1;

  /// Whether the current selection came from arrow keys, so the
  /// focus ring shows only for keyboard navigation.
  bool _selectionFromKeyboard = false;

  /// Whether the All list is in drag-to-reorder edit mode.
  bool _editingAll = false;

  final _optimisticOrder = OptimisticOrder();

  /// Habit shown in the detail pane (two-pane) / highlighted for
  /// keyboard check-in. Null until the user picks one.
  String? _selectedHabitId;

  /// Habits currently visible in the active segment, refreshed on
  /// every build for arrow-key navigation.
  List<Habit> _visibleHabits = const [];

  /// Whether the last build used the two-pane layout.
  bool _twoPane = false;

  bool _formOpen = false;

  /// Two-pane needs room for both panes: list (default 340,
  /// draggable 280–520, persisted) + a usable detail pane.
  /// Content width 680 lets a half-screen window stay two-pane.
  static const double _twoPaneMinWidth = 680;
  static const double _minListPaneWidth = 280;
  static const double _maxListPaneWidth = 520;
  static const double _minDetailPaneWidth = 340;

  /// Live list-pane width while dragging the divider; persisted
  /// to settings on drag end.
  double? _dragListPaneWidth;

  /// Habits existed at some point this session, so the
  /// first-launch welcome must not appear after a delete-all.
  bool _sawHabitsThisSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pick up a new day when returning to the app after midnight.
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
    }
  }

  void _showAllSegment() => setState(() {
    _segmentDirection = 1;
    _segment = _HabitsSegment.all;
  });

  void _selectHabit(String? habitId, {bool fromKeyboard = false}) =>
      setState(() {
        _selectedHabitId = habitId;
        _selectionFromKeyboard = fromKeyboard;
      });

  void _openDetail(Habit habit) {
    _selectHabit(habit.id);
    if (_twoPane) return; // Selection updates the right pane.
    unawaited(
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => HabitDetailPage(habitId: habit.id),
        ),
      ),
    );
  }

  Future<void> _openForm([Habit? habit, String? initialName]) async {
    if (_formOpen) return;
    _formOpen = true;
    try {
      await showHabitForm(context, habit: habit, initialName: initialName);
    } finally {
      _formOpen = false;
    }
  }

  Future<void> _onReorder(
    List<Habit> current,
    int oldIndex,
    int newIndex,
    HabitActions actions,
  ) async {
    final reordered = [...current];
    reordered.insert(newIndex, reordered.removeAt(oldIndex));
    final orderedIds = [for (final habit in reordered) habit.id];
    setState(() => _optimisticOrder.set(orderedIds));
    try {
      await actions.reorder(orderedIds);
    } catch (_) {
      if (!mounted) return;
      // Revert to the stored order and tell the user.
      setState(_optimisticOrder.clear);
      await _showReorderError();
    }
  }

  Future<void> _showReorderError() {
    final l10n = AppLocalizations.of(context);
    return showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.reorderFailedTitle),
        content: Text(l10n.reorderFailedMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  bool _openingPendingDetail = false;

  void _consumePendingDetail(String? habitId) {
    if (habitId == null || _openingPendingDetail) return;
    _openingPendingDetail = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openingPendingDetail = false;
      if (!mounted) return;
      ref.read(pendingHabitDetailProvider.notifier).clear();
      _selectHabit(habitId);
      if (_twoPane) return;
      unawaited(
        Navigator.of(context).push(
          CupertinoPageRoute<void>(
            builder: (_) => HabitDetailPage(habitId: habitId),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // A tapped reminder notification asks for a habit's detail page.
    ref.listen(pendingHabitDetailProvider, (_, habitId) {
      _consumePendingDetail(habitId);
    });
    final pending = ref.read(pendingHabitDetailProvider);
    if (pending != null) _consumePendingDetail(pending);

    // Ctrl+N from the shell opens the new-habit form.
    ref.listen(newHabitRequestProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openForm());
      });
    });

    // Once the stored order catches up with the optimistic reorder,
    // drop the override so later external changes (e.g. a backup
    // restore) are never masked by it.
    ref.listen(habitsProvider, (_, next) {
      final stored = next.asData?.value;
      if (stored == null || !_optimisticOrder.matches(stored)) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_optimisticOrder.clear);
      });
    });

    final l10n = AppLocalizations.of(context);
    final habits = ref.watch(habitsProvider);
    final todayHabits = ref.watch(todayHabitsProvider);
    final actions = ref.read(habitActionsProvider);

    if ((habits.asData?.value.isNotEmpty) ?? false) {
      _sawHabitsThisSession = true;
    }
    // Reordering needs at least two habits and only exists in All.
    final habitCount = habits.asData?.value.length ?? 0;
    final canReorder = _segment == _HabitsSegment.all && habitCount >= 2;
    final editing = _editingAll && canReorder;

    // Selection is only meaningful while the habit exists.
    final allHabits = habits.asData?.value;
    final selectedId =
        allHabits != null &&
            allHabits.any((habit) => habit.id == _selectedHabitId)
        ? _selectedHabitId
        : null;
    _visibleHabits = switch (_segment) {
      _HabitsSegment.all => _optimisticOrder.apply(allHabits ?? const []),
      _HabitsSegment.today => [
        for (final progress
            in todayHabits.asData?.value ?? const <HabitDayProgress>[])
          progress.habit,
      ],
    };

    final listScaffold = CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.habitsTab),
            backgroundColor: glassNavBarBackground(context),
            border: null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (canReorder)
                  GlassPillButton(
                    key: ValueKey(
                      editing ? 'reorder-done-button' : 'reorder-edit-button',
                    ),
                    label: editing ? l10n.done : l10n.edit,
                    prominent: editing,
                    onPressed: () => setState(() => _editingAll = !editing),
                  ),
                if (!editing) ...[
                  if (canReorder) const SizedBox(width: 8),
                  GlassIconButton(
                    key: const ValueKey('add-habit-button'),
                    icon: CupertinoIcons.add,
                    semanticLabel: l10n.addHabit,
                    onPressed: () => unawaited(_openForm()),
                  ),
                ],
              ],
            ),
          ),
          if (_segment == _HabitsSegment.today &&
              (todayHabits.asData?.value.isNotEmpty ?? false))
            SliverToBoxAdapter(
              child: TodaySummary(
                today: ref.watch(todayProvider),
                completed: todayHabits.asData!.value
                    .where((progress) => progress.isComplete)
                    .length,
                total: todayHabits.asData!.value.length,
              ),
            ),
          if (_segment == _HabitsSegment.today)
            SliverToBoxAdapter(
              child: CountdownStrip(
                onTap: () =>
                    ref.read(shellTabRequestProvider.notifier).request(1),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              // Arrow keys move habit selection on desktop, so the
              // segmented control must not take keyboard focus.
              child: ExcludeFocus(
                child: CupertinoSlidingSegmentedControl<_HabitsSegment>(
                  groupValue: _segment,
                  onValueChanged: (segment) {
                    if (segment == null) return;
                    setState(() {
                      _segmentDirection = segment.index > _segment.index
                          ? 1
                          : -1;
                      _segment = segment;
                      // Switching segments leaves edit mode.
                      _editingAll = false;
                    });
                  },
                  children: {
                    _HabitsSegment.today: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        l10n.todaySegment,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _HabitsSegment.all: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        l10n.allSegment,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  },
                ),
              ),
            ),
          ),
          ..._bodySlivers(
            context,
            l10n,
            habits,
            todayHabits,
            actions,
            editing: editing,
          ),
          if (_segment == _HabitsSegment.today)
            const SliverToBoxAdapter(child: DailyNoteSection()),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomScrollClearance(context)),
          ),
        ],
      ),
    );

    final persistedWidth = ref.watch(
      settingsControllerProvider.select((s) => s.listPaneWidth),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        _twoPane = constraints.maxWidth >= _twoPaneMinWidth;
        if (!_twoPane) return listScaffold;
        final maxListWidth = (constraints.maxWidth - _minDetailPaneWidth)
            .clamp(_minListPaneWidth, _maxListPaneWidth)
            .toDouble();
        final listWidth = (_dragListPaneWidth ?? persistedWidth)
            .clamp(_minListPaneWidth, maxListWidth)
            .toDouble();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: listWidth, child: listScaffold),
            TwoPaneDivider(
              onDragDelta: (delta) {
                setState(() {
                  _dragListPaneWidth = (listWidth + delta)
                      .clamp(_minListPaneWidth, maxListWidth)
                      .toDouble();
                });
              },
              onDragEnd: () {
                final width = _dragListPaneWidth;
                setState(() => _dragListPaneWidth = null);
                if (width != null) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .setListPaneWidth(width);
                }
              },
            ),
            Expanded(
              child: HabitDetailPane(
                habitId: selectedId,
                onDeleted: () => setState(() => _selectedHabitId = null),
              ),
            ),
          ],
        );
      },
    );
  }
}
