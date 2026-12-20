import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Daily target count with − / + steppers, clamped to 1..20.
class TargetStepperRow extends StatelessWidget {
  const TargetStepperRow({
    super.key,
    required this.targetCount,
    required this.onChanged,
  });

  static const int minTarget = 1;
  static const int maxTarget = 20;

  final int targetCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoListTile(
      title: Text(l10n.dailyTargetLabel),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            key: const ValueKey('target-minus'),
            icon: CupertinoIcons.minus_circle,
            enabled: targetCount > minTarget,
            onTap: () => onChanged(targetCount - 1),
          ),
          SizedBox(
            width: 44,
            child: Center(
              child: RollingNumber(
                value: targetCount,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _StepButton(
            key: const ValueKey('target-plus'),
            icon: CupertinoIcons.add_circled,
            enabled: targetCount < maxTarget,
            onTap: () => onChanged(targetCount + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: AnimatedIconColor(
          icon: icon,
          size: 28,
          color: enabled
              ? CupertinoTheme.of(context).primaryColor
              : CupertinoColors.tertiaryLabel.resolveFrom(context),
        ),
      ),
    );
  }
}
