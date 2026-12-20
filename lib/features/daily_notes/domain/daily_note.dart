import 'package:habit_tracker/features/habits/domain/local_date.dart';

/// A calm, low-key mood scale for the daily note. Ordered from
/// low to bright so [score] can drive the Year in Pixels shading;
/// labels stay neutral — the app records, it does not judge.
enum Mood {
  low,
  tired,
  calm,
  focused,
  bright;

  /// 1 (low) .. 5 (bright), for shading and averages.
  int get score => index + 1;
}

/// One day's mark: a sentence, a mood, optionally an energy
/// level. At most one note per local date (the date is the key).
/// A note with no text, no mood, and no energy is deleted rather
/// than stored, so a stored note always says something.
class DailyNote {
  DailyNote({
    required this.date,
    this.text,
    this.mood,
    this.energy,
    required this.createdAt,
    required this.updatedAt,
  }) {
    final value = text;
    if (value != null && value.trim().isEmpty) {
      throw ArgumentError.value(text, 'text', 'must not be blank');
    }
    final level = energy;
    if (level != null && (level < 1 || level > 5)) {
      throw ArgumentError.value(level, 'energy', 'must be 1..5');
    }
  }

  final LocalDate date;

  /// The one sentence for the day, or null for mood-only.
  final String? text;
  final Mood? mood;

  /// Optional energy level, 1 (drained) .. 5 (full).
  final int? energy;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isEmpty => text == null && mood == null && energy == null;

  DailyNote copyWith({
    String? text,
    bool clearText = false,
    Mood? mood,
    bool clearMood = false,
    int? energy,
    bool clearEnergy = false,
    DateTime? updatedAt,
  }) {
    return DailyNote(
      date: date,
      text: clearText ? null : (text ?? this.text),
      mood: clearMood ? null : (mood ?? this.mood),
      energy: clearEnergy ? null : (energy ?? this.energy),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DailyNote &&
      other.date == date &&
      other.text == text &&
      other.mood == mood &&
      other.energy == energy &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(date, text, mood, energy, createdAt, updatedAt);
}

/// The user's own words about a week, keyed by its Monday.
/// Optional companion to the automatically computed weekly
/// review; empty text deletes the reflection.
class WeeklyReflection {
  WeeklyReflection({
    required this.weekStart,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (weekStart.weekday != DateTime.monday) {
      throw ArgumentError.value(weekStart, 'weekStart', 'must be a Monday');
    }
    if (text.trim().isEmpty) {
      throw ArgumentError.value(text, 'text', 'must not be blank');
    }
  }

  /// Monday of the week this reflection belongs to.
  final LocalDate weekStart;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is WeeklyReflection &&
      other.weekStart == weekStart &&
      other.text == text &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(weekStart, text, createdAt, updatedAt);
}
