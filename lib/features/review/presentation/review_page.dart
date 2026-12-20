import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/daily_notes/presentation/daily_note_editor.dart';
import 'package:habit_tracker/features/daily_notes/presentation/mood_style.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/review/application/review_providers.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/features/review/presentation/widgets/export_section.dart';
import 'package:habit_tracker/features/review/presentation/widgets/habit_overview_section.dart';
import 'package:habit_tracker/features/review/presentation/widgets/week_review_section.dart';
import 'package:habit_tracker/features/review/presentation/widgets/year_pixels.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Review destination: weekly review, cross-habit overview,
/// Year in Pixels, mark history, and data export. Everything
/// is computed live from local records.
class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  LocalDate? _weekStart;
  int? _year;
  PixelMode _mode = PixelMode.mood;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final currentWeek = weekStartOf(today);
    final weekStart = _weekStart ?? currentWeek;
    final year = _year ?? today.year;
    final data = ref.watch(reviewDataProvider);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.reviewTab),
            backgroundColor: glassNavBarBackground(context),
            border: null,
          ),
          SliverToBoxAdapter(
            child: data.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CupertinoActivityIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(l10n.loadErrorMessage)),
              ),
              data: (data) => _content(
                context,
                l10n: l10n,
                data: data,
                today: today,
                weekStart: weekStart,
                currentWeek: currentWeek,
                year: year,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomScrollClearance(context)),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context, {
    required AppLocalizations l10n,
    required ReviewData data,
    required LocalDate today,
    required LocalDate weekStart,
    required LocalDate currentWeek,
    required int year,
  }) {
    final review = computeWeekReview(
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      todos: data.todos,
      notes: data.notes,
      weekStart: weekStart,
      today: today,
    );
    final previous = computeWeekReview(
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      todos: data.todos,
      notes: data.notes,
      weekStart: weekStart.addDays(-7),
      today: today,
    );
    final reflection = data.reflections
        .where((candidate) => candidate.weekStart == weekStart)
        .firstOrNull;
    final overview = computeHabitOverview(
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      today: today,
    );
    final weekdayRates = weekdayCompletionRates(
      habits: data.habits,
      checkIns: data.checkIns,
      today: today,
    );
    final summaries = summarizeYear(
      year: year,
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      todos: data.todos,
      notes: data.notes,
    );
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              GlassIconButton(
                key: const ValueKey('review-prev-week'),
                icon: CupertinoIcons.chevron_left,
                semanticLabel: l10n.reviewPreviousWeek,
                onPressed: () =>
                    setState(() => _weekStart = weekStart.addDays(-7)),
              ),
              Expanded(
                child: Text(
                  '${DateFormat.MMMd(l10n.localeName).format(DateTime(weekStart.year, weekStart.month, weekStart.day))}'
                  ' – '
                  '${DateFormat.MMMd(l10n.localeName).format(DateTime(review.weekEnd.year, review.weekEnd.month, review.weekEnd.day))}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              GlassIconButton(
                key: const ValueKey('review-next-week'),
                icon: CupertinoIcons.chevron_right,
                semanticLabel: l10n.reviewNextWeek,
                onPressed: weekStart.isBefore(currentWeek)
                    ? () => setState(() => _weekStart = weekStart.addDays(7))
                    : null,
              ),
            ],
          ),
        ),
        CrossfadeSlide(
          key: ValueKey('week-$weekStart'),
          child: WeekReviewSection(
            review: review,
            previous: previous,
            reflection: reflection,
          ),
        ),
        HabitOverviewSection(overview: overview, weekdayRates: weekdayRates),
        CupertinoListSection.insetGrouped(
          header: Text(l10n.reviewYearPixels),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Row(
                children: [
                  GlassIconButton(
                    key: const ValueKey('review-prev-year'),
                    icon: CupertinoIcons.chevron_left,
                    semanticLabel: l10n.reviewPreviousYear,
                    onPressed: () => setState(() => _year = year - 1),
                  ),
                  Expanded(
                    child: Text(
                      '$year',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  GlassIconButton(
                    key: const ValueKey('review-next-year'),
                    icon: CupertinoIcons.chevron_right,
                    semanticLabel: l10n.reviewNextYear,
                    onPressed: year < today.year
                        ? () => setState(() => _year = year + 1)
                        : null,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: ExcludeFocus(
                child: CupertinoSlidingSegmentedControl<PixelMode>(
                  groupValue: _mode,
                  onValueChanged: (mode) {
                    if (mode != null) setState(() => _mode = mode);
                  },
                  children: {
                    PixelMode.mood: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(l10n.reviewModeMood),
                    ),
                    PixelMode.completion: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(l10n.reviewModeCompletion),
                    ),
                    PixelMode.focus: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(l10n.reviewModeFocus),
                    ),
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: YearPixels(
                year: year,
                summaries: summaries,
                mode: _mode,
                today: today,
                onTapDay: (date) =>
                    unawaited(_showDayDetail(context, data, date)),
              ),
            ),
            if (_mode == PixelMode.mood)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    for (final mood in Mood.values) MoodChip(mood: mood),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Text(
                  l10n.reviewNoData,
                  style: TextStyle(fontSize: 12, color: secondary),
                ),
              ),
          ],
        ),
        RecentNotesSection(notes: data.notes),
        ExportSection(weekStart: weekStart),
      ],
    );
  }

  Future<void> _showDayDetail(
    BuildContext context,
    ReviewData data,
    LocalDate date,
  ) async {
    final l10n = AppLocalizations.of(context);
    final summary = summarizeDay(
      date: date,
      habits: data.habits,
      checkIns: data.checkIns,
      focusSessions: data.focusSessions,
      todos: data.todos,
      notes: data.notes,
    );
    final note = summary.note;
    final edit = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(
          DateFormat.yMMMEd(l10n.localeName)
              .format(DateTime(date.year, date.month, date.day)),
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (summary.scheduledHabits > 0)
                Text(
                  l10n.reviewDayHabits(
                    summary.completedHabits,
                    summary.scheduledHabits,
                  ),
                ),
              if (summary.focusMinutes > 0)
                Text(l10n.reviewDayFocus(summary.focusMinutes)),
              if (summary.todosCompleted > 0)
                Text(l10n.reviewDayTodos(summary.todosCompleted)),
              if (note?.mood != null) ...[
                const SizedBox(height: 6),
                MoodChip(mood: note!.mood!),
              ],
              if (note?.text != null) ...[
                const SizedBox(height: 6),
                Text(note!.text!),
              ],
              if (!summary.hasAnyMark) Text(l10n.reviewNoData),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.ok),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.edit),
          ),
        ],
      ),
    );
    if ((edit ?? false) && context.mounted) {
      await showDailyNoteEditor(context, ref, date: date, existing: note);
    }
  }
}
