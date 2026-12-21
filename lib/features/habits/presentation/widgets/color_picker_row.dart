import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/habit_colors.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final color in HabitColors.palette)
            Semantics(
              button: true,
              selected: selectedValue == color.toARGB32(),
              label: _colorName(l10n, color),
              onTap: () => onChanged(color.toARGB32()),
              child: GestureDetector(
                key: ValueKey('color-${color.toARGB32()}'),
                onTap: () => onChanged(color.toARGB32()),
                // 44pt hit area around the 34pt dot.
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: AnimatedScale(
                      scale: selectedValue == color.toARGB32() ? 1.12 : 1,
                      duration: AppMotion.duration(context, AppMotion.standard),
                      curve: AppMotion.spring,
                      child: AnimatedContainer(
                        duration: AppMotion.duration(
                          context,
                          AppMotion.standard,
                        ),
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
                          child: Icon(
                            CupertinoIcons.check_mark,
                            size: 16,
                            color: AppTheme.onFillColor(color),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _colorName(AppLocalizations l10n, Color color) {
    final index = HabitColors.palette.indexOf(color);
    return switch (index) {
      0 => l10n.colorNameBlue,
      1 => l10n.colorNameGreen,
      2 => l10n.colorNameTeal,
      3 => l10n.colorNameOrange,
      4 => l10n.colorNamePink,
      5 => l10n.colorNamePurple,
      6 => l10n.colorNameIndigo,
      _ => l10n.colorNameBrown,
    };
  }
}
