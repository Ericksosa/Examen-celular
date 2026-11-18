import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../exams/data/exam_versions_repository.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../../exams/domain/version_shuffler.dart';
import '../../print/domain/answer_sheet_layout.dart';
import '../../print/domain/sheet_qr_payload.dart';
import '../../question_bank/data/questions_repository.dart';
import '../domain/exam_results.dart';
import '../domain/grader.dart';
import '../domain/integrity_signals.dart';

enum SaveScanError { examNotFound, versionNotPrinted }

/// What happened when a scanned sheet was saved.
class SaveScanResult {
  const SaveScanResult({
    this.error,
    this.studentName,
    this.grade = 0,
    this.scale = 100,
    this.replaced = false,
  });

  final SaveScanError? error;

  /// Null for a blank extra sheet.
  final String? studentName;
  final double grade;
  final double scale;

  /// The same sheet had been scanned before.
  final bool replaced;
}

/// Corrected sheets of an exam (task 1.8). Grades are always recomputed from
/// the stored answers with the current key, points and scale.
class SubmissionsRepository {
  SubmissionsRepository(this._db);

  final AppDatabase _db;

  ExamsRepository get _exams => ExamsRepository(_db);
  ExamVersionsRepository get _versions => ExamVersionsRepository(_db);

  /// Saves (or replaces) the sheet read by the scanner.
  /// [assignTo]: student chosen by the teacher for a blank extra sheet.
  Future<SaveScanResult> saveScan({
    required SheetQrPayload qr,
    required List<int?> answers,
    List<int> doubtful = const [],
    String? assignTo,
    Uint8List? image,
  }) => _save(
    qr: qr,
    answers: answers,
    doubtful: doubtful,
    source: 'scanner',
    assignTo: assignTo,
    image: image,
  );

  Future<Uint8List?> scanImage(String submissionId) async => (await (_db.select(
    _db.submissions,
  )..where((s) => s.id.equals(submissionId))).getSingleOrNull())?.scanImage;

