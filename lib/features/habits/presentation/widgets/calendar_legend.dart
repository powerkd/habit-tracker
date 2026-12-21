import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// One-line legend naming the calendar day states, with a small
/// sample of each. Wraps instead of truncating at large text sizes.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, required this.habitColor});

  final Color habitColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    Widget sample({Color? fill, Color? outline, bool dot = false}) {
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: outline == null
              ? null
              : Border.all(color: outline, width: 1.2),
        ),
        child: dot
            ? Center(
                child: Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(
                    color: secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            : null,
      );
    }

    Widget item(Widget swatch, String label) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          swatch,
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.secondary.copyWith(color: secondary),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 6,
        children: [
          item(sample(fill: habitColor), l10n.calendarLegendCompleted),
          item(
            sample(
              fill: habitColor.withValues(alpha: 0.18),
              outline: habitColor,
            ),
            l10n.calendarLegendPartial,
          ),
          item(sample(dot: true), l10n.calendarLegendMissed),
          item(
            sample(
              fill: CupertinoColors.tertiarySystemFill.resolveFrom(context),
            ),
            l10n.calendarLegendRest,
          ),
        ],
      ),
    );
  }
}
