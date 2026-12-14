import 'dart:convert';

import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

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

/// Everything a backup carries: habits, check-ins, and raw settings.
class BackupData {
  const BackupData({
    required this.exportedAt,
    required this.habits,
    required this.checkIns,
    required this.settings,
  });

  final DateTime exportedAt;
  final List<Habit> habits;
  final List<CheckIn> checkIns;
  final Map<String, String> settings;
}

/// JSON backup format, version 1:
///
/// ```json
/// {
///   "version": 1,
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
  static const int currentVersion = 1;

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
    if (version != currentVersion) {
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

    final settings = <String, String>{};
    final rawSettings = _asMap(map['settings'], 'settings');
    for (final entry in rawSettings.entries) {
      settings[entry.key] = _asString(entry.value, 'settings.${entry.key}');
    }

    return BackupData(
      exportedAt: _asDateTime(map['exportedAt'], 'exportedAt'),
      habits: habits,
      checkIns: checkIns,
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

  static DateTime _asDateTime(Object? value, String field) {
    final text = _asString(value, field);
    final parsed = DateTime.tryParse(text);
    if (parsed == null) {
      throw BackupFormatException('$field must be an ISO-8601 timestamp');
    }
    return parsed.toUtc();
  }
}
