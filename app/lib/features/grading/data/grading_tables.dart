import 'package:drift/drift.dart';

import '../../../core/database/sync_columns.dart';
import '../../exams/data/exam_tables.dart';
import '../../groups/data/groups_tables.dart';

/// One corrected answer sheet (task 1.8). Answers are stored in the order of
/// the sheet's version; score and grade are recomputed from them whenever
/// the key, the points or the scale change.
@DataClassName('Submission')
class Submissions extends Table with SyncColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get examVersionId => text().references(ExamVersions, #id)();

  /// Null for a blank extra sheet not assigned to a student yet.
  TextColumn get studentId => text().nullable().references(Students, #id)();

  /// Id printed in the QR ("extra-3" for blank sheets): scanning the same
  /// sheet again replaces this row.
  TextColumn get sheetId => text()();

  /// JSON list, one entry per question of the version: option index or null.
  TextColumn get answers => text()();

  /// JSON list of positions the teacher had to check.
  TextColumn get doubtful => text().withDefault(const Constant('[]'))();
  RealColumn get score => real()();
  RealColumn get grade => real()();
  TextColumn get source => text().withDefault(const Constant('scanner'))();

  /// Straightened photo of the sheet (JPEG), kept for audit; the teacher
  /// can delete it.
  BlobColumn get scanImage => blob().nullable()();
}
