import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/app_shell.dart';
import 'package:habit_tracker/app/desktop_layout.dart';
import 'package:habit_tracker/core/desktop/desktop_integration.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Root widget. Wires localization and the user-selected appearance
/// (theme mode + accent color) into a Cupertino-style app shell so the
/// UI looks native-iOS on both iOS and Android.
class HabitTrackerApp extends ConsumerWidget {
  const HabitTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    return CupertinoApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.cupertino(settings),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: switch (settings.language) {
        AppLanguage.system => null,
        AppLanguage.traditionalChinese => const Locale('zh', 'TW'),
        AppLanguage.english => const Locale('en'),
      },
      scrollBehavior: const DesktopScrollBehavior(),
      home: const DesktopIntegration(
        child: DesktopContentFrame(child: AppShell()),
      ),
    );
  }
}
