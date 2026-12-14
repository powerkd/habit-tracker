import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/data/drift_settings_repository.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted appearance before the first frame so the app does
  // not flash the default theme. Falls back to defaults on any error.
  final database = AppDatabase();
  var initialSettings = const AppSettings();
  try {
    initialSettings = await DriftSettingsRepository(database).load();
  } on Object {
    // Keep defaults; settings can still be changed in-session.
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        initialSettingsProvider.overrideWithValue(initialSettings),
      ],
      child: const HabitTrackerApp(),
    ),
  );
}
