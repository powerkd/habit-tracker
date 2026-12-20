import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/presentation/habit_form_page.dart';

/// Presents the create/edit habit form: a centered dialog on wide
/// (desktop) windows, the full-screen modal sheet elsewhere.
/// Either way it covers the shell chrome, iOS-style. Completes
/// when the form is dismissed.
Future<void> showHabitForm(
  BuildContext context, {
  Habit? habit,
  String? initialName,
}) {
  if (!isWideLayout(context)) {
    return Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => HabitFormPage(habit: habit, initialName: initialName),
      ),
    );
  }
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    barrierColor: CupertinoColors.black.withValues(alpha: 0.35),
    transitionDuration: AppMotion.duration(context, AppMotion.standard),
    pageBuilder: (dialogContext, _, _) =>
        _HabitFormDialog(habit: habit, initialName: initialName),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Centered, size-capped dialog hosting the form. Escape closes
/// it (key events from the text fields bubble up to this focus
/// node when unhandled).
class _HabitFormDialog extends StatelessWidget {
  const _HabitFormDialog({this.habit, this.initialName});

  final Habit? habit;
  final String? initialName;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Focus(
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: size.height - 64,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.dialog),
                boxShadow: AppShadows.lifted(context),
              ),
              child: ClipRSuperellipse(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.dialog),
                ),
                child: HabitFormPage(habit: habit, initialName: initialName),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