  /// Deletes the kept photo of a sheet (the grade stays).
  Future<void> deleteScanImage(String submissionId) =>
      (_db.update(
        _db.submissions,
      )..where((s) => s.id.equals(submissionId))).write(
        SubmissionsCompanion(
          scanImage: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// The saved sheet with this QR, if it was already scanned: its student
  /// name and grade (for "replace?").
  Future<({String? studentName, double grade})?> alreadyScanned(
    SheetQrPayload qr,
  ) async {
    final row =
        await (_db.select(_db.submissions)..where(
              (s) =>
                  s.examId.equals(qr.examId) &
                  s.sheetId.equals(qr.studentId) &
                  s.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final offset = AnswerSheetLayout.byId(qr.layoutId)?.firstQuestion ?? 0;
    final size = AnswerSheetLayout.byId(qr.layoutId)?.questionCount ?? 0;
    final saved = [for (final a in jsonDecode(row.answers) as List) a as int?];
    final thisSheet = [
      for (var i = offset; i < offset + size && i < saved.length; i++) saved[i],
    ];
    // First time this sheet (e.g. the 2nd sheet of a 100-question exam).
    if (thisSheet.every((a) => a == null)) return null;
    final student = row.studentId == null
        ? null
        : await (_db.select(
            _db.students,
          )..where((s) => s.id.equals(row.studentId!))).getSingleOrNull();
    return (studentName: student?.name, grade: row.grade);
  }

  /// Students of the exam's group, those without a corrected sheet first
  /// (to assign a blank extra sheet).
  Future<List<Student>> studentsToAssign(String examId) async {
    final exam = await _exams.getExam(examId);
    if (exam == null) return const [];
    final students =
        await (_db.select(_db.students)
              ..where(
                (s) => s.groupId.equals(exam.groupId) & s.deletedAt.isNull(),
              )
              ..orderBy([(s) => OrderingTerm.asc(s.listNumber)]))
            .get();
    final done = {
      for (final s in await (_db.select(
        _db.submissions,
      )..where((s) => s.examId.equals(examId) & s.deletedAt.isNull())).get())
        ?s.studentId,
    };
    return [
      ...students.where((s) => !done.contains(s.id)),
      ...students.where((s) => done.contains(s.id)),
    ];
  }

  /// Saves the answers of a student in Modo Aula (origin `live`); called on
  /// every answer, so the grade is always up to date.
  Future<SaveScanResult> saveLive({
    required String examId,
    required ExamVersion version,
    required String studentId,
    required List<int?> answers,
  }) => _save(
    qr: SheetQrPayload(
      layoutId: 1,
      examId: examId,
      version: version,
      studentId: studentId,
    ),
    answers: answers,
    source: 'live',
    sheetId: 'live-$studentId',
  );

  Future<SaveScanResult> _save({
    required SheetQrPayload qr,
    required List<int?> answers,
    required String source,
    List<int> doubtful = const [],
    String? sheetId,
    String? assignTo,
    Uint8List? image,
  }) => _db.transaction(() async {
    final exam = await _exams.getExam(qr.examId);
    if (exam == null) {
      return const SaveScanResult(error: SaveScanError.examNotFound);
    }
    final row =
        await (_db.select(_db.examVersions)..where(
              (v) =>
                  v.examId.equals(exam.id) &
                  v.letter.equals(qr.version.code) &
                  v.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) {
      return const SaveScanResult(error: SaveScanError.versionNotPrinted);
    }
    final plan = (await _versions.getStored(
      exam.id,
    )).firstWhere((p) => p.version == qr.version);
    final items = await _exams.getItems(exam.id);
    final points = _pointsFor(plan, items);
    // A second sheet (questions 51–100) fills its part of the answers.
    final offset = AnswerSheetLayout.byId(qr.layoutId)?.firstQuestion ?? 0;
    final previous =
        await (_db.select(_db.submissions)..where(
              (s) =>
                  s.examId.equals(exam.id) &
                  s.sheetId.equals(sheetId ?? qr.studentId) &
                  s.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    final keyLength = plan.answerKey.length;
    final before = previous == null
        ? const <int?>[]
        : [for (final a in jsonDecode(previous.answers) as List) a as int?];
    final end = (offset + answers.length).clamp(0, keyLength);
    // Single-sheet exams replace everything; a two-sheet exam keeps what
    // the other sheet already had.
    final kept = [
      for (var i = 0; i < keyLength; i++)
        if (i >= offset && i < end)
          answers[i - offset]
        else if (keyLength > 50 && i < before.length)
          before[i]
        else
          null,
    ];
    final replacedThisSheet =
        previous != null &&
        [
          for (var i = offset; i < end && i < before.length; i++) before[i],
        ].any((a) => a != null);
    final result = Grader.grade(
      key: plan.answerKey,
      points: points,
      answers: kept,
      scale: exam.gradeScale,
      voided: _voidedFor(plan, items),
    );

    final isExtra = qr.studentId.startsWith('extra-');
    final studentId = assignTo ?? (isExtra ? null : qr.studentId);
    final student = studentId == null
        ? null
        : await (_db.select(
            _db.students,
          )..where((s) => s.id.equals(studentId))).getSingleOrNull();
    final data = SubmissionsCompanion(
      examId: Value(exam.id),
      examVersionId: Value(row.id),
      studentId: Value(student?.id),
      sheetId: Value(sheetId ?? qr.studentId),
      source: Value(source),
      scanImage: image == null ? const Value.absent() : Value(image),
      answers: Value(jsonEncode(kept)),
      doubtful: Value(jsonEncode(doubtful)),
      score: Value(result.score),
      grade: Value(result.grade),
      updatedAt: Value(DateTime.now()),
    );
    if (previous == null) {
      await _db.into(_db.submissions).insert(data);
    } else {
      await (_db.update(
        _db.submissions,
      )..where((s) => s.id.equals(previous.id))).write(data);
    }
    return SaveScanResult(
      studentName: student?.name,
      grade: result.grade,
      scale: exam.gradeScale,
      replaced: replacedThisSheet,
    );
  });

  /// Results of an exam, recomputed when anything they depend on changes.
  Stream<ExamResults?> watchResults(String examId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.exams,
          _db.examQuestions,
          _db.questions,
          _db.examVersions,
          _db.submissions,
          _db.students,
          _db.groups,
          _db.appPreferences,
        },
      )
      .watch()
      .asyncMap((_) => results(examId));

  Future<ExamResults?> results(String examId) async {
    final exam = await _exams.getExam(examId);
    if (exam == null) return null;
    final items = await _exams.getItems(examId);
    final group = await (_db.select(
      _db.groups,
    )..where((g) => g.id.equals(exam.groupId))).getSingleOrNull();
    final students =
        await (_db.select(_db.students)..where(
              (s) => s.groupId.equals(exam.groupId) & s.deletedAt.isNull(),
            ))
            .get();
    final byStudent = {for (final s in students) s.id: s};
    final versionRows = await (_db.select(
      _db.examVersions,
    )..where((v) => v.examId.equals(examId))).get();
    final letterOf = {for (final v in versionRows) v.id: v.letter};
    final plans = {
      for (final p in await _versions.getStored(examId)) p.version.code: p,
    };
    final subs = await (_db.select(
      _db.submissions,
    )..where((s) => s.examId.equals(examId) & s.deletedAt.isNull())).get();
    final prefs = await PreferencesRepository(_db).get();
    final passMark = Grader.passMarkFor(
      passMark: prefs.passMark,
      prefScale: prefs.gradeScale,
      examScale: exam.gradeScale,
    );

    final original = [for (final i in items) i.examQuestion.id];
    final tagIds = {
      for (final i in items)
        ...QuestionsRepository.toDraft(i.question).curriculumNodeIds,
    };
    final tagNames = {
      for (final n in await (_db.select(
        _db.curriculumNodes,
      )..where((n) => n.id.isIn(tagIds))).get())
        n.id: n.name,
    };
    final sheets = <GradedSheet>[];
    for (final s in subs) {
      final plan = plans[letterOf[s.examVersionId]];
      if (plan == null) continue;
      final answers = [
        for (final a in jsonDecode(s.answers) as List) a as int?,
      ];
      final r = Grader.grade(
        key: plan.answerKey,
        points: _pointsFor(plan, items),
        answers: answers,
        scale: exam.gradeScale,
        voided: _voidedFor(plan, items),
      );
      // Back to the teacher's order: question id -> original option index.
      final chosen = <String, int?>{};
      final correct = <String, bool>{};
      for (final (pos, id) in plan.questionOrder.indexed) {
        final a = pos < answers.length ? answers[pos] : null;
        final optionId = a == null ? null : plan.optionOrders[id]![a];
        final originalOptions =
            plans['A']?.optionOrders[id] ?? plan.optionOrders[id]!;
        chosen[id] = optionId == null
            ? null
            : originalOptions.indexOf(optionId);
        correct[id] = r.correct[pos] ?? false;
      }
      final student = byStudent[s.studentId];
      sheets.add(
        GradedSheet(
          submissionId: s.id,
          studentId: student?.id,
          studentName: student?.name,
          listNumber: student?.listNumber,
          version: letterOf[s.examVersionId] ?? '',
          score: r.score,
          maxScore: r.maxScore,
          grade: r.grade,
          chosen: chosen,
          correct: correct,
          doubtful: (jsonDecode(s.doubtful) as List).length,
        ),
      );
    }
    sheets.sort(
      (a, b) => (a.listNumber ?? 1 << 30).compareTo(b.listNumber ?? 1 << 30),
    );

    return ExamResults.compute(
      exam: exam,
      groupName: group?.name ?? '',
      groupSubject: group?.subjectArea ?? '',
      studentCount: students.length,
      passMark: passMark,
      questions: [
        for (final i in items)
          () {
            final d = QuestionsRepository.toDraft(i.question);
            return ResultQuestion(
              id: i.examQuestion.id,
              stem: d.stem,
              voided: i.examQuestion.voided,
              correct: {
                for (final (j, o) in d.options.indexed)
                  if (d.correctOptionIds.contains(o.id)) j,
              },
              tags: [for (final id in d.curriculumNodeIds) ?tagNames[id]],
            );
          }(),
      ],
      originalOrder: original,
      sheets: sheets,
    );
  }

  Future<bool> hasSubmissions(String examId) async =>
      (await (_db.select(_db.submissions)
                ..where((s) => s.examId.equals(examId) & s.deletedAt.isNull())
                ..limit(1))
              .get())
          .isNotEmpty;

  /// Semaphore events of the exam's live sessions, per student.
  /// "Empezar de nuevo": the exam can be given again from scratch. Its
  /// sheets (with their photos), live sessions and semaphore events are
  /// deleted (soft delete, so a future sync removes them too) and it goes
  /// back to "ready". The questions and versions stay.
  Future<void> restartExam(String examId) => _db.transaction(() async {
    final now = DateTime.now();
    await (_db.update(
      _db.submissions,
    )..where((s) => s.examId.equals(examId) & s.deletedAt.isNull())).write(
      SubmissionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        scanImage: const Value(null),
      ),
    );
    final sessions = await (_db.select(
      _db.liveSessions,
    )..where((l) => l.examId.equals(examId) & l.deletedAt.isNull())).get();
    final ids = [for (final l in sessions) l.id];
    if (ids.isNotEmpty) {
      await (_db.update(
        _db.integrityEvents,
      )..where((e) => e.sessionId.isIn(ids) & e.deletedAt.isNull())).write(
        IntegrityEventsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(_db.liveSessions)..where((l) => l.id.isIn(ids))).write(
        LiveSessionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    }
    await (_db.update(_db.exams)..where((e) => e.id.equals(examId))).write(
      ExamsCompanion(
        status: const Value(ExamStatus.ready),
        updatedAt: Value(now),
      ),
    );
  });

  Future<Map<String, LiveTrace>> liveTraces(String examId) async {
    final rows = await _db
        .customSelect(
          'SELECT ie.student_id AS sid, ie.kind AS kind, ie.at AS at '
          'FROM integrity_events ie '
          'JOIN live_sessions ls ON ls.id = ie.session_id '
          'WHERE ls.exam_id = ? AND ie.student_id IS NOT NULL '
          'AND ls.deleted_at IS NULL AND ie.deleted_at IS NULL '
          'ORDER BY ie.at',
          variables: [Variable.withString(examId)],
          readsFrom: {_db.integrityEvents, _db.liveSessions},
        )
        .get();
    final counts = <String, Map<String, int>>{};
    final approved = <String, DateTime>{};
    final submitted = <String, DateTime>{};
    for (final r in rows) {
      final sid = r.read<String>('sid');
      final kind = r.read<String>('kind');
      final at = r.read<DateTime>('at');
      (counts[sid] ??= {}).update(kind, (n) => n + 1, ifAbsent: () => 1);
      if (kind == 'approved') approved.putIfAbsent(sid, () => at);
      if (kind == 'submitted') submitted[sid] = at;
    }
    return {
      for (final sid in counts.keys)
        sid: LiveTrace(
          counts: counts[sid]!,
          approvedAt: approved[sid],
          submittedAt: submitted[sid],
        ),
    };
  }

  /// Exams with at least one corrected sheet.
  /// Exam id -> how many students of the list already have a sheet
  /// (scanned or live). Blank extra sheets not assigned yet do not count.
  Stream<Map<String, int>> watchScannedCounts() {
    final count = _db.submissions.studentId.count(distinct: true);
    final q = _db.selectOnly(_db.submissions)
      ..addColumns([_db.submissions.examId, count])
      ..where(
        _db.submissions.deletedAt.isNull() &
            _db.submissions.studentId.isNotNull(),
      )
      ..groupBy([_db.submissions.examId]);
    return q.watch().map(
      (rows) => {
        for (final r in rows)
          r.read(_db.submissions.examId)!: r.read(count) ?? 0,
      },
    );
  }

  Stream<Set<String>> watchGradedExamIds() {
    final q = _db.selectOnly(_db.submissions, distinct: true)
      ..addColumns([_db.submissions.examId])
      ..where(_db.submissions.deletedAt.isNull());
    return q
        .map((r) => r.read(_db.submissions.examId)!)
        .watch()
        .map((ids) => ids.toSet());
  }

  static Set<int> _voidedFor(VersionPlan plan, List<ExamQuestionItem> items) {
    final voided = {
      for (final i in items)
        if (i.examQuestion.voided) i.examQuestion.id,
    };
    return {
      for (final (pos, id) in plan.questionOrder.indexed)
        if (voided.contains(id)) pos,
    };
  }

  static List<double> _pointsFor(
    VersionPlan plan,
    List<ExamQuestionItem> items,
  ) {
    final byId = {for (final i in items) i.examQuestion.id: i};
    return [
      for (final id in plan.questionOrder) byId[id]?.examQuestion.points ?? 0,
    ];
  }
}

final submissionsRepositoryProvider = Provider<SubmissionsRepository>(
  (ref) => SubmissionsRepository(ref.watch(appDatabaseProvider)),
);

final examResultsProvider = StreamProvider.autoDispose
    .family<ExamResults?, String>(
      (ref, examId) =>
          ref.watch(submissionsRepositoryProvider).watchResults(examId),
    );

/// Students with a sheet per exam (Inicio: sheets left to scan).
final scannedCountsProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(submissionsRepositoryProvider).watchScannedCounts(),
);

final gradedExamIdsProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) => ref.watch(submissionsRepositoryProvider).watchGradedExamIds(),
);

/// Opens an exam: Resultados once it has corrected sheets, else the editor.
Future<void> openExam(
  BuildContext context,
  WidgetRef ref,
  String examId,
) async {
  final graded = await ref
      .read(submissionsRepositoryProvider)
      .hasSubmissions(examId);
  if (!context.mounted) return;
  await context.push(
    graded ? AppRoutes.examResults(examId) : AppRoutes.exam(examId),
  );
}

/// Grades of a group: students × exams (Informes).
class Gradebook {
  const Gradebook({required this.exams, required this.grades});

  /// Exams of the group with at least one corrected sheet, oldest first.
  final List<ExamResults> exams;

  /// studentId -> examId -> grade on 0–100.
  final Map<String, Map<String, double>> grades;

  /// Mean of all grades (0–100), or null.
  double? get average {
    final all = [for (final m in grades.values) ...m.values];
    if (all.isEmpty) return null;
    return (all.reduce((a, b) => a + b) / all.length * 10).round() / 10;
  }

  /// Students whose average is under [passMark] (0–100).
  int below(double passMark) => grades.values.where((m) {
    if (m.isEmpty) return false;
    final avg = m.values.reduce((a, b) => a + b) / m.length;
    return avg < passMark;
  }).length;
}

extension GradebookQueries on SubmissionsRepository {
  /// Gradebook of [groupId], recomputed when grades change.
  Stream<Gradebook> watchGradebook(String groupId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.exams,
          _db.examQuestions,
          _db.submissions,
          _db.examVersions,
          _db.students,
        },
      )
      .watch()
      .asyncMap((_) async {
        final exams =
            await (_db.select(_db.exams)
                  ..where(
                    (e) => e.groupId.equals(groupId) & e.deletedAt.isNull(),
                  )
                  ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
                .get();
        final withSheets = <ExamResults>[];
        final grades = <String, Map<String, double>>{};
        for (final e in exams) {
          final r = await results(e.id);
          if (r == null || r.sheets.isEmpty) continue;
          withSheets.add(r);
          for (final s in r.sheets) {
            final id = s.studentId;
            if (id == null) continue;
            (grades[id] ??= {})[e.id] = r.scale == 0
                ? 0
                : (s.grade / r.scale * 1000).round() / 10;
          }
        }
        return Gradebook(exams: withSheets, grades: grades);
      });
}

final gradebookProvider = StreamProvider.autoDispose.family<Gradebook, String>(
  (ref, groupId) =>
      ref.watch(submissionsRepositoryProvider).watchGradebook(groupId),
);
