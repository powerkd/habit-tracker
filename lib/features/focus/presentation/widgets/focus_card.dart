import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/focus/application/focus_providers.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Focus timer card: presets + custom duration, optional habit
/// link, and while running a calm horizon line whose terracotta
/// sun travels as time passes (echoing the Daymark icon).
class FocusCard extends ConsumerStatefulWidget {
  const FocusCard({super.key});

  @override
  ConsumerState<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends ConsumerState<FocusCard> {
  int _minutes = 25;
  String? _habitId;
  bool _habitTouched = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timer = ref.watch(focusTimerProvider);
    final habits = ref.watch(habitsProvider).asData?.value ?? const [];
    // Preselection from the habit detail page, until user changes it.
    if (!_habitTouched) {
      _habitId = ref.watch(pendingFocusHabitProvider);
    }
    final linkedHabit = habits.where((h) => h.id == _habitId).firstOrNull;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.focusSection),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: timer.session == null
              ? _idleBody(context, l10n, secondary, linkedHabit?.name)
              : _activeBody(context, l10n, secondary, timer),
        ),
      ],
    );
  }

  Widget _idleBody(
    BuildContext context,
    AppLocalizations l10n,
    Color secondary,
    String? linkedHabitName,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.focusEmptyHint, style: TextStyle(color: secondary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in [25, 50, 90])
              _chip(
                context,
                label: l10n.focusMinutesUnit(preset),
                selected: _minutes == preset,
                onTap: () => setState(() => _minutes = preset),
              ),
            _chip(
              context,
              label: l10n.focusCustom,
              selected: ![25, 50, 90].contains(_minutes),
              onTap: () => unawaited(_pickCustom(context, l10n)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CupertinoButton(
                key: const ValueKey('focus-habit-picker'),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                onPressed: () => unawaited(_pickHabit(context, l10n)),
                child: Text(
                  '${l10n.focusLinkedHabit}: '
                  '${linkedHabitName ?? l10n.focusNoHabit}',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
            GlassPillButton(
              key: const ValueKey('focus-start'),
              label: l10n.focusStart,
              prominent: true,
              onPressed: () => unawaited(
                ref
                    .read(focusTimerProvider.notifier)
                    .start(plannedMinutes: _minutes, habitId: _habitId),
              ),
            ),
          ],
        ),
        _todayTotal(context, l10n, secondary),
      ],
    );
  }

  Widget _activeBody(
    BuildContext context,
    AppLocalizations l10n,
    Color secondary,
    FocusTimerState timer,
  ) {
    final session = timer.session!;
    final habits = ref.watch(habitsProvider).asData?.value ?? const [];
    final habitName = habits
        .where((h) => h.id == session.habitId)
        .firstOrNull
        ?.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              formatFocusRemaining(timer.remainingSeconds),
              key: const ValueKey('focus-remaining'),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                [
                  timer.isPaused ? l10n.focusPaused : l10n.focusRunning,
                  ?habitName,
                ].join(' · '),
                style: TextStyle(color: secondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _HorizonProgress(progress: timer.progress),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            GlassPillButton(
              key: const ValueKey('focus-pause-resume'),
              label: timer.isPaused ? l10n.focusResume : l10n.focusPause,
              prominent: true,
              onPressed: () => unawaited(
                timer.isPaused
                    ? ref.read(focusTimerProvider.notifier).resume()
                    : ref.read(focusTimerProvider.notifier).pause(),
              ),
            ),
            GlassPillButton(
              label: l10n.focusExtend,
              onPressed: () => unawaited(
                ref.read(focusTimerProvider.notifier).extendFiveMinutes(),
              ),
            ),
            GlassPillButton(
              key: const ValueKey('focus-cancel'),
              label: l10n.focusCancel,
              onPressed: () =>
                  unawaited(ref.read(focusTimerProvider.notifier).cancel()),
            ),
          ],
        ),
      ],
    );
  }

  Widget _todayTotal(
    BuildContext context,
    AppLocalizations l10n,
    Color secondary,
  ) {
    final recent =
        ref.watch(recentFocusSessionsProvider).asData?.value ?? const [];
    final today = LocalDate.today();
    var seconds = 0;
    for (final session in recent) {
      if (session.status == FocusStatus.completed &&
          LocalDate.fromDateTime(session.startedAt) == today) {
        seconds += session.actualSeconds;
      }
    }
    if (seconds == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        l10n.focusTodayTotal(seconds ~/ 60),
        style: TextStyle(color: secondary, fontSize: 13),
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.duration(context, AppMotion.fast),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.18)
              : CupertinoColors.tertiarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Future<void> _pickCustom(BuildContext context, AppLocalizations l10n) async {
    final controller = TextEditingController(text: '$_minutes');
    final picked = await showCupertinoDialog<int>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.focusCustomTitle),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            keyboardType: TextInputType.number,
            placeholder: l10n.focusCustomHint,
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () =>
                Navigator.of(dialogContext)
                    .pop(int.tryParse(controller.text.trim())),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    if (picked != null && picked >= 1 && picked <= 480 && mounted) {
      setState(() => _minutes = picked);
    }
  }

  Future<void> _pickHabit(BuildContext context, AppLocalizations l10n) async {
    final habits = ref.read(habitsProvider).asData?.value ?? const [];
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(l10n.focusLinkedHabit),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              setState(() {
                _habitId = null;
                _habitTouched = true;
              });
              Navigator.of(sheetContext).pop();
            },
            child: Text(l10n.focusNoHabit),
          ),
          for (final habit in habits)
            CupertinoActionSheetAction(
              onPressed: () {
                setState(() {
                  _habitId = habit.id;
                  _habitTouched = true;
                });
                Navigator.of(sheetContext).pop();
              },
              child: Text(habit.name),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }
}

/// Horizon line with a terracotta sun dot travelling along it.
class _HorizonProgress extends StatelessWidget {
  const _HorizonProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 7,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: CupertinoColors.separator.resolveFrom(context),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 7,
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.fast),
                  width: width * progress.clamp(0.0, 1.0),
                  height: 2,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC99A68),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Positioned(
                left: (width * progress.clamp(0.0, 1.0)) - 6,
                top: 2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC99A68),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
