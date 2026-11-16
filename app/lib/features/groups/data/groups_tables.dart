import 'package:drift/drift.dart';

import '../../../core/database/sync_columns.dart';

/// A class/section the teacher works with (e.g. "4to B, Matemática").
@DataClassName('SchoolGroup')
class Groups extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get grade => text().withDefault(const Constant(''))();
  TextColumn get subjectArea => text().withDefault(const Constant(''))();
  TextColumn get schoolYear => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Minimal student data (CLAUDE.md rule 8): name and list number only.
@DataClassName('Student')
class Students extends Table with SyncColumns {
  TextColumn get groupId => text().references(Groups, #id)();
  TextColumn get name => text().withLength(min: 1, max: 160)();

  /// 1..n without gaps among the group's non-deleted students.
  IntColumn get listNumber => integer()();
}
