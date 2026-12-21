import 'dart:convert';

import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';
import 'package:habit_tracker/features/todos/domain/todo.dart';

part 'backup_codec_entities.dart';

/// Why a backup could not be decoded, so the UI can explain precisely.
enum BackupFormatError {
  /// Not valid backup JSON (malformed, wrong types, broken references).
  invalid,

  /// A backup, but written by a newer format version than supported.
  unsupportedVersion,
}

/// Thrown when backup JSON is malformed or has an unsupported version.
class BackupFormatException implements Exception {
  BackupFormatException(
    this.message, {
    this.error = BackupFormatError.invalid,
    this.version,
  });

  final String message;
  final BackupFormatError error;

  /// The unsupported format version, when [error] is
  /// [BackupFormatError.unsupportedVersion].
  final int? version;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Everything a backup carries: habits, check-ins, focus
/// sessions, todos, countdowns, daily notes, weekly
/// reflections, and raw settings.
class BackupData {
  const BackupData({
    required this.exportedAt,
    required this.habits,
    required this.checkIns,
    this.focusSessions = const [],
    this.todos = const [],
    this.countdowns = const [],
    this.dailyNotes = const [],
    this.weeklyReflections = const [],
    required this.settings,
  });

  final DateTime exportedAt;
  final List<Habit> habits;
  final List<CheckIn> checkIns;
  final List<FocusSession> focusSessions;
  final List<Todo> todos;
  final List<Countdown> countdowns;
  final List<DailyNote> dailyNotes;
  final List<WeeklyReflection> weeklyReflections;
  final Map<String, String> settings;
}

/// JSON backup format, version 4 (v1–v3 backups still import;
/// their missing newer arrays/fields read as empty/off):
///
/// ```json
/// {
///   "version": 4,
///   "exportedAt": "2026-12-14T01:00:00.000Z",
///   "habits": [{ "id": "...", "name": "...", "note": null,
///     "colorValue": 0, "targetCount": 1, "scheduleMask": 127,
///     "reminderMinutes": null, "sortOrder": 0,
///     "createdAt": "...", "updatedAt": "..." }],
///   "checkIns": [{ "habitId": "...", "date": "2026-12-14",
///     "count": 1, "targetSnapshot": 1 }],
///   "settings": { "themeMode": "dark", "accentColor": "blue" }
/// }
/// ```
///
/// Restore replaces all existing data; there is no merge. The version
/// field exists from the first release so future formats can migrate.
abstract final class BackupCodec {
  static const int currentVersion = 4;
  static const int minSupportedVersion = 1;

