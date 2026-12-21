import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Short localized label for a weekday (Monday = 1 .. Sunday = 7).
String weekdayShortLabel(AppLocalizations l10n, int weekday) {
  return switch (weekday) {
    DateTime.monday => l10n.weekdayShort1,
    DateTime.tuesday => l10n.weekdayShort2,
    DateTime.wednesday => l10n.weekdayShort3,
    DateTime.thursday => l10n.weekdayShort4,
    DateTime.friday => l10n.weekdayShort5,
    DateTime.saturday => l10n.weekdayShort6,
    _ => l10n.weekdayShort7,
  };
}

/// Medium weekday label for summaries ("Mon" / 「一」), where the
/// single-letter short label would be ambiguous in English.
String weekdayMediumLabel(AppLocalizations l10n, int weekday) {
  return switch (weekday) {
    DateTime.monday => l10n.weekdayMedium1,
    DateTime.tuesday => l10n.weekdayMedium2,
    DateTime.wednesday => l10n.weekdayMedium3,
    DateTime.thursday => l10n.weekdayMedium4,
    DateTime.friday => l10n.weekdayMedium5,
    DateTime.saturday => l10n.weekdayMedium6,
    _ => l10n.weekdayMedium7,
  };
}

/// Full weekday name for accessibility labels ("Monday" / 「星期一」).
String weekdayFullLabel(AppLocalizations l10n, int weekday) {
  return switch (weekday) {
    DateTime.monday => l10n.weekdayFull1,
    DateTime.tuesday => l10n.weekdayFull2,
    DateTime.wednesday => l10n.weekdayFull3,
    DateTime.thursday => l10n.weekdayFull4,
    DateTime.friday => l10n.weekdayFull5,
    DateTime.saturday => l10n.weekdayFull6,
    _ => l10n.weekdayFull7,
  };
}

/// Human summary of a schedule, e.g. "Every day", "Weekdays",
/// "Mon, Wed, Fri" / 「週一、週三、週五」.
String scheduleSummary(AppLocalizations l10n, WeekdaySchedule schedule) {
  const weekdaysMask = 0x1F; // Mon..Fri
  const weekendsMask = 0x60; // Sat..Sun
  if (schedule == WeekdaySchedule.everyDay) return l10n.everyDay;
  if (schedule.mask == weekdaysMask) return l10n.weekdaysPreset;
  if (schedule.mask == weekendsMask) return l10n.weekendsPreset;
  final separator = l10n.localeName.startsWith('zh') ? '、' : ', ';
  return [
    for (final weekday in schedule.weekdays.toList()..sort())
      l10n.weekdaySummaryItem(weekdayMediumLabel(l10n, weekday)),
  ].join(separator);
}

/// Formats minutes-after-midnight as 24-hour `HH:mm`.
String formatReminderMinutes(int minutes) {
  final hour = (minutes ~/ 60).toString().padLeft(2, '0');
  final minute = (minutes % 60).toString().padLeft(2, '0');
  return '$hour:$minute';
}
