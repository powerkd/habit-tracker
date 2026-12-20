import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/daily_notes/presentation/daily_note_editor.dart';
import 'package:habit_tracker/features/daily_notes/presentation/mood_style.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String _percent(double? rate) =>
    rate == null ? '—' : '${(rate * 100).round()}%';

String _signedPercentPoints(double delta) {
  final points = (delta * 100).round();
  return points > 0 ? '+$points%' : '$points%';
}

/// Weekly review: quiet summary tiles, change vs. the previous
/// week, mood distribution, the week's marks, and the user's
/// own reflection. Facts and trends only — no trophies, no
/// "you failed" language.
class WeekReviewSection extends ConsumerStatefulWidget {
  const WeekReviewSection({
    super.key,
    required this.review,
    required this.previous,
    required this.reflection,
  });

  final WeekReview review;
  final WeekReview previous;
  final WeeklyReflection? reflection;

  @override
  ConsumerState<WeekReviewSection> createState() => _WeekReviewSectionState();
}

class _WeekReviewSectionState extends ConsumerState<WeekReviewSection> {
  final _reflectionController = TextEditingController();
  String? _syncedWeek;
  String _syncedText = '';

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  void _syncReflection() {
    final key = '${widget.review.weekStart}';
    if (key == _syncedWeek) return;
    _syncedWeek = key;
    _syncedText = widget.reflection?.text ?? '';
    _reflectionController.text = _syncedText;
  }

  Future<void> _saveReflection() async {
    await ref
        .read(dailyNoteActionsProvider)
        .saveReflection(
          weekStart: widget.review.weekStart,
          text: _reflectionController.text,
        );
    _syncedText = _reflectionController.text.trim();
  }

  @override
  Widget build(BuildContext context) {
    _syncReflection();
    final l10n = AppLocalizations.of(context);
    final review = widget.review;
    final previous = widget.previous;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final rateDelta =
        review.completionRate != null && previous.completionRate != null
        ? review.completionRate! - previous.completionRate!
        : null;
    final focusDelta = review.focusMinutes - previous.focusMinutes;

    return CupertinoListSection.insetGrouped(
      header: Text(
        l10n.reviewWeekOf(
          DateFormat.MMMd(l10n.localeName).format(
            DateTime(
              review.weekStart.year,
              review.weekStart.month,
              review.weekStart.day,
            ),
          ),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              _tile(
                context,
                label: l10n.reviewCompletion,
                value: _percent(review.completionRate),
                detail: '${review.completedDays}/${review.scheduledDays}',
              ),
              _tile(
                context,
                label: l10n.reviewFocusTime,
                value: l10n.focusMinutesUnit(review.focusMinutes),
                detail: '${review.focusSessions}',
              ),
              _tile(
                context,
                label: l10n.reviewTodosDone,
                value: '${review.todosCompleted}',
                detail: '',
              ),
              _tile(
                context,
                label: l10n.reviewMarks,
                value: '${review.notesCount}/7',
                detail: '',
              ),
            ],
          ),
        ),
        if (rateDelta != null || focusDelta != 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
            child: Text(
              [
                if (rateDelta != null)
                  l10n.reviewVsPrevious(_signedPercentPoints(rateDelta)),
                if (focusDelta != 0)
                  '${l10n.reviewFocusTime} '
                      '${focusDelta > 0 ? '+' : ''}'
                      '${l10n.focusMinutesUnit(focusDelta)}',
              ].join(' · '),
              style: TextStyle(fontSize: 13, color: secondary),
            ),
          ),
        if (review.moodCounts.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.reviewMoodDistribution,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          for (final mood in Mood.values)
            if (review.moodCounts[mood] != null)
              _moodBar(context, mood, review.moodCounts[mood]!),
          const SizedBox(height: 8),
        ],
        if (review.notes.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.reviewNotesThisWeek,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
          ),
          for (final note in review.notes)
            CupertinoListTile(
              key: ValueKey('week-note-${note.date}'),
              title: Text(note.text ?? MoodStyle.label(l10n, note.mood!)),
              subtitle: Text(
                DateFormat.MMMEd(l10n.localeName).format(
                  DateTime(note.date.year, note.date.month, note.date.day),
                ),
                style: TextStyle(color: secondary),
              ),
              trailing: note.mood == null ? null : MoodChip(mood: note.mood!),
              onTap: () => unawaited(
                showDailyNoteEditor(
                  context,
                  ref,
                  date: note.date,
                  existing: note,
                ),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Text(
            l10n.reviewReflectionLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: secondary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CupertinoTextField(
                  key: const ValueKey('week-reflection-field'),
                  controller: _reflectionController,
                  placeholder: l10n.reviewReflectionPlaceholder,
                  maxLines: 3,
                ),
              ),
              const SizedBox(width: 8),
              GlassPillButton(
                key: const ValueKey('week-reflection-save'),
                label: l10n.save,
                prominent: true,
                onPressed: () => unawaited(_saveReflection()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context, {
    required String label,
    required String value,
    required String detail,
  }) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            detail.isEmpty ? label : '$label · $detail',
            style: TextStyle(fontSize: 12, color: secondary),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _moodBar(BuildContext context, Mood mood, int count) {
    final maxCount = widget.review.moodCounts.values.fold(
      1,
      (a, b) => a > b ? a : b,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
      child: Row(
        children: [
          SizedBox(width: 78, child: MoodChip(mood: mood)),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.gentle),
                  curve: AppMotion.enter,
                  width: constraints.maxWidth * count / maxCount,
                  height: 8,
                  decoration: BoxDecoration(
                    color: MoodStyle.color(mood),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Recent daily marks history (newest first), tap to edit.
/// Shown under the weekly review so past sentences stay
/// reachable without opening the pixel grid.
class RecentNotesSection extends ConsumerWidget {
  const RecentNotesSection({super.key, required this.notes});

  /// Newest first.
  final List<DailyNote> notes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (notes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoListSection.insetGrouped(
      header: Text(l10n.dailyNoteHistory),
      children: [
        for (final note in notes.take(14))
          CupertinoListTile(
            key: ValueKey('history-note-${note.date}'),
            title: Text(
              note.text ??
                  (note.mood == null
                      ? '${note.date}'
                      : MoodStyle.label(l10n, note.mood!)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              DateFormat.yMMMEd(l10n.localeName).format(
                DateTime(note.date.year, note.date.month, note.date.day),
              ),
              style: TextStyle(color: secondary),
            ),
            trailing: note.mood == null ? null : MoodChip(mood: note.mood!),
            onTap: () => unawaited(
              showDailyNoteEditor(
                context,
                ref,
                date: note.date,
                existing: note,
              ),
            ),
          ),
      ],
    );
  }
}
