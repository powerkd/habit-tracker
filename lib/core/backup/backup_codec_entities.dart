part of 'backup_codec.dart';

/// Entity decoders for the v2/v3 backup arrays (focus sessions,
/// todos, countdowns), split from the codec core for size.
FocusSession _decodeFocusSession(Map<String, Object?> map) {
  try {
    return FocusSession(
      id: BackupCodec._asString(map['id'], 'focusSession.id'),
      habitId: BackupCodec._asNullableString(
        map['habitId'],
        'focusSession.habitId',
      ),
      startedAt: BackupCodec._asDateTime(
        map['startedAt'],
        'focusSession.startedAt',
      ),
      endedAt: BackupCodec._asNullableDateTime(
        map['endedAt'],
        'focusSession.endedAt',
      ),
      plannedMinutes: BackupCodec._asInt(
        map['plannedMinutes'],
        'focusSession.plannedMinutes',
      ),
      actualSeconds: BackupCodec._asInt(
        map['actualSeconds'],
        'focusSession.actualSeconds',
      ),
      accumulatedSeconds: BackupCodec._asInt(
        map['accumulatedSeconds'],
        'focusSession.accumulatedSeconds',
      ),
      lastResumedAt: BackupCodec._asNullableDateTime(
        map['lastResumedAt'],
        'focusSession.lastResumedAt',
      ),
      status: FocusStatus.values.byName(
        BackupCodec._asString(map['status'], 'focusSession.status'),
      ),
      note: BackupCodec._asNullableString(map['note'], 'focusSession.note'),
      createdAt: BackupCodec._asDateTime(
        map['createdAt'],
        'focusSession.createdAt',
      ),
      updatedAt: BackupCodec._asDateTime(
        map['updatedAt'],
        'focusSession.updatedAt',
      ),
    );
  } on ArgumentError catch (error) {
    throw BackupFormatException('invalid focus session: ${error.message}');
  }
}

Todo _decodeTodo(Map<String, Object?> map) {
  final dueValue = BackupCodec._asString(map['dueDate'], 'todo.dueDate');
  final LocalDate dueDate;
  try {
    dueDate = LocalDate.parse(dueValue);
  } on FormatException {
    throw BackupFormatException('invalid todo dueDate: $dueValue');
  }
  try {
    return Todo(
      id: BackupCodec._asString(map['id'], 'todo.id'),
      title: BackupCodec._asString(map['title'], 'todo.title'),
      note: BackupCodec._asNullableString(map['note'], 'todo.note'),
      dueDate: dueDate,
      dueMinutes: BackupCodec._asNullableInt(
        map['dueMinutes'],
        'todo.dueMinutes',
      ),
      // Absent in v1–v3 backups: reminder off.
      reminderMinutes: BackupCodec._asNullableInt(
        map['reminderMinutes'],
        'todo.reminderMinutes',
      ),
      priority: TodoPriority.values.byName(
        BackupCodec._asString(map['priority'], 'todo.priority'),
      ),
      completedAt: BackupCodec._asNullableDateTime(
        map['completedAt'],
        'todo.completedAt',
      ),
      sortOrder: BackupCodec._asInt(map['sortOrder'], 'todo.sortOrder'),
      createdAt: BackupCodec._asDateTime(map['createdAt'], 'todo.createdAt'),
      updatedAt: BackupCodec._asDateTime(map['updatedAt'], 'todo.updatedAt'),
    );
  } on ArgumentError catch (error) {
    throw BackupFormatException('invalid todo: ${error.message}');
  }
}

Countdown _decodeCountdown(Map<String, Object?> map) {
  try {
    return Countdown(
      id: BackupCodec._asString(map['id'], 'countdown.id'),
      title: BackupCodec._asString(map['title'], 'countdown.title'),
      targetAt: BackupCodec._asDateTime(map['targetAt'], 'countdown.targetAt'),
      allDay: BackupCodec._asBool(map['allDay'], 'countdown.allDay'),
      repeat: CountdownRepeat.values.byName(
        BackupCodec._asString(map['repeat'], 'countdown.repeat'),
      ),
      colorValue: BackupCodec._asInt(map['colorValue'], 'countdown.colorValue'),
      note: BackupCodec._asNullableString(map['note'], 'countdown.note'),
      // Absent in v1–v3 backups: reminder off. Domain validation
      // rejects offsets other than 0/1/3/7 and bad times.
      reminderDaysBefore: BackupCodec._asNullableInt(
        map['reminderDaysBefore'],
        'countdown.reminderDaysBefore',
      ),
      reminderMinutes: BackupCodec._asNullableInt(
        map['reminderMinutes'],
        'countdown.reminderMinutes',
      ),
      archivedAt: BackupCodec._asNullableDateTime(
        map['archivedAt'],
        'countdown.archivedAt',
      ),
      sortOrder: BackupCodec._asInt(map['sortOrder'], 'countdown.sortOrder'),
      createdAt: BackupCodec._asDateTime(
        map['createdAt'],
        'countdown.createdAt',
      ),
      updatedAt: BackupCodec._asDateTime(
        map['updatedAt'],
        'countdown.updatedAt',
      ),
    );
  } on ArgumentError catch (error) {
    throw BackupFormatException('invalid countdown: ${error.message}');
  }
}

DailyNote _decodeDailyNote(Map<String, Object?> map) {
  final dateValue = BackupCodec._asString(map['date'], 'dailyNote.date');
  final LocalDate date;
  try {
    date = LocalDate.parse(dateValue);
  } on FormatException {
    throw BackupFormatException('invalid daily note date: $dateValue');
  }
  try {
    final moodName = BackupCodec._asNullableString(
      map['mood'],
      'dailyNote.mood',
    );
    return DailyNote(
      date: date,
      text: BackupCodec._asNullableString(map['text'], 'dailyNote.text'),
      mood: moodName == null ? null : Mood.values.byName(moodName),
      energy: BackupCodec._asNullableInt(map['energy'], 'dailyNote.energy'),
      createdAt: BackupCodec._asDateTime(
        map['createdAt'],
        'dailyNote.createdAt',
      ),
      updatedAt: BackupCodec._asDateTime(
        map['updatedAt'],
        'dailyNote.updatedAt',
      ),
    );
  } on ArgumentError catch (error) {
    throw BackupFormatException('invalid daily note: ${error.message}');
  }
}

WeeklyReflection _decodeWeeklyReflection(Map<String, Object?> map) {
  final weekValue = BackupCodec._asString(
    map['weekStart'],
    'weeklyReflection.weekStart',
  );
  final LocalDate weekStart;
  try {
    weekStart = LocalDate.parse(weekValue);
  } on FormatException {
    throw BackupFormatException(
      'invalid weekly reflection weekStart: $weekValue',
    );
  }
  try {
    return WeeklyReflection(
      weekStart: weekStart,
      text: BackupCodec._asString(map['text'], 'weeklyReflection.text'),
      createdAt: BackupCodec._asDateTime(
        map['createdAt'],
        'weeklyReflection.createdAt',
      ),
      updatedAt: BackupCodec._asDateTime(
        map['updatedAt'],
        'weeklyReflection.updatedAt',
      ),
    );
  } on ArgumentError catch (error) {
    throw BackupFormatException('invalid weekly reflection: ${error.message}');
  }
}
