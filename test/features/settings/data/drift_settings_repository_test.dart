import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase database;
  late DriftSettingsRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSettingsRepository(database);
  });

  tearDown(() => database.close());

  test('load returns defaults when nothing is stored', () async {
    expect(await repository.load(), const AppSettings());
  });

  test('save then load round-trips', () async {
    const settings = AppSettings(
      themeMode: AppThemeMode.dark,
      accentColor: AccentColor.purple,
      language: AppLanguage.english,
    );
    await repository.save(settings);
    expect(await repository.load(), settings);
  });

  test('save overwrites previous values', () async {
    await repository.save(const AppSettings(themeMode: AppThemeMode.dark));
    await repository.save(const AppSettings(themeMode: AppThemeMode.light));
    final loaded = await repository.load();
    expect(loaded.themeMode, AppThemeMode.light);
    expect(loaded.accentColor, AccentColor.blue);
  });

  test('round-trips export/onboarding/pane-width settings', () async {
    const settings = AppSettings(
      lastExportAt: 1765684800000,
      onboardingSeen: true,
      listPaneWidth: 410,
    );
    await repository.save(settings);
    expect(await repository.load(), settings);
  });

  test('unknown stored values fall back to defaults', () async {
    await database
        .into(database.settings)
        .insert(SettingsCompanion.insert(key: 'themeMode', value: 'sepia'));
    expect((await repository.load()).themeMode, AppThemeMode.system);
    expect((await repository.load()).language, AppLanguage.system);
  });
}
