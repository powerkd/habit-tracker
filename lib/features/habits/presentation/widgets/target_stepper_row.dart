import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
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
            label: l10n.stepperDecreaseLabel,
            enabled: targetCount > minTarget,
            onTap: () => onChanged(targetCount - 1),
          ),
          SizedBox(
            width: 44,
            child: Center(
              child: Semantics(
                label: l10n.dailyTargetSemanticLabel(targetCount),
                child: ExcludeSemantics(
                  child: RollingNumber(
                    value: targetCount,
                    style: AppTextStyles.headline,
                  ),
                ),
              ),
            ),
          ),
          _StepButton(
            key: const ValueKey('target-plus'),
            icon: CupertinoIcons.add_circled,
            label: l10n.stepperIncreaseLabel,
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
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        // 44pt hit area around the 28pt glyph.
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedIconColor(
              icon: icon,
              size: 28,
              color: enabled
                  ? AppTheme.accentTextColor(context)
                  : CupertinoColors.tertiaryLabel.resolveFrom(context),
            ),
          ),
        ),
      ),
    );
  }
}
