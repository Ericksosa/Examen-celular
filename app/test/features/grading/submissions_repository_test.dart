import 'dart:math' as math;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/exams/data/exam_versions_repository.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/exams/domain/exam_enums.dart';
import 'package:examen_app/features/grading/data/submissions_repository.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:examen_app/core/l10n/generated/app_localizations.dart';
import 'package:examen_app/features/grading/data/results_export.dart';
import 'package:examen_app/features/groups/data/xlsx_reader.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'dart:typed_data';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late SubmissionsRepository subs;
  late ExamVersionsRepository versions;
  late String examId;
  late List<String> studentIds;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    subs = SubmissionsRepository(db);
    versions = ExamVersionsRepository(db, random: math.Random(9));
    final groups = GroupsRepository(db);
    final groupId = await groups.createGroup(name: '5A');
    await groups.addStudents(groupId, ['Ana', 'Beto', 'Carla']);
    studentIds = [for (final s in await groups.getStudents(groupId)) s.id];
    final exams = ExamsRepository(db);
    examId = await exams.createExam(groupId: groupId, title: 'Parcial');
    final questions = QuestionsRepository(db);
    final ids = <String>[];
    for (var i = 0; i < 4; i++) {
      final opts = [
        for (var j = 0; j < 4; j++) QuestionOption(id: 'o$i$j', text: '$j'),
      ];
      ids.add(
        await questions.create(
          QuestionDraft(
            type: QuestionType.multipleChoice,
            stem: 'Q$i',
            options: opts,
            correctOptionIds: {opts[0].id},
          ),
        ),
      );
    }
    await exams.addQuestions(examId, ids);
  });
  tearDown(() => db.close());

  SheetQrPayload qr(String student, ExamVersion v) => SheetQrPayload(
    layoutId: 1,
    examId: examId,
    version: v,
    studentId: student,
  );

  test('a sheet is graded with the key of its own version', () async {
    final plans = await versions.sync(examId);
    final b = plans[1];
    // All correct in version B (its own option order).
    final answers = [for (final k in b.answerKey) k.first];
    final saved = await subs.saveScan(
      qr: qr(studentIds[0], ExamVersion.b),
      answers: [...answers, null, null],
    );
    expect(saved.error, isNull);
    expect(saved.studentName, 'Ana');
    expect(saved.grade, 100);

    final again = await subs.saveScan(
      qr: qr(studentIds[0], ExamVersion.b),
      answers: [answers[0], null, null, null],
    );
    expect(again.replaced, isTrue);
    expect(again.grade, 25);

    final r = (await subs.results(examId))!;
    expect(r.sheets, hasLength(1));
    expect(r.average, 25);
    expect(r.passed, 0);
  });

  test('results: average, passed, hardest and common wrong option', () async {
    final plans = await versions.sync(examId);
    final a = plans[0];
    final key = [for (final k in a.answerKey) k.first];
    // Ana all right, Beto 3 of 4, Carla 1 of 4 (picks option 2 when wrong).
    await subs.saveScan(qr: qr(studentIds[0], ExamVersion.a), answers: key);
    await subs.saveScan(
      qr: qr(studentIds[1], ExamVersion.a),
      answers: [key[0], key[1], key[2], 2],
    );
    await subs.saveScan(
      qr: qr(studentIds[2], ExamVersion.a),
      answers: [key[0], 2, 2, 2],
    );
    final r = (await subs.results(examId))!;
    expect([for (final s in r.sheets) s.grade], [100, 75, 25]);
    expect(r.average, 66.7);
    expect(r.passed, 2);
    expect(r.hardest!.number, 4);
    expect(r.questions[3].correctShare, closeTo(1 / 3, 1e-9));
    expect(r.questions[3].commonWrongOption, 2);
    expect(r.histogram, [1, 0, 1, 0, 1]);
  });

  test('blank extra sheet has no student; unknown exam is rejected', () async {
    await versions.sync(examId);
    final saved = await subs.saveScan(
      qr: qr('extra-2', ExamVersion.c),
      answers: const [0, 0, 0, 0],
    );
    expect(saved.studentName, isNull);
    expect(
      (await subs.saveScan(
        qr: SheetQrPayload(
          layoutId: 1,
          examId: 'nope',
          version: ExamVersion.a,
          studentId: 's',
        ),
        answers: const [],
      )).error,
      SaveScanError.examNotFound,
    );
  });

  test('scanned counts: students with a sheet, not blank extras', () async {
    await versions.sync(examId);
    expect(await subs.watchScannedCounts().first, isEmpty);
    await subs.saveScan(qr: qr(studentIds[0], ExamVersion.a), answers: [0]);
    // Scanning the same student again does not count twice.
    await subs.saveScan(qr: qr(studentIds[0], ExamVersion.a), answers: [1]);
    await subs.saveScan(qr: qr(studentIds[1], ExamVersion.b), answers: [0]);
    await subs.saveScan(qr: qr('extra-1', ExamVersion.c), answers: [0]);
    expect(await subs.watchScannedCounts().first, {examId: 2});
  });

  test('restart: sheets and grades go, the exam is ready again', () async {
    await versions.sync(examId);
    await subs.saveScan(qr: qr(studentIds[0], ExamVersion.a), answers: [0]);
    await subs.saveScan(qr: qr(studentIds[1], ExamVersion.b), answers: [1]);
    expect(await subs.hasSubmissions(examId), isTrue);

    await subs.restartExam(examId);

    expect(await subs.hasSubmissions(examId), isFalse);
    expect((await subs.results(examId))!.sheets, isEmpty);
    expect(await subs.watchScannedCounts().first, isEmpty);
    final exam = await ExamsRepository(db).getExam(examId);
    expect(exam!.status, ExamStatus.ready);
    // The same student can be scanned again as new.
    final again = await subs.saveScan(
      qr: qr(studentIds[0], ExamVersion.a),
      answers: [0],
    );
    expect(again.replaced, isFalse);
  });

  test('not printed: no stored versions', () async {
    final saved = await subs.saveScan(
      qr: qr(studentIds[0], ExamVersion.a),
      answers: const [0],
    );
    expect(saved.error, SaveScanError.versionNotPrinted);
  });

  test('voiding a question recomputes grades; highest and lowest', () async {
    final plans = await versions.sync(examId);
    final key = [for (final k in plans[0].answerKey) k.first];
    await subs.saveScan(
      qr: qr(studentIds[0], ExamVersion.a),
      answers: [key[0], key[1], key[2], (key[3] + 1) % 4],
    );
    await subs.saveScan(
      qr: qr(studentIds[1], ExamVersion.a),
      answers: [key[0], null, null, null],
    );
    var r = (await subs.results(examId))!;
    expect((r.highest, r.lowest), (75.0, 25.0));

    // Question 4 was badly written: void it.
    final items = await ExamsRepository(db).getItems(examId);
    await ExamsRepository(db).setVoided(items[3].examQuestion.id, true);
    r = (await subs.results(examId))!;
    expect([for (final s in r.sheets) s.grade], [100, 33.33]);
    expect(r.questions[3].question.voided, isTrue);
    expect(r.hardest!.number, isNot(4));
  });

  test(
    'export: the Excel opens with the expected columns; PDF builds',
    () async {
      final plans = await versions.sync(examId);
      final key = [for (final k in plans[0].answerKey) k.first];
      await subs.saveScan(qr: qr(studentIds[0], ExamVersion.a), answers: key);
      final r = (await subs.results(examId))!;
      final export = ResultsExport(lookupAppLocalizations(const Locale('es')));

      final rows = XlsxReader().read(export.xlsx(r));
      expect(rows.first.take(7), [
        'N.º', 'Estudiante', 'Versión', 'Puntos', 'De', 'Nota', 'Aprobó', //
      ]);
      expect(rows.first.skip(7), ['P1', 'P2', 'P3', 'P4']);
      expect(rows[1].take(7), ['1', 'Ana', 'A', '4', '4', '100', 'Sí']);

      final font = pw.Font.ttf(
        ByteData.sublistView(
          File('assets/fonts/NotoSans-Variable.ttf').readAsBytesSync(),
        ),
      );
      final pdf = await export.pdf(r, font);
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    },
  );

  test(
    'extra sheet assigned to a student; already scanned is detected',
    () async {
      await versions.sync(examId);
      expect(await subs.alreadyScanned(qr('extra-1', ExamVersion.b)), isNull);
      expect(
        [for (final st in await subs.studentsToAssign(examId)) st.name],
        ['Ana', 'Beto', 'Carla'],
      );
      final saved = await subs.saveScan(
        qr: qr('extra-1', ExamVersion.b),
        answers: const [0, 0, 0, 0],
        assignTo: studentIds[1],
      );
      expect(saved.studentName, 'Beto');
      final before = await subs.alreadyScanned(qr('extra-1', ExamVersion.b));
      expect(before?.studentName, 'Beto');
      // Beto already has a sheet: he goes last.
      expect(
        [for (final st in await subs.studentsToAssign(examId)) st.name],
        ['Ana', 'Carla', 'Beto'],
      );
      final r = (await subs.results(examId))!;
      expect(r.sheets.single.studentName, 'Beto');
    },
  );

  test('live traces: semaphore events per student', () async {
    final session = await db
        .into(db.liveSessions)
        .insertReturning(
          LiveSessionsCompanion.insert(examId: examId, durationSeconds: 600),
        );
    final t0 = DateTime(2026, 11, 17, 8);
    for (final (kind, min) in [
      ('approved', 0),
      ('hidden', 5),
      ('hidden', 9),
      ('blur', 10),
      ('submitted', 20),
    ]) {
      await db
          .into(db.integrityEvents)
          .insert(
            IntegrityEventsCompanion.insert(
              sessionId: session.id,
              studentId: Value(studentIds[0]),
              kind: kind,
              at: Value(t0.add(Duration(minutes: min))),
            ),
          );
    }
    final t = (await subs.liveTraces(examId))[studentIds[0]]!;
    expect(t.leftApp, 2);
    expect(t.leftMoment, 1);
    expect(t.duration, const Duration(minutes: 20));
  });

  test('two sheets (51–100 questions) fill one submission', () async {
    // 60 questions: the second sheet (layout 5) holds 51–60.
    final questions = QuestionsRepository(db);
    final more = <String>[];
    for (var i = 0; i < 56; i++) {
      final opts = [
        for (var j = 0; j < 4; j++) QuestionOption(id: 'x$i$j', text: '$j'),
      ];
      more.add(
        await questions.create(
          QuestionDraft(
            type: QuestionType.multipleChoice,
            stem: 'X$i',
            options: opts,
            correctOptionIds: {opts[0].id},
          ),
        ),
      );
    }
    await ExamsRepository(db).addQuestions(examId, more);
    final plans = await versions.sync(examId);
    final key = [for (final k in plans[0].answerKey) k.first];
    expect(key, hasLength(60));
    SheetQrPayload sheet(int layout) => SheetQrPayload(
      layoutId: layout,
      examId: examId,
      version: ExamVersion.a,
      studentId: studentIds[0],
    );

    var saved = await subs.saveScan(qr: sheet(2), answers: key.sublist(0, 50));
    expect(saved.grade, closeTo(83.33, 0.01));
    expect(
      await subs.alreadyScanned(sheet(5)),
      isNull,
      reason: '2nd sheet new',
    );

    saved = await subs.saveScan(
      qr: sheet(5),
      answers: [...key.sublist(50), ...List.filled(40, null)],
    );
    expect(saved.replaced, isFalse);
    expect(saved.grade, 100);
    expect(await subs.alreadyScanned(sheet(5)), isNotNull);
  });
}
