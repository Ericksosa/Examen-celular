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
}
