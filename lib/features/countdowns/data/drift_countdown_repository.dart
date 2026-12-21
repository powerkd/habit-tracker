import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/countdowns/domain/countdown.dart';
import 'package:uuid/uuid.dart';

/// Row <-> domain conversions for countdowns (also used by backup).
extension CountdownRowMapper on CountdownRow {
  Countdown toDomain() => Countdown(
    id: id,
    title: title,
    targetAt: DateTime.fromMillisecondsSinceEpoch(targetAt, isUtc: true),
    allDay: allDay,
    repeat: CountdownRepeat.values.byName(repeatRule),
    colorValue: colorValue,
    note: note,
    reminderDaysBefore: reminderDaysBefore,
    reminderMinutes: reminderMinutes,
    archivedAt: archivedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(archivedAt!, isUtc: true),
    sortOrder: sortOrder,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
  );
}

extension CountdownMapper on Countdown {
  CountdownsCompanion toCompanion() => CountdownsCompanion.insert(
    id: id,
    title: title,
    targetAt: targetAt.toUtc().millisecondsSinceEpoch,
    allDay: Value(allDay),
    repeatRule: Value(repeat.name),
    colorValue: colorValue,
    note: Value(note),
    reminderDaysBefore: Value(reminderDaysBefore),
    reminderMinutes: Value(reminderMinutes),
    archivedAt: Value(archivedAt?.toUtc().millisecondsSinceEpoch),
    sortOrder: sortOrder,
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
  );
}

/// Drift persistence for countdowns.
class DriftCountdownRepository {
  DriftCountdownRepository(
    this._database, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _idGenerator = idGenerator ?? (() => const Uuid().v4()),
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final String Function() _idGenerator;
  final DateTime Function() _clock;

  Future<List<Countdown>> getCountdowns() async {
    final rows = await _database.select(_database.countdowns).get();
    return rows.map((row) => row.toDomain()).toList();
  }

  Stream<List<Countdown>> watchCountdowns() {
    final query = _database.select(_database.countdowns)
      ..orderBy([
        (row) => OrderingTerm.asc(row.sortOrder),
        (row) => OrderingTerm.asc(row.targetAt),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<Countdown> createCountdown({
    required String title,
    required DateTime targetAt,
    bool allDay = true,
    CountdownRepeat repeat = CountdownRepeat.none,
    required int colorValue,
    String? note,
    int? reminderDaysBefore,
    int? reminderMinutes,
  }) async {
    final now = _clock().toUtc();
    final countdown = Countdown(
      id: _idGenerator(),
      title: title.trim(),
      targetAt: targetAt.toUtc(),
      allDay: allDay,
      repeat: repeat,
      colorValue: colorValue,
      note: note,
      reminderDaysBefore: reminderDaysBefore,
      reminderMinutes: reminderMinutes,
      sortOrder: await _nextSortOrder(),
      createdAt: now,
      updatedAt: now,
    );
    await _database.into(_database.countdowns).insert(countdown.toCompanion());
    return countdown;
  }

  Future<void> updateCountdown(Countdown countdown) async {
    final updated = countdown.copyWith(
      title: countdown.title.trim(),
      updatedAt: _clock().toUtc(),
    );
    await _database.update(_database.countdowns).replace(updated.toCompanion());
  }

  Future<void> deleteCountdown(String countdownId) async {
    await (_database.delete(
      _database.countdowns,
    )..where((row) => row.id.equals(countdownId))).go();
  }

  Future<int> _nextSortOrder() async {
    final maxSort = _database.countdowns.sortOrder.max();
    final query = _database.selectOnly(_database.countdowns)
      ..addColumns([maxSort]);
    final row = await query.getSingle();
    return (row.read(maxSort) ?? -1) + 1;
  }
}
