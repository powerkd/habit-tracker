import 'package:drift/drift.dart';

/// Key-value settings storage. New settings need no schema change;
/// values are stored as strings (enum names for appearance choices).
@DataClassName('SettingEntry')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
