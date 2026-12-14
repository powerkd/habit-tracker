import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/backup/backup_codec.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/features/habits/domain/weekday_schedule.dart';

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
  final data = BackupData(
    exportedAt: DateTime.utc(2026, 12, 14, 10),
    habits: [habit],
    checkIns: [checkIn],
    settings: const {'themeMode': 'dark', 'accentColor': 'purple'},
  );

  test('round-trips through JSON', () {
    final encoded = BackupCodec.encode(data);
    final decoded = BackupCodec.decode(encoded);

    expect(jsonDecode(encoded)['version'], 1);
    expect(decoded.exportedAt, data.exportedAt);
    expect(decoded.habits, [habit]);
    expect(decoded.checkIns, [checkIn]);
    expect(decoded.settings, data.settings);
  });

  test('rejects unsupported version', () {
    final map = jsonDecode(BackupCodec.encode(data)) as Map<String, Object?>;
    map['version'] = 2;
    expect(
      () => BackupCodec.decode(jsonEncode(map)),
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
