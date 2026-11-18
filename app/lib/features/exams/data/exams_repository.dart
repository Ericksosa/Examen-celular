import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../domain/exam_enums.dart';

/// An exam with what the list shows.
class ExamSummary {
  const ExamSummary({
    required this.exam,
    required this.groupName,
    required this.questionCount,
    required this.totalPoints,
    this.groupSubject = '',
    this.studentCount = 0,
  });

  final Exam exam;
  final String groupName;

  /// The group's subject area ("Matemática"); may be empty.
  final String groupSubject;

  /// Students in the group = answer sheets to print and scan.
  final int studentCount;
  final int questionCount;
  final double totalPoints;
}

/// A question as placed in an exam.
class ExamQuestionItem {
  const ExamQuestionItem({required this.examQuestion, required this.question});

  final ExamQuestion examQuestion;
  final Question question;
}

/// Exams and their questions (offline-first; soft delete; every write bumps
/// `updatedAt` for the sync).
class ExamsRepository {
  ExamsRepository(this._db);

  final AppDatabase _db;

  Stream<List<ExamSummary>> watchExams() => _db
      .customSelect(
        'SELECT e.*, g.name AS group_name, '
        'g.subject_area AS group_subject, '
        '(SELECT COUNT(*) FROM students s '
        '  WHERE s.group_id = e.group_id AND s.deleted_at IS NULL) '
        '  AS student_count, '
        'COUNT(eq.id) AS question_count, '
        'COALESCE(SUM(eq.points), 0) AS total_points '
        'FROM exams e '
        'LEFT JOIN "groups" g ON g.id = e.group_id '
        'LEFT JOIN exam_questions eq '
        '  ON eq.exam_id = e.id AND eq.deleted_at IS NULL '
        'WHERE e.deleted_at IS NULL '
        'GROUP BY e.id '
        'ORDER BY e.updated_at DESC',
        readsFrom: {_db.exams, _db.groups, _db.examQuestions, _db.students},
      )
      .watch()
      .asyncMap(
        (rows) async => [
          for (final r in rows)
            ExamSummary(
              exam: await _db.exams.mapFromRow(r),
              groupName: r.read<String?>('group_name') ?? '',
              groupSubject: r.read<String?>('group_subject') ?? '',
              studentCount: r.read<int>('student_count'),
              questionCount: r.read<int>('question_count'),
              totalPoints: ExamScoring.totalPoints([
                r.read<double>('total_points'),
              ]),
            ),
        ],
      );

  Stream<Exam?> watchExam(String id) => (_db.select(
    _db.exams,
  )..where((e) => e.id.equals(id) & e.deletedAt.isNull())).watchSingleOrNull();

  Future<Exam?> getExam(String id) => (_db.select(
    _db.exams,
  )..where((e) => e.id.equals(id) & e.deletedAt.isNull())).getSingleOrNull();

  /// Exams that count against the free plan: not deleted, not graded.
  Future<int> countActiveExams() async {
    final count = _db.exams.id.count();
    final q = _db.selectOnly(_db.exams)
      ..addColumns([count])
      ..where(
        _db.exams.deletedAt.isNull() &
            _db.exams.status.equalsValue(ExamStatus.graded).not(),
      );
    return (await q.map((r) => r.read(count)).getSingle()) ?? 0;
  }

  Future<String> createExam({
    required String groupId,
    required String title,
    String instructions = '',
    double gradeScale = 100,
  }) async {
    final row = await _db
        .into(_db.exams)
        .insertReturning(
          ExamsCompanion.insert(
            groupId: groupId,
            title: title.trim(),
            instructions: Value(instructions.trim()),
            gradeScale: Value(gradeScale),
          ),
        );
    return row.id;
  }

  Future<void> updateExamInfo(
    String id, {
    required String groupId,
    required String title,
    required String instructions,
    double? gradeScale,
  }) => _updateExam(
    id,
    ExamsCompanion(
      groupId: Value(groupId),
      title: Value(title.trim()),
      instructions: Value(instructions.trim()),
      gradeScale: gradeScale == null ? const Value.absent() : Value(gradeScale),
    ),
  );

  Future<void> setStatus(String id, ExamStatus status) =>
      _updateExam(id, ExamsCompanion(status: Value(status)));

