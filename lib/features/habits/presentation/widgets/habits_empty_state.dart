import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// Centered icon + title + message used for the no-habits and
/// rest-day states, with an optional primary action and example
/// chips so a first-run user is never at a dead end.
class HabitsEmptyState extends StatelessWidget {
  const HabitsEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.examples = const [],
  });

  final IconData icon;
  final String title;
  final String message;

  /// Prominent glass pill under the message, when given.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Example habit names; tapping one opens the form prefilled.
  final List<(String, VoidCallback)> examples;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    return Center(
      child: FadeSlideIn(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 52,
                color: theme.primaryColor.withValues(alpha: 0.75),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: theme.textTheme.navLargeTitleTextStyle.copyWith(
                  fontSize: 22,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: theme.textTheme.textStyle.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                GlassPillButton(
                  key: const ValueKey('empty-state-action'),
                  label: actionLabel!,
                  prominent: true,
                  onPressed: onAction,
                ),
              ],
              if (examples.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (label, onTap) in examples)
                      _ExampleChip(label: label, onTap: onTap),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet outlined chip suggesting a first habit.
class _ExampleChip extends StatelessWidget {
  const _ExampleChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: ValueKey('example-chip-$label'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: CupertinoColors.separator.resolveFrom(context),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(fontSize: 14, color: secondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
