import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/data/drift_daily_note_repository.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/daily_notes/presentation/widgets/daily_note_section.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/habits/domain/local_date.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

class _FixedToday extends TodayController {
  @override
  LocalDate build() => LocalDate(2026, 12, 14);
}

void main() {
  testWidgets('typing a sentence and picking a mood saves the mark', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftDailyNoteRepository(database);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayProvider.overrideWith(_FixedToday.new),
          dailyNoteRepositoryProvider.overrideWithValue(repository),
          // Keep Drift watch streams out of the fake-async zone;
          // persistence itself is verified against the repository.
          dailyNotesProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CupertinoPageScaffold(
            child: SingleChildScrollView(child: DailyNoteSection()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Today's mark"), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('daily-note-field')),
      'Finished chapter one',
    );
    await tester.tap(find.byKey(const ValueKey('mood-focused')));
    // The save hits the real (in-memory) database.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    final notes = await tester.runAsync(
      () => repository.watchNotes().first,
    );
    expect(notes!.single.text, 'Finished chapter one');
    expect(notes.single.mood, Mood.focused);
    expect(notes.single.date, LocalDate(2026, 12, 14));
  });
}
