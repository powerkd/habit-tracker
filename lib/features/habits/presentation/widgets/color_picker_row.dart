import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// Row of selectable habit colors; the selected one gets a ring.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selectedValue,
    required this.onChanged,
  });

  final int selectedValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        children: [
          for (final color in HabitColors.palette)
            GestureDetector(
              key: ValueKey('color-${color.toARGB32()}'),
              onTap: () => onChanged(color.toARGB32()),
              child: AnimatedScale(
                scale: selectedValue == color.toARGB32() ? 1.12 : 1,
                duration: AppMotion.duration(context, AppMotion.standard),
                curve: AppMotion.spring,
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.standard),
                  curve: AppMotion.standardCurve,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selectedValue == color.toARGB32()
                          ? CupertinoColors.label.resolveFrom(context)
                          : CupertinoColors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: AnimatedOpacity(
                    opacity: selectedValue == color.toARGB32() ? 1 : 0,
                    duration: AppMotion.duration(context, AppMotion.fast),
                    child: const Icon(
                      CupertinoIcons.check_mark,
                      size: 16,
                      color: CupertinoColors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
