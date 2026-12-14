import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';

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
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: selectedValue == color.toARGB32()
                      ? Border.all(
                          color: CupertinoColors.label.resolveFrom(context),
                          width: 2.5,
                        )
                      : null,
                ),
                child: selectedValue == color.toARGB32()
                    ? const Icon(
                        CupertinoIcons.check_mark,
                        size: 16,
                        color: CupertinoColors.white,
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
