import 'package:drift/drift.dart';

import '../domain/curriculum_module_spec.dart';

/// Curriculum modules imported from `assets/curriculum/*.json`.
///
/// Not synced and not edited by the teacher: the asset is the source of
/// truth, so ids come from the JSON instead of being generated (see
/// `SyncColumns` for teacher data).
@DataClassName('CurriculumModule')
class CurriculumModules extends Table {
  TextColumn get id => text()();

  /// ISO 3166-1 alpha-2, empty for the generic module.
  TextColumn get country => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get language => text()();

  /// Version imported; the loader re-imports when the asset's is higher.
  IntColumn get version => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CurriculumNode')
class CurriculumNodes extends Table {
  /// Stable id from the JSON; question tags reference it.
  TextColumn get id => text()();
  TextColumn get moduleId => text().references(CurriculumModules, #id)();
  TextColumn get parentId => text().nullable()();
  TextColumn get type => textEnum<CurriculumNodeType>()();
  TextColumn get code => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();

  /// Removed from the asset in a later version. Kept (never deleted) so
  /// questions already tagged with it keep their tag.
  BoolColumn get retired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
