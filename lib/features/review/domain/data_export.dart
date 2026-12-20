import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/review/domain/review_stats.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

/// Human-readable exports (CSV / Markdown). These are for
/// analysis and keeping, not restore — the versioned JSON
/// backup remains the only importable format, and the UI says
/// so next to every export button.
///
/// Headings are English column names for CSV (stable for
/// spreadsheets/scripts); Markdown labels are injected by the
/// caller so the document follows the app language.

String _csvField(Object? value) {
  final text = value?.toString() ?? '';
  if (text.contains(',') ||
      text.contains('"') ||
      text.contains('\n') ||
      text.contains('\r')) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

String _csv(List<List<Object?>> rows) =>
    rows.map((row) => row.map(_csvField).join(',')).join('\n');

/// date,habit,count,target,completed — one row per check-in.
String checkInsCsv(List<Habit> habits, List<CheckIn> checkIns) {
  final names = {for (final habit in habits) habit.id: habit.name};
  final sorted = [...checkIns]
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0
          ? byDate
          : (names[a.habitId] ?? '').compareTo(names[b.habitId] ?? '');
    });
  return _csv([
    ['date', 'habit', 'count', 'target', 'completed'],
    for (final checkIn in sorted)
      [
        checkIn.date,
        names[checkIn.habitId] ?? checkIn.habitId,
        checkIn.count,
        checkIn.targetSnapshot,
        checkIn.isComplete,
      ],
  ]);
}

/// date,started_at,habit,planned_minutes,actual_minutes,status
String focusSessionsCsv(List<Habit> habits, List<FocusSession> sessions) {
  final names = {for (final habit in habits) habit.id: habit.name};
  final sorted = [...sessions]
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  return _csv([
    [
      'date',
      'started_at',
      'habit',
      'planned_minutes',
      'actual_minutes',
      'status',
    ],
    for (final session in sorted)
      [
        session.startedAt.toLocal().toIso8601String().substring(0, 10),
        session.startedAt.toUtc().toIso8601String(),
        session.habitId == null ? '' : (names[session.habitId] ?? ''),
        session.plannedMinutes,
        (session.actualSeconds / 60).toStringAsFixed(1),
        session.status.name,
      ],
  ]);
}

/// title,due_date,priority,completed_at
String todosCsv(List<Todo> todos) {
  final sorted = [...todos]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return _csv([
    ['title', 'due_date', 'priority', 'completed_at', 'note'],
    for (final todo in sorted)
      [
        todo.title,
        todo.dueDate,
        todo.priority.name,
        todo.completedAt?.toUtc().toIso8601String() ?? '',
        todo.note ?? '',
      ],
  ]);
}

/// date,mood,energy,text — mood as its stable enum name.
String dailyNotesCsv(List<DailyNote> notes) {
  final sorted = [...notes]..sort((a, b) => a.date.compareTo(b.date));
  return _csv([
    ['date', 'mood', 'energy', 'text'],
    for (final note in sorted)
      [note.date, note.mood?.name ?? '', note.energy ?? '', note.text ?? ''],
  ]);
}

/// Localized labels for Markdown exports, supplied by the UI.
class ExportLabels {
  const ExportLabels({
    required this.weekReviewTitle,
    required this.completion,
    required this.focusMinutes,
    required this.todosCompleted,
    required this.notes,
    required this.reflection,
    required this.dailyNotesTitle,
    required this.moodLabel,
  });

  final String weekReviewTitle;
  final String completion;
  final String focusMinutes;
  final String todosCompleted;
  final String notes;
  final String reflection;
  final String dailyNotesTitle;
  final String Function(Mood mood) moodLabel;
}

String _percent(double? rate) =>
    rate == null ? '—' : '${(rate * 100).round()}%';

/// One week as a Markdown document for a notes app.
String weeklyReviewMarkdown({
  required WeekReview review,
  required ExportLabels labels,
  String? reflection,
}) {
  final buffer = StringBuffer()
    ..writeln(
      '# ${labels.weekReviewTitle} ${review.weekStart} – ${review.weekEnd}',
    )
    ..writeln()
    ..writeln(
      '- ${labels.completion}: ${_percent(review.completionRate)} '
      '(${review.completedDays}/${review.scheduledDays})',
    )
    ..writeln('- ${labels.focusMinutes}: ${review.focusMinutes}')
    ..writeln('- ${labels.todosCompleted}: ${review.todosCompleted}')
    ..writeln('- ${labels.notes}: ${review.notesCount}');
  if (review.moodCounts.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(
        [
          for (final mood in Mood.values)
            if (review.moodCounts[mood] != null)
              '${labels.moodLabel(mood)} × ${review.moodCounts[mood]}',
        ].join(' · '),
      );
  }
  if (review.notes.isNotEmpty) {
    buffer.writeln();
    for (final note in review.notes) {
      final mood = note.mood == null
          ? ''
          : ' (${labels.moodLabel(note.mood!)})';
      buffer.writeln('- ${note.date}$mood ${note.text ?? ''}'.trimRight());
    }
  }
  final text = reflection?.trim();
  if (text != null && text.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## ${labels.reflection}')
      ..writeln()
      ..writeln(text);
  }
  return buffer.toString().trimRight();
}

/// All daily notes as a Markdown journal, oldest first.
String dailyNotesMarkdown(List<DailyNote> notes, ExportLabels labels) {
  final sorted = [...notes]..sort((a, b) => a.date.compareTo(b.date));
  final buffer = StringBuffer()..writeln('# ${labels.dailyNotesTitle}');
  for (final note in sorted) {
    buffer
      ..writeln()
      ..writeln('## ${note.date}');
    final mood = note.mood;
    if (mood != null) {
      buffer.writeln(labels.moodLabel(mood));
    }
    final text = note.text;
    if (text != null) buffer.writeln(text);
  }
  return buffer.toString().trimRight();
}