  /// Soft-deletes the exam and its question placements (not the questions).
  Future<void> deleteExam(String id) => _db.transaction(() async {
    final now = DateTime.now();
    await _updateExam(id, ExamsCompanion(deletedAt: Value(now)), now: now);
    await (_db.update(
      _db.examQuestions,
    )..where((q) => q.examId.equals(id) & q.deletedAt.isNull())).write(
      ExamQuestionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  Future<void> _updateExam(
    String id,
    ExamsCompanion changes, {
    DateTime? now,
  }) async {
    await (_db.update(_db.exams)
          ..where((e) => e.id.equals(id) & e.deletedAt.isNull()))
        .write(changes.copyWith(updatedAt: Value(now ?? DateTime.now())));
  }

  /// Bumps the exam's `updatedAt` when its questions change (list order).
  Future<void> _touch(String examId, DateTime now) =>
      _updateExam(examId, const ExamsCompanion(), now: now);

  // ---- Questions of an exam ----

  Stream<List<ExamQuestionItem>> watchItems(String examId) =>
      _itemsQuery(examId).watch().map(_mapItems);

  Future<List<ExamQuestionItem>> getItems(String examId) async =>
      _mapItems(await _itemsQuery(examId).get());

  JoinedSelectStatement<HasResultSet, dynamic> _itemsQuery(String examId) =>
      _db.select(_db.examQuestions).join([
          innerJoin(
            _db.questions,
            _db.questions.id.equalsExp(_db.examQuestions.questionId),
          ),
        ])
        ..where(
          _db.examQuestions.examId.equals(examId) &
              _db.examQuestions.deletedAt.isNull(),
        )
        ..orderBy([OrderingTerm.asc(_db.examQuestions.sortOrder)]);

  List<ExamQuestionItem> _mapItems(List<TypedResult> rows) => [
    for (final r in rows)
      ExamQuestionItem(
        examQuestion: r.readTable(_db.examQuestions),
        question: r.readTable(_db.questions),
      ),
  ];

  /// Appends bank questions to the exam with their default points.
  /// Questions already in the exam are skipped. Returns how many were added.
  Future<int> addQuestions(String examId, List<String> questionIds) =>
      _db.transaction(() async {
        final current = await getItems(examId);
        final present = {for (final i in current) i.question.id};
        final toAdd = [
          for (final id in questionIds)
            if (present.add(id)) id,
        ];
        if (toAdd.isEmpty) return 0;
        final questions = await (_db.select(
          _db.questions,
        )..where((q) => q.id.isIn(toAdd) & q.deletedAt.isNull())).get();
        final byId = {for (final q in questions) q.id: q};
        var order = current.length;
        await _db.batch((b) {
          for (final id in toAdd) {
            final q = byId[id];
            if (q == null) continue;
            b.insert(
              _db.examQuestions,
              ExamQuestionsCompanion.insert(
                examId: examId,
                questionId: id,
                sortOrder: ++order,
                points: q.defaultPoints,
              ),
            );
          }
        });
        await _touch(examId, DateTime.now());
        return order - current.length;
      });

  /// Voids (or restores) a question: grades are recomputed at once.
  Future<void> setVoided(String examQuestionId, bool voided) async {
    await (_db.update(
      _db.examQuestions,
    )..where((q) => q.id.equals(examQuestionId) & q.deletedAt.isNull())).write(
      ExamQuestionsCompanion(
        voided: Value(voided),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> setPoints(String examQuestionId, double points) async {
    await (_db.update(
      _db.examQuestions,
    )..where((q) => q.id.equals(examQuestionId) & q.deletedAt.isNull())).write(
      ExamQuestionsCompanion(
        points: Value(points),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Removes the question from the exam (not from the bank) and closes the
  /// gap in the order.
  Future<void> removeItem(String examQuestionId) => _db.transaction(() async {
    final row =
        await (_db.select(
              _db.examQuestions,
            )..where((q) => q.id.equals(examQuestionId) & q.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) return;
    final now = DateTime.now();
    await (_db.update(
      _db.examQuestions,
    )..where((q) => q.id.equals(examQuestionId))).write(
      ExamQuestionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    final rest = await getItems(row.examId);
    await _renumber([for (final i in rest) i.examQuestion], now);
    await _touch(row.examId, now);
  });

  /// Saves a new order: [orderedIds] (exam_question ids) become 1..n.
  Future<void> reorder(String examId, List<String> orderedIds) =>
      _db.transaction(() async {
        final items = await getItems(examId);
        final byId = {for (final i in items) i.examQuestion.id: i.examQuestion};
        final now = DateTime.now();
        await _renumber([for (final id in orderedIds) ?byId[id]], now);
        await _touch(examId, now);
      });

  Future<void> _renumber(List<ExamQuestion> ordered, DateTime now) async {
    for (final (i, eq) in ordered.indexed) {
      if (eq.sortOrder == i + 1) continue;
      await (_db.update(
        _db.examQuestions,
      )..where((q) => q.id.equals(eq.id))).write(
        ExamQuestionsCompanion(sortOrder: Value(i + 1), updatedAt: Value(now)),
      );
    }
  }
}

final examsRepositoryProvider = Provider<ExamsRepository>(
  (ref) => ExamsRepository(ref.watch(appDatabaseProvider)),
);

final examListProvider = StreamProvider.autoDispose<List<ExamSummary>>(
  (ref) => ref.watch(examsRepositoryProvider).watchExams(),
);

final examByIdProvider = StreamProvider.autoDispose.family<Exam?, String>(
  (ref, id) => ref.watch(examsRepositoryProvider).watchExam(id),
);

final examItemsProvider = StreamProvider.autoDispose
    .family<List<ExamQuestionItem>, String>(
      (ref, examId) => ref.watch(examsRepositoryProvider).watchItems(examId),
    );
