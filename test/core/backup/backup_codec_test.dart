import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

void main() {
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    note: '20 pages',
    colorValue: 0xFF007AFF,
    targetCount: 2,
    schedule: WeekdaySchedule.fromWeekdays({1, 3, 5}),
    reminderMinutes: 1260,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 12, 1, 8),
    updatedAt: DateTime.utc(2026, 12, 2, 9),
  );
  final checkIn = CheckIn(
    habitId: 'habit-1',
    date: LocalDate(2026, 12, 14),
    count: 2,
    targetSnapshot: 2,
  );
  final focusSession = FocusSession(
    id: 'focus-1',
    habitId: 'habit-1',
    startedAt: DateTime.utc(2026, 12, 14, 9),
    endedAt: DateTime.utc(2026, 12, 14, 9, 25),
    plannedMinutes: 25,
    actualSeconds: 1500,
    accumulatedSeconds: 1500,
    status: FocusStatus.completed,
    createdAt: DateTime.utc(2026, 12, 14, 9),
    updatedAt: DateTime.utc(2026, 12, 14, 9, 25),
  );
  final todo = Todo(
    id: 'todo-1',
    title: 'Buy milk',
    dueDate: LocalDate(2026, 12, 15),
    reminderMinutes: 9 * 60,
    priority: TodoPriority.high,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 12, 14, 8),
    updatedAt: DateTime.utc(2026, 12, 14, 8),
  );
  final countdown = Countdown(
    id: 'countdown-1',
    title: 'Exam',
    targetAt: DateTime.utc(2027, 3, 6),
    repeat: CountdownRepeat.yearly,
    colorValue: 0xFF007AFF,
    reminderDaysBefore: 3,
    reminderMinutes: 17 * 60,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 12, 14, 8),
    updatedAt: DateTime.utc(2026, 12, 14, 8),
  );
  final dailyNote = DailyNote(
    date: LocalDate(2026, 12, 14),
    text: 'Finished linear algebra ch.1',
    mood: Mood.focused,
    energy: 4,
    createdAt: DateTime.utc(2026, 12, 14, 22),
    updatedAt: DateTime.utc(2026, 12, 14, 22),
  );
  final reflection = WeeklyReflection(
    weekStart: LocalDate(2026, 12, 14),
    text: 'Steady week',
    createdAt: DateTime.utc(2026, 12, 20, 22),
    updatedAt: DateTime.utc(2026, 12, 20, 22),
  );
  final data = BackupData(
    exportedAt: DateTime.utc(2026, 12, 14, 10),
    habits: [habit],
    checkIns: [checkIn],
    focusSessions: [focusSession],
    todos: [todo],
    countdowns: [countdown],
    dailyNotes: [dailyNote],
    weeklyReflections: [reflection],
    settings: const {'themeMode': 'dark', 'accentColor': 'purple'},
  );

  test('round-trips through JSON', () {
    final encoded = BackupCodec.encode(data);
    final decoded = BackupCodec.decode(encoded);

    expect(jsonDecode(encoded)['version'], 4);
    expect(decoded.exportedAt, data.exportedAt);
    expect(decoded.habits, [habit]);
    expect(decoded.checkIns, [checkIn]);
    expect(decoded.focusSessions, [focusSession]);
    expect(decoded.todos, [todo]);
    expect(decoded.countdowns, [countdown]);
    expect(decoded.dailyNotes, [dailyNote]);
    expect(decoded.weeklyReflections, [reflection]);
    expect(decoded.settings, data.settings);
  });

  test('rejects unsupported version', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    map['version'] = 5;
    expect(
      () => BackupCodec.decode(jsonEncode(map)),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('imports a v1 backup with empty new arrays', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    map['version'] = 1;
    map.remove('focusSessions');
    map.remove('todos');
    map.remove('countdowns');
    map.remove('dailyNotes');
    map.remove('weeklyReflections');
    final decoded = BackupCodec.decode(jsonEncode(map));
    expect(decoded.habits, [habit]);
    expect(decoded.focusSessions, isEmpty);
    expect(decoded.todos, isEmpty);
    expect(decoded.countdowns, isEmpty);
    expect(decoded.dailyNotes, isEmpty);
    expect(decoded.weeklyReflections, isEmpty);
  });

  test('imports a v2 backup with empty note arrays', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    map['version'] = 2;
    map.remove('dailyNotes');
    map.remove('weeklyReflections');
    final decoded = BackupCodec.decode(jsonEncode(map));
    expect(decoded.focusSessions, [focusSession]);
    expect(decoded.dailyNotes, isEmpty);
    expect(decoded.weeklyReflections, isEmpty);
  });

  test('imports a v3 backup with reminders off', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    map['version'] = 3;
    for (final entry in map['todos']! as List<Object?>) {
      (entry! as Map<String, Object?>).remove('reminderMinutes');
    }
    for (final entry in map['countdowns']! as List<Object?>) {
      (entry! as Map<String, Object?>)
        ..remove('reminderDaysBefore')
        ..remove('reminderMinutes');
    }
    final decoded = BackupCodec.decode(jsonEncode(map));
    expect(decoded.todos.single.reminderMinutes, isNull);
    expect(decoded.countdowns.single.reminderDaysBefore, isNull);
    expect(decoded.countdowns.single.reminderMinutes, isNull);
  });

  test('rejects invalid reminder fields', () {
    for (final mutate in [
      (Map<String, Object?> m) =>
          ((m['todos']! as List).single as Map)['reminderMinutes'] = 1440,
      (Map<String, Object?> m) =>
          ((m['countdowns']! as List).single as Map)['reminderDaysBefore'] = 2,
      (Map<String, Object?> m) =>
          ((m['countdowns']! as List).single as Map)['reminderMinutes'] = '9',
    ]) {
      final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
      mutate(map);
      expect(
        () => BackupCodec.decode(jsonEncode(map)),
        throwsA(isA<BackupFormatException>()),
      );
    }
  });

  test('rejects duplicate daily notes and invalid mood/energy', () {
    final duplicate = BackupData(
      exportedAt: data.exportedAt,
      habits: const [],
      checkIns: const [],
      dailyNotes: [dailyNote, dailyNote],
      settings: const {},
    );
    expect(
      () => BackupCodec.decode(BackupCodec.encode(duplicate)),
      throwsA(isA<BackupFormatException>()),
    );
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    final notes = map['dailyNotes']! as List<Object?>;
    (notes.single! as Map<String, Object?>)['mood'] = 'ecstatic';
    expect(
      () => BackupCodec.decode(jsonEncode(map)),
      throwsA(isA<BackupFormatException>()),
    );
    final map2 = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    final notes2 = map2['dailyNotes']! as List<Object?>;
    (notes2.single! as Map<String, Object?>)['energy'] = 9;
    expect(
      () => BackupCodec.decode(jsonEncode(map2)),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects focus session for unknown habit and duplicates', () {
    final orphan = BackupData(
      exportedAt: data.exportedAt,
      habits: const [],
      checkIns: const [],
      focusSessions: [focusSession],
      settings: const {},
    );
    expect(
      () => BackupCodec.decode(BackupCodec.encode(orphan)),
      throwsA(isA<BackupFormatException>()),
    );
    final duplicate = BackupData(
      exportedAt: data.exportedAt,
      habits: [habit],
      checkIns: const [],
      todos: [todo, todo],
      settings: const {},
    );
    expect(
      () => BackupCodec.decode(BackupCodec.encode(duplicate)),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects malformed input', () {
    for (final bad in [
      'not json',
      '[]',
      '{"version":1}',
      '{"version":"1","exportedAt":"x","habits":[],"checkIns":[],'
          '"settings":{}}',
    ]) {
      expect(
        () => BackupCodec.decode(bad),
        throwsA(isA<BackupFormatException>()),
        reason: bad,
      );
    }
  });

  test('rejects check-in for unknown habit and duplicates', () {
    final orphan = BackupData(
      exportedAt: data.exportedAt,
      habits: const [],
      checkIns: [checkIn],
      settings: const {},
    );
    expect(
      () => BackupCodec.decode(BackupCodec.encode(orphan)),
      throwsA(isA<BackupFormatException>()),
    );

    final duplicate = BackupData(
      exportedAt: data.exportedAt,
      habits: [habit, habit],
      checkIns: const [],
      settings: const {},
    );
    expect(
      () => BackupCodec.decode(BackupCodec.encode(duplicate)),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects invalid field values', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    final habits = map['habits']! as List<Object?>;
    (habits.single! as Map<String, Object?>)['scheduleMask'] = 0;
    expect(
      () => BackupCodec.decode(jsonEncode(map)),
      throwsA(isA<BackupFormatException>()),
    );
  });
}
