part of 'habits_page.dart';

/// Keyboard selection/check-in and list body construction for
/// [HabitsPage], split out to keep the page file readable.
extension _HabitsPageSections on _HabitsPageState {
  /// Desktop keyboard: arrows move the selection through the
  /// visible list, Enter/Space checks the selected habit in and
  /// `-`/Backspace removes one check-in (only when it is
  /// scheduled today). Text fields live in the
  /// form dialog/sheet on another route, so they never see this.
  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent || _editingAll || !mounted) return false;
    // Only while the habits list itself is visible: not on the
    // settings destination, under a modal form, or behind a
    // pushed detail page.
    if (ref.read(activeDestinationProvider) != 0) return false;
    if (Navigator.of(context, rootNavigator: true).canPop()) return false;
    if (Navigator.of(context).canPop()) return false;
    // Never steal keys from an inline text field (daily note):
    // Space/Backspace/arrows belong to typing there.
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null &&
        focusContext.findAncestorWidgetOfExactType<EditableText>() != null) {
      return false;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (_visibleHabits.isEmpty) return false;
      final current = _visibleHabits.indexWhere(
        (habit) => habit.id == _selectedHabitId,
      );
      final delta = key == LogicalKeyboardKey.arrowDown ? 1 : -1;
      final next = current < 0
          ? (delta > 0 ? 0 : _visibleHabits.length - 1)
          : (current + delta).clamp(0, _visibleHabits.length - 1);
      _selectHabit(_visibleHabits[next].id, fromKeyboard: true);
      return true;
    }
    final decrement =
        key == LogicalKeyboardKey.minus ||
        key == LogicalKeyboardKey.numpadSubtract ||
        key == LogicalKeyboardKey.backspace;
    if (decrement ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      final id = _selectedHabitId;
      if (id == null) return false;
      final today = ref.read(todayHabitsProvider).asData?.value ?? const [];
      final progress = today
          .where((candidate) => candidate.habit.id == id)
          .firstOrNull;
      if (progress == null) return false;
      if (decrement) {
        if (progress.count == 0) return false;
        unawaited(ref.read(habitActionsProvider).decrement(id));
      } else {
        unawaited(ref.read(habitActionsProvider).increment(id));
      }
      return true;
    }
    return false;
  }

  /// Context-menu delete: same confirmation as the edit form.
  Future<void> _confirmDeleteHabit(Habit habit, HabitActions actions) async {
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
    if (_selectedHabitId == habit.id) _selectHabit(null);
    await actions.delete(habit.id);
  }

  /// Context-menu "move to top": a reorder to index 0 through
  /// the same optimistic path as drag-reorder.
  Future<void> _moveHabitToTop(
    List<Habit> ordered,
    Habit habit,
    HabitActions actions,
  ) async {
    final index = ordered.indexWhere((candidate) => candidate.id == habit.id);
    if (index <= 0) return;
    await _onReorder(ordered, index, 0, actions);
  }

  List<Widget> _bodySlivers(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<Habit>> habits,
    AsyncValue<List<HabitDayProgress>> todayHabits,
    HabitActions actions, {
    required bool editing,
  }) {
    return habits.when(
      loading: () => const [_loadingSliver],
      error: (_, _) => [_messageSliver(l10n.loadErrorMessage)],
      data: (allHabits) {
        if (allHabits.isEmpty) {
          // First launch with no habits: a quiet welcome instead
          // of the plain empty state. Skippable; creating a habit
          // or skipping persists the seen flag. Existing users
          // with habits never reach this (see onboarding.dart).
          final showWelcome = shouldShowOnboarding(
            onboardingSeen: ref
                .watch(settingsControllerProvider)
                .onboardingSeen,
            hasHabits: false,
            sawHabitsThisSession: _sawHabitsThisSession,
          );
          void markSeen() => ref
              .read(settingsControllerProvider.notifier)
              .markOnboardingSeen();
          return [
            _messageSliver(
              showWelcome ? l10n.onboardingWelcomeTitle : l10n.habitsEmptyTitle,
              icon: CupertinoIcons.check_mark_circled,
              message: showWelcome
                  ? l10n.onboardingWelcomeMessage
                  : l10n.habitsEmptyMessage,
              actionLabel: l10n.addFirstHabit,
              onAction: () {
                if (showWelcome) markSeen();
                unawaited(_openForm());
              },
              skipLabel: showWelcome ? l10n.onboardingSkip : null,
              onSkip: showWelcome ? markSeen : null,
              examples: [
                for (final name in [
                  l10n.exampleHabitWater,
                  l10n.exampleHabitExercise,
                  l10n.exampleHabitReading,
                ])
                  (
                    name,
                    () {
                      if (showWelcome) markSeen();
                      unawaited(_openForm(null, name));
                    },
                  ),
              ],
            ),
          ];
        }
        if (_segment == _HabitsSegment.all) {
          final ordered = _optimisticOrder.apply(allHabits);
          return [
            SliverToBoxAdapter(
              child: CrossfadeSlide(
                direction: _segmentDirection,
                child: AllHabitsSection(
                  key: const ValueKey('segment-all'),
                  habits: ordered,
                  editing: editing,
                  selectedHabitId: _twoPane ? _selectedHabitId : null,
                  focusHabitId: _selectionFromKeyboard
                      ? _selectedHabitId
                      : null,
                  onTapHabit: _openDetail,
                  onEditHabit: (habit) => unawaited(_openForm(habit)),
                  onDeleteHabit: (habit) =>
                      unawaited(_confirmDeleteHabit(habit, actions)),
                  onMoveHabitToTop: (habit) =>
                      unawaited(_moveHabitToTop(ordered, habit, actions)),
                  onReorder: (oldIndex, newIndex) => unawaited(
                    _onReorder(ordered, oldIndex, newIndex, actions),
                  ),
                ),
              ),
            ),
          ];
        }
        return todayHabits.when(
          loading: () => const [_loadingSliver],
          error: (_, _) => [_messageSliver(l10n.loadErrorMessage)],
          data: (progressList) {
            if (progressList.isEmpty) {
              return [
                _messageSliver(
                  l10n.todayEmptyTitle,
                  icon: CupertinoIcons.moon,
                  message: l10n.todayEmptyMessage,
                  actionLabel: l10n.viewAllHabits,
                  onAction: _showAllSegment,
                ),
              ];
            }
            return [
              SliverToBoxAdapter(
                child: CrossfadeSlide(
                  direction: _segmentDirection,
                  child: TodayHabitsSection(
                    key: const ValueKey('segment-today'),
                    progressList: progressList,
                    selectedHabitId: _twoPane ? _selectedHabitId : null,
                    focusHabitId: _selectionFromKeyboard
                        ? _selectedHabitId
                        : null,
                    onIncrement: (id) => unawaited(actions.increment(id)),
                    onDecrement: (id) => unawaited(actions.decrement(id)),
                    onTapHabit: _openDetail,
                  ),
                ),
              ),
            ];
          },
        );
      },
    );
  }
}

const _loadingSliver = SliverFillRemaining(
  hasScrollBody: false,
  child: Center(child: CupertinoActivityIndicator()),
);

Widget _messageSliver(
  String title, {
  IconData icon = CupertinoIcons.exclamationmark_circle,
  String message = '',
  String? actionLabel,
  VoidCallback? onAction,
  List<(String, VoidCallback)> examples = const [],
  String? skipLabel,
  VoidCallback? onSkip,
}) {
  return SliverFillRemaining(
    hasScrollBody: false,
    child: HabitsEmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      examples: examples,
      skipLabel: skipLabel,
      onSkip: onSkip,
    ),
  );
}
