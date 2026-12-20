import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/features/settings/domain/settings_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async => stored = settings;
}

void main() {
  late ProviderContainer container;
  late _FakeSettingsRepository repository;

  setUp(() {
    repository = _FakeSettingsRepository();
    container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('defaults to system theme and blue accent', () {
    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.accentColor, AccentColor.blue);
  });

  test('setThemeMode updates state and keeps accent', () {
    container
        .read(settingsControllerProvider.notifier)
        .setThemeMode(AppThemeMode.dark);

    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.dark);
    expect(settings.accentColor, AccentColor.blue);
  });

  test('setAccentColor updates state and keeps theme mode', () {
    final controller = container.read(settingsControllerProvider.notifier);
    controller.setThemeMode(AppThemeMode.light);
    controller.setAccentColor(AccentColor.green);

    final settings = container.read(settingsControllerProvider);
    expect(settings.themeMode, AppThemeMode.light);
    expect(settings.accentColor, AccentColor.green);
  });

  test('setLanguage updates state and persists', () async {
    container
        .read(settingsControllerProvider.notifier)
        .setLanguage(AppLanguage.traditionalChinese);
    expect(
      container.read(settingsControllerProvider).language,
      AppLanguage.traditionalChinese,
    );
    await Future<void>.delayed(Duration.zero);
    expect(repository.stored.language, AppLanguage.traditionalChinese);
  });

  test('changes persist through the repository', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final driftRepository = DriftSettingsRepository(database);
    final persistentContainer = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(driftRepository),
      ],
    );
    addTearDown(persistentContainer.dispose);

    persistentContainer
        .read(settingsControllerProvider.notifier)
        .setThemeMode(AppThemeMode.dark);
    persistentContainer
        .read(settingsControllerProvider.notifier)
        .setAccentColor(AccentColor.pink);
    // Persistence is fire-and-forget; let the writes land.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final loaded = await driftRepository.load();
    expect(loaded.themeMode, AppThemeMode.dark);
    expect(loaded.accentColor, AccentColor.pink);
  });

  test('initial settings override is the starting state', () {
    final preloaded = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(themeMode: AppThemeMode.dark),
        ),
      ],
    );
    addTearDown(preloaded.dispose);
    expect(
      preloaded.read(settingsControllerProvider).themeMode,
      AppThemeMode.dark,
    );
  });
}
