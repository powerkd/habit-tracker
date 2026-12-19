import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// Centered icon + title + message used for the no-habits and
/// rest-day states.
class HabitsEmptyState extends StatelessWidget {
  const HabitsEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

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
            ],
          ),
        ),
      ),
    );
  }
}
