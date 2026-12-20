import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/habits/presentation/schedule_summary.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Seven weekday toggles (Mon..Sun) plus Every day / Weekdays presets.
class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  final WeekdaySchedule schedule;
  final ValueChanged<WeekdaySchedule> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (
                var weekday = DateTime.monday;
                weekday <= DateTime.sunday;
                weekday++
              ) ...[
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('weekday-$weekday'),
                    onTap: () => onChanged(schedule.toggle(weekday)),
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: AnimatedContainer(
                          duration: AppMotion.duration(
                            context,
                            AppMotion.standard,
                          ),
                          curve: AppMotion.standardCurve,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: schedule.includes(weekday)
                                ? accent
                                : CupertinoColors.tertiarySystemFill
                                      .resolveFrom(context),
                            borderRadius: BorderRadius.circular(
                              AppRadius.group,
                            ),
                          ),
                          child: AnimatedDefaultTextStyle(
                            duration: AppMotion.duration(
                              context,
                              AppMotion.standard,
                            ),
                            curve: AppMotion.standardCurve,
                            style: TextStyle(
                              color: schedule.includes(weekday)
                                  ? CupertinoColors.white
                                  : CupertinoColors.label.resolveFrom(context),
                              fontWeight: FontWeight.w600,
                            ),
                            child: Text(weekdayShortLabel(l10n, weekday)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (weekday != DateTime.sunday) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => onChanged(WeekdaySchedule.everyDay),
                child: Text(l10n.everyDay),
              ),
              const SizedBox(width: 20),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => onChanged(const WeekdaySchedule(0x1F)),
                child: Text(l10n.weekdaysPreset),
              ),
            ],
          ),
          AnimatedSize(
            duration: AppMotion.duration(context, AppMotion.standard),
            curve: AppMotion.enter,
            alignment: Alignment.topLeft,
            child: schedule.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.scheduleRequiredHint,
                      style: TextStyle(
                        color: CupertinoColors.destructiveRed.resolveFrom(
                          context,
                        ),
                        fontSize: 13,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
