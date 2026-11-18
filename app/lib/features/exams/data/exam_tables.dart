import 'package:drift/drift.dart';

import '../../../core/database/sync_columns.dart';
import '../../groups/data/groups_tables.dart';
import '../../question_bank/data/question_tables.dart';
import '../domain/exam_enums.dart';

/// An exam for one group. The total score is not stored: it is the sum of
/// its `exam_questions.points`, so it can never go out of date.
@DataClassName('Exam')
class Exams extends Table with SyncColumns {
  /// Teacher account id; empty until there is an account (task 1.12).
  TextColumn get teacherId => text().withDefault(const Constant(''))();
  TextColumn get groupId => text().references(Groups, #id)();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  TextColumn get mode =>
      textEnum<ExamMode>().withDefault(Constant(ExamMode.printed.name))();

  /// Maximum grade (the score is converted to this scale; task 1.8).
  RealColumn get gradeScale => real().withDefault(const Constant(100))();
  TextColumn get status =>
      textEnum<ExamStatus>().withDefault(Constant(ExamStatus.draft.name))();

  /// Versions B, C and D change the question order (task 1.5).
  BoolColumn get shuffleQuestions =>
      boolean().withDefault(const Constant(true))();

  /// Versions B, C and D change the order of the options.
  BoolColumn get shuffleOptions =>
      boolean().withDefault(const Constant(true))();
}

/// A question placed in an exam, with its position and points. It points to
/// the bank question, so editing the question updates every exam using it;
/// printed versions keep their own answer key (task 1.5).
@DataClassName('ExamQuestion')
class ExamQuestions extends Table with SyncColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get questionId => text().references(Questions, #id)();

  /// 1..n without gaps among the exam's non-deleted rows.
  IntColumn get sortOrder => integer()();
  RealColumn get points => real()();

  /// Stays at its position in every version.
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();

  /// Voided after the exam (a badly written question): counts for nobody.
  BoolColumn get voided => boolean().withDefault(const Constant(false))();
}

/// One printed version (A–D) of an exam: the shuffle frozen at print time,
/// so the key used to grade a sheet never changes if the bank question is
/// edited later. Rebuilt from [seed] while the exam is being prepared.
@DataClassName('ExamVersionRow')
class ExamVersions extends Table with SyncColumns {
  TextColumn get examId => text().references(Exams, #id)();

  /// "A".."D" (the code printed in the sheet QR).
  TextColumn get letter => text().withLength(min: 1, max: 1)();
  IntColumn get seed => integer()();

  /// JSON list of exam_question ids in this version's order.
  TextColumn get questionOrder => text()();

  /// JSON map exam_question id -> option ids in this version's order.
  TextColumn get optionOrders => text()();

  /// JSON list (one entry per position) of the correct option indexes.
  TextColumn get answerKey => text()();
}
