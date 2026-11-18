import 'package:drift/drift.dart';

/// Device preferences as key/value text (teacher name, language, curriculum,
/// grade scale, paper, theme, onboarding done). Local only: they are not
/// synced; the account (task 1.12) decides what to upload.
@DataClassName('AppPreference')
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