  static String encode(BackupData data) {
    return jsonEncode({
      'version': currentVersion,
      'exportedAt': data.exportedAt.toUtc().toIso8601String(),
      'habits': [
        for (final habit in data.habits)
          {
            'id': habit.id,
            'name': habit.name,
            'note': habit.note,
            'colorValue': habit.colorValue,
            'targetCount': habit.targetCount,
            'scheduleMask': habit.schedule.mask,
            'reminderMinutes': habit.reminderMinutes,
            'sortOrder': habit.sortOrder,
            'createdAt': habit.createdAt.toUtc().toIso8601String(),
            'updatedAt': habit.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'checkIns': [
        for (final checkIn in data.checkIns)
          {
            'habitId': checkIn.habitId,
            'date': checkIn.date.toString(),
            'count': checkIn.count,
            'targetSnapshot': checkIn.targetSnapshot,
          },
      ],
      'focusSessions': [
        for (final session in data.focusSessions)
          {
            'id': session.id,
            'habitId': session.habitId,
            'startedAt': session.startedAt.toUtc().toIso8601String(),
            'endedAt': session.endedAt?.toUtc().toIso8601String(),
            'plannedMinutes': session.plannedMinutes,
            'actualSeconds': session.actualSeconds,
            'accumulatedSeconds': session.accumulatedSeconds,
            'lastResumedAt': session.lastResumedAt?.toUtc().toIso8601String(),
            'status': session.status.name,
            'note': session.note,
            'createdAt': session.createdAt.toUtc().toIso8601String(),
            'updatedAt': session.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'todos': [
        for (final todo in data.todos)
          {
            'id': todo.id,
            'title': todo.title,
            'note': todo.note,
            'dueDate': todo.dueDate.toString(),
            'dueMinutes': todo.dueMinutes,
            'reminderMinutes': todo.reminderMinutes,
            'priority': todo.priority.name,
            'completedAt': todo.completedAt?.toUtc().toIso8601String(),
            'sortOrder': todo.sortOrder,
            'createdAt': todo.createdAt.toUtc().toIso8601String(),
            'updatedAt': todo.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'countdowns': [
        for (final countdown in data.countdowns)
          {
            'id': countdown.id,
            'title': countdown.title,
            'targetAt': countdown.targetAt.toUtc().toIso8601String(),
            'allDay': countdown.allDay,
            'repeat': countdown.repeat.name,
            'colorValue': countdown.colorValue,
            'note': countdown.note,
            'reminderDaysBefore': countdown.reminderDaysBefore,
            'reminderMinutes': countdown.reminderMinutes,
            'archivedAt': countdown.archivedAt?.toUtc().toIso8601String(),
            'sortOrder': countdown.sortOrder,
            'createdAt': countdown.createdAt.toUtc().toIso8601String(),
            'updatedAt': countdown.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'dailyNotes': [
        for (final note in data.dailyNotes)
          {
            'date': note.date.toString(),
            'text': note.text,
            'mood': note.mood?.name,
            'energy': note.energy,
            'createdAt': note.createdAt.toUtc().toIso8601String(),
            'updatedAt': note.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'weeklyReflections': [
        for (final reflection in data.weeklyReflections)
          {
            'weekStart': reflection.weekStart.toString(),
            'text': reflection.text,
            'createdAt': reflection.createdAt.toUtc().toIso8601String(),
            'updatedAt': reflection.updatedAt.toUtc().toIso8601String(),
          },
      ],
      'settings': data.settings,
    });
  }

  /// Parses and fully validates [source]. Throws [BackupFormatException]
  /// on malformed JSON, wrong types, an unsupported version, duplicate
  /// ids/keys, or check-ins referencing unknown habits.
  static BackupData decode(String source) {
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException catch (error) {
      throw BackupFormatException('not valid JSON: ${error.message}');
    }
    final map = _asMap(root, 'root');

    final version = _asInt(map['version'], 'version');
    if (version < minSupportedVersion || version > currentVersion) {
      throw BackupFormatException(
        'unsupported backup version: $version',
        error: BackupFormatError.unsupportedVersion,
        version: version,
      );
    }

    final habits = <Habit>[];
    final habitIds = <String>{};
    for (final entry in _asList(map['habits'], 'habits')) {
      final habit = _decodeHabit(_asMap(entry, 'habits[]'));
      if (!habitIds.add(habit.id)) {
        throw BackupFormatException('duplicate habit id: ${habit.id}');
      }
      habits.add(habit);
    }

    final checkIns = <CheckIn>[];
    final checkInKeys = <String>{};
    for (final entry in _asList(map['checkIns'], 'checkIns')) {
      final checkIn = _decodeCheckIn(_asMap(entry, 'checkIns[]'));
      if (!habitIds.contains(checkIn.habitId)) {
        throw BackupFormatException(
          'check-in references unknown habit: ${checkIn.habitId}',
        );
      }
      if (!checkInKeys.add('${checkIn.habitId}|${checkIn.date}')) {
        throw BackupFormatException(
          'duplicate check-in: ${checkIn.habitId} ${checkIn.date}',
        );
      }
      checkIns.add(checkIn);
    }

    // v1 backups predate these arrays; missing means empty.
    final focusSessions = <FocusSession>[];
    final focusIds = <String>{};
    for (final entry in _asOptionalList(
      map['focusSessions'],
      'focusSessions',
    )) {
      final session = _decodeFocusSession(_asMap(entry, 'focusSessions[]'));
      if (!focusIds.add(session.id)) {
        throw BackupFormatException(
          'duplicate focus session id: ${session.id}',
        );
      }
      final habitId = session.habitId;
      if (habitId != null && !habitIds.contains(habitId)) {
        throw BackupFormatException(
          'focus session references unknown habit: $habitId',
        );
      }
      focusSessions.add(session);
    }

    final todos = <Todo>[];
    final todoIds = <String>{};
    for (final entry in _asOptionalList(map['todos'], 'todos')) {
      final todo = _decodeTodo(_asMap(entry, 'todos[]'));
      if (!todoIds.add(todo.id)) {
        throw BackupFormatException('duplicate todo id: ${todo.id}');
      }
      todos.add(todo);
    }

    final countdowns = <Countdown>[];
    final countdownIds = <String>{};
    for (final entry in _asOptionalList(map['countdowns'], 'countdowns')) {
      final countdown = _decodeCountdown(_asMap(entry, 'countdowns[]'));
      if (!countdownIds.add(countdown.id)) {
        throw BackupFormatException('duplicate countdown id: ${countdown.id}');
      }
      countdowns.add(countdown);
    }

    // v1/v2 backups predate these arrays; missing means empty.
    final dailyNotes = <DailyNote>[];
    final noteDates = <String>{};
    for (final entry in _asOptionalList(map['dailyNotes'], 'dailyNotes')) {
      final note = _decodeDailyNote(_asMap(entry, 'dailyNotes[]'));
      if (!noteDates.add(note.date.toString())) {
        throw BackupFormatException('duplicate daily note: ${note.date}');
      }
      dailyNotes.add(note);
    }

    final weeklyReflections = <WeeklyReflection>[];
    final reflectionWeeks = <String>{};
    for (final entry in _asOptionalList(
      map['weeklyReflections'],
      'weeklyReflections',
    )) {
      final reflection = _decodeWeeklyReflection(
        _asMap(entry, 'weeklyReflections[]'),
      );
      if (!reflectionWeeks.add(reflection.weekStart.toString())) {
        throw BackupFormatException(
          'duplicate weekly reflection: ${reflection.weekStart}',
        );
      }
      weeklyReflections.add(reflection);
    }

    final settings = <String, String>{};
    final rawSettings = _asMap(map['settings'], 'settings');
    for (final entry in rawSettings.entries) {
      settings[entry.key] = _asString(entry.value, 'settings.${entry.key}');
    }

    return BackupData(
      exportedAt: _asDateTime(map['exportedAt'], 'exportedAt'),
      habits: habits,
      checkIns: checkIns,
      focusSessions: focusSessions,
      todos: todos,
      countdowns: countdowns,
      dailyNotes: dailyNotes,
      weeklyReflections: weeklyReflections,
      settings: settings,
    );
  }

  static Habit _decodeHabit(Map<String, Object?> map) {
    try {
      return Habit(
        id: _asString(map['id'], 'habit.id'),
        name: _asString(map['name'], 'habit.name'),
        note: _asNullableString(map['note'], 'habit.note'),
        colorValue: _asInt(map['colorValue'], 'habit.colorValue'),
        targetCount: _asInt(map['targetCount'], 'habit.targetCount'),
        schedule: WeekdaySchedule(
          _asInt(map['scheduleMask'], 'habit.scheduleMask'),
        ),
        reminderMinutes: _asNullableInt(
          map['reminderMinutes'],
          'habit.reminderMinutes',
        ),
        sortOrder: _asInt(map['sortOrder'], 'habit.sortOrder'),
        createdAt: _asDateTime(map['createdAt'], 'habit.createdAt'),
        updatedAt: _asDateTime(map['updatedAt'], 'habit.updatedAt'),
      );
    } on ArgumentError catch (error) {
      throw BackupFormatException('invalid habit: ${error.message}');
    }
  }

  static CheckIn _decodeCheckIn(Map<String, Object?> map) {
    final dateValue = _asString(map['date'], 'checkIn.date');
    final LocalDate date;
    try {
      date = LocalDate.parse(dateValue);
    } on FormatException {
      throw BackupFormatException('invalid check-in date: $dateValue');
    }
    try {
      return CheckIn(
        habitId: _asString(map['habitId'], 'checkIn.habitId'),
        date: date,
        count: _asInt(map['count'], 'checkIn.count'),
        targetSnapshot: _asInt(map['targetSnapshot'], 'checkIn.targetSnapshot'),
      );
    } on ArgumentError catch (error) {
      throw BackupFormatException('invalid check-in: ${error.message}');
    }
  }

  static Map<String, Object?> _asMap(Object? value, String field) {
    if (value is Map<String, Object?>) return value;
    throw BackupFormatException('$field must be an object');
  }

  static List<Object?> _asList(Object? value, String field) {
    if (value is List<Object?>) return value;
    throw BackupFormatException('$field must be a list');
  }

  static String _asString(Object? value, String field) {
    if (value is String) return value;
    throw BackupFormatException('$field must be a string');
  }

  static String? _asNullableString(Object? value, String field) {
    if (value == null) return null;
    return _asString(value, field);
  }

  static int _asInt(Object? value, String field) {
    if (value is int) return value;
    throw BackupFormatException('$field must be an integer');
  }

  static int? _asNullableInt(Object? value, String field) {
    if (value == null) return null;
    return _asInt(value, field);
  }

  static List<Object?> _asOptionalList(Object? value, String field) {
    if (value == null) return const [];
    return _asList(value, field);
  }

  static bool _asBool(Object? value, String field) {
    if (value is bool) return value;
    throw BackupFormatException('$field must be a boolean');
  }

  static DateTime? _asNullableDateTime(Object? value, String field) {
    if (value == null) return null;
    return _asDateTime(value, field);
  }

  static DateTime _asDateTime(Object? value, String field) {
    final text = _asString(value, field);
    final parsed = DateTime.tryParse(text);
    if (parsed == null) {
      throw BackupFormatException('$field must be an ISO-8601 timestamp');
    }
    return parsed.toUtc();
  }
}
