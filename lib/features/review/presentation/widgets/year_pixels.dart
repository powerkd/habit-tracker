import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/daily_notes/presentation/mood_style.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' as material;

/// What a pixel's color encodes.
enum PixelMode { mood, completion, focus }

/// Year in Pixels: one small square per day, weeks as columns,
/// Monday at the top. Blank days stay neutral grey — an empty
/// day is rest, not failure. Tapping a day opens its detail.
class YearPixels extends StatelessWidget {
  const YearPixels({
    super.key,
    required this.year,
    required this.summaries,
    required this.mode,
    required this.today,
    required this.onTapDay,
  });

  final int year;
  final Map<LocalDate, DaySummary> summaries;
  final PixelMode mode;
  final LocalDate today;
  final ValueChanged<LocalDate> onTapDay;

  @override
  Widget build(BuildContext context) {
    final jan1 = LocalDate(year, 1, 1);
    final firstMonday = weekStartOf(jan1);
    final dec31 = LocalDate(year, 12, 31);
    final weekCount = _daysBetween(firstMonday, dec31) ~/ 7 + 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 2.0;
        final cell = (constraints.maxWidth - gap * (weekCount - 1)) / weekCount;
        final size = cell.clamp(4.0, 14.0);
        final gridWidth = size * weekCount + gap * (weekCount - 1);
        final grid = SizedBox(
          width: gridWidth,
          child: Column(
            children: [
              for (var weekday = 1; weekday <= 7; weekday++)
                Padding(
                  padding: EdgeInsets.only(bottom: weekday == 7 ? 0 : gap),
                  child: Row(
                    children: [
                      for (var week = 0; week < weekCount; week++) ...[
                        if (week > 0) const SizedBox(width: gap),
                        _cell(
                          context,
                          firstMonday.addDays(week * 7 + weekday - 1),
                          size,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
        // Wide windows fit the whole year; narrow ones scroll.
        if (gridWidth <= constraints.maxWidth) return grid;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: grid,
        );
      },
    );
  }

  int _daysBetween(LocalDate from, LocalDate to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  Widget _cell(BuildContext context, LocalDate date, double size) {
    if (date.year != year) return SizedBox.square(dimension: size);
    final summary = summaries[date];
    final color = _color(context, date, summary);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '$date',
      child: GestureDetector(
        key: ValueKey('pixel-$date'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTapDay(date),
        child: material.Tooltip(
          message: _tooltip(l10n, date, summary),
          child: AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.standard),
            curve: AppMotion.standardCurve,
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * 0.28),
              border: date == today
                  ? Border.all(color: MoodStyle.terracotta, width: 1.2)
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  String _tooltip(AppLocalizations l10n, LocalDate date, DaySummary? summary) {
    if (summary == null) return '$date';
    final parts = <String>[
      '$date',
      if (summary.scheduledHabits > 0)
        l10n.reviewDayHabits(summary.completedHabits, summary.scheduledHabits),
      if (summary.focusMinutes > 0) l10n.reviewDayFocus(summary.focusMinutes),
      if (summary.note?.mood != null)
        MoodStyle.label(l10n, summary.note!.mood!),
    ];
    return parts.join(' · ');
  }

  Color _color(BuildContext context, LocalDate date, DaySummary? summary) {
    final blank = CupertinoColors.systemGrey
        .resolveFrom(context)
        .withValues(alpha: 0.16);
    if (date.isAfter(today) || summary == null) {
      return blank.withValues(alpha: 0.07);
    }
    return switch (mode) {
      PixelMode.mood =>
        summary.note?.mood == null
            ? blank
            : MoodStyle.color(summary.note!.mood!),
      PixelMode.completion => switch (summary.completionRatio) {
        null => blank,
        0 => blank,
        final ratio => MoodStyle.terracotta.withValues(
          alpha: 0.25 + 0.75 * ratio,
        ),
      },
      PixelMode.focus =>
        summary.focusMinutes == 0
            ? blank
            : MoodStyle.terracotta.withValues(
                alpha: 0.25 + 0.75 * (summary.focusMinutes / 120).clamp(0, 1),
              ),
    };
  }
}
