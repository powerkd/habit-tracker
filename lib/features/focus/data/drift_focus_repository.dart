import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:uuid/uuid.dart';

/// Row <-> domain conversions for focus sessions (also used by
/// the backup service).
extension FocusSessionRowMapper on FocusSessionRow {
  FocusSession toDomain() => FocusSession(
    id: id,
    habitId: habitId,
    startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt, isUtc: true),
    endedAt: endedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(endedAt!, isUtc: true),
    plannedMinutes: plannedMinutes,
    actualSeconds: actualSeconds,
    accumulatedSeconds: accumulatedSeconds,
    lastResumedAt: lastResumedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastResumedAt!, isUtc: true),
    status: FocusStatus.values.byName(status),
    note: note,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
  );
}

extension FocusSessionMapper on FocusSession {
  FocusSessionsCompanion toCompanion() => FocusSessionsCompanion.insert(
    id: id,
    habitId: Value(habitId),
    startedAt: startedAt.toUtc().millisecondsSinceEpoch,
    endedAt: Value(endedAt?.toUtc().millisecondsSinceEpoch),
    plannedMinutes: plannedMinutes,
    actualSeconds: Value(actualSeconds),
    accumulatedSeconds: Value(accumulatedSeconds),
    lastResumedAt: Value(lastResumedAt?.toUtc().millisecondsSinceEpoch),
    status: status.name,
    note: Value(note),
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
  );
}

/// Drift persistence for focus sessions. At most one session is
/// active (running/paused) at a time; starting a new one is the
/// controller's job to gate.
class DriftFocusRepository {
  DriftFocusRepository(
    this._database, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _idGenerator = idGenerator ?? (() => const Uuid().v4()),
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final String Function() _idGenerator;
  final DateTime Function() _clock;

  /// The running/paused session, if any, updating live.
  Stream<FocusSession?> watchActiveSession() {
    final query = _database.select(_database.focusSessions)
      ..where(
        (row) => row.status.isIn([
          FocusStatus.running.name,
          FocusStatus.paused.name,
        ]),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.startedAt)])
      ..limit(1);
    return query.watch().map(
      (rows) => rows.isEmpty ? null : rows.first.toDomain(),
    );
  }

  Future<FocusSession?> activeSession() => watchActiveSession().first;

  /// Recent finished sessions, newest first (for the focus page's
  /// quiet history line).
  Stream<List<FocusSession>> watchRecentSessions({int limit = 20}) {
    final query = _database.select(_database.focusSessions)
      ..where(
        (row) => row.status.isIn([
          FocusStatus.completed.name,
          FocusStatus.cancelled.name,
        ]),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.startedAt)])
      ..limit(limit);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  /// Every session, oldest first (review / export).
  Stream<List<FocusSession>> watchAllSessions() {
    final query = _database.select(_database.focusSessions)
      ..orderBy([(row) => OrderingTerm.asc(row.startedAt)]);
    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<FocusSession> startSession({
    required int plannedMinutes,
    String? habitId,
  }) async {
    final now = _clock().toUtc();
    final session = FocusSession(
      id: _idGenerator(),
      habitId: habitId,
      startedAt: now,
      plannedMinutes: plannedMinutes,
      lastResumedAt: now,
      status: FocusStatus.running,
      createdAt: now,
      updatedAt: now,
    );
    await _database.into(_database.focusSessions).insert(session.toCompanion());
    return session;
  }

  Future<void> saveSession(FocusSession session) async {
    final updated = session.copyWith(updatedAt: _clock().toUtc());
    await _database
        .update(_database.focusSessions)
        .replace(updated.toCompanion());
  }
}
