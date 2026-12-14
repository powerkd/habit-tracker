// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '習慣追蹤';

  @override
  String get habitsTab => '習慣';

  @override
  String get settingsTab => '設定';

  @override
  String get habitsEmptyTitle => '還沒有習慣';

  @override
  String get habitsEmptyMessage => '習慣功能即將推出，這個版本只驗證專案骨架。';

  @override
  String get appearanceSection => '外觀';

  @override
  String get themeModeLabel => '主題';

  @override
  String get themeSystem => '系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColorLabel => '主題色';

  @override
  String get accentBlue => '藍色';

  @override
  String get accentGreen => '綠色';

  @override
  String get accentOrange => '橘色';

  @override
  String get accentPurple => '紫色';

  @override
  String get accentPink => '粉紅色';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => '習慣追蹤';

  @override
  String get habitsTab => '習慣';

  @override
  String get settingsTab => '設定';

  @override
  String get habitsEmptyTitle => '還沒有習慣';

  @override
  String get habitsEmptyMessage => '習慣功能即將推出，這個版本只驗證專案骨架。';

  @override
  String get appearanceSection => '外觀';

  @override
  String get themeModeLabel => '主題';

  @override
  String get themeSystem => '系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColorLabel => '主題色';

  @override
  String get accentBlue => '藍色';

  @override
  String get accentGreen => '綠色';

  @override
  String get accentOrange => '橘色';

  @override
  String get accentPurple => '紫色';

  @override
  String get accentPink => '粉紅色';
}
