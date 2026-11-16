import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/exams/domain/exam_enums.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:examen_app/features/subscription/domain/entitlements.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ExamsRepository exams;
  late QuestionsRepository questions;
  late String groupId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    exams = ExamsRepository(db);
    questions = QuestionsRepository(db);
    groupId = await GroupsRepository(db).createGroup(name: '4to B');
  });
  tearDown(() => db.close());

  var n = 0;
  Future<String> question(String stem, {double points = 1}) {
    final a = QuestionOption(id: 'a${n++}', text: 'Sí');
    final b = QuestionOption(id: 'b${n++}', text: 'No');
    return questions.create(
      QuestionDraft(
        type: QuestionType.multipleChoice,
        stem: stem,
        options: [a, b],
        correctOptionIds: {a.id},
        defaultPoints: points,
      ),
    );
  }

  Future<List<(int, String, double)>> items(String examId) async => [
    for (final i in await exams.getItems(examId))
      (i.examQuestion.sortOrder, i.question.stem, i.examQuestion.points),
  ];

  test('total points: sum of question points, list summary', () async {
    final id = await exams.createExam(groupId: groupId, title: ' Parcial 1 ');
    final q1 = await question('Q1', points: 2);
    final q2 = await question('Q2', points: 1.5);
    final q3 = await question('Q3');
    expect(await exams.addQuestions(id, [q1, q2, q3]), 3);

    expect(await items(id), [(1, 'Q1', 2.0), (2, 'Q2', 1.5), (3, 'Q3', 1.0)]);
    final summary = (await exams.watchExams().first).single;
    expect(summary.exam.title, 'Parcial 1');
    expect(summary.groupName, '4to B');
    expect(summary.questionCount, 3);
    expect(summary.totalPoints, 4.5);
    expect(summary.exam.status, ExamStatus.draft);
    expect(summary.exam.mode, ExamMode.printed);

    final eq3 = (await exams.getItems(id)).last.examQuestion;
    await exams.setPoints(eq3.id, 0.1);
    final e2 = (await exams.getItems(id))[1].examQuestion;
    await exams.setPoints(e2.id, 0.2);
    expect((await exams.watchExams().first).single.totalPoints, 2.3);
  });

  test('adding a question twice is skipped; removing renumbers', () async {
    final id = await exams.createExam(groupId: groupId, title: 'E');
    final q1 = await question('Q1');
    final q2 = await question('Q2');
    final q3 = await question('Q3');
    await exams.addQuestions(id, [q1, q2]);
    expect(await exams.addQuestions(id, [q2, q3, q3]), 1);
    expect((await items(id)).map((i) => i.$2), ['Q1', 'Q2', 'Q3']);

    await exams.removeItem((await exams.getItems(id)).first.examQuestion.id);
    expect(await items(id), [(1, 'Q2', 1.0), (2, 'Q3', 1.0)]);
    expect(await questions.getQuestion(q1), isNotNull, reason: 'bank keeps it');
  });

  test('reorder', () async {
    final id = await exams.createExam(groupId: groupId, title: 'E');
    await exams.addQuestions(id, [
      await question('A'),
      await question('B'),
      await question('C'),
    ]);
    final eqs = [for (final i in await exams.getItems(id)) i.examQuestion.id];
    await exams.reorder(id, [eqs[2], eqs[0], eqs[1]]);
    expect((await items(id)).map((i) => '${i.$1}${i.$2}'), ['1C', '2A', '3B']);
  });

  test('editing a question shared by two exams updates both', () async {
    final shared = await question('Antes');
    final e1 = await exams.createExam(groupId: groupId, title: 'E1');
    final e2 = await exams.createExam(groupId: groupId, title: 'E2');
    await exams.addQuestions(e1, [shared]);
    await exams.addQuestions(e2, [shared]);

    final draft = QuestionsRepository.toDraft(
      (await questions.getQuestion(shared))!,
    );
    await questions.update(shared, draft.copyWith(stem: 'Después'));

    expect((await items(e1)).single.$2, 'Después');
    expect((await items(e2)).single.$2, 'Después');
  });

  test('a deleted bank question no longer counts in exams', () async {
    final id = await exams.createExam(groupId: groupId, title: 'E');
    final q = await question('Q');
    await exams.addQuestions(id, [q]);
    await questions.delete(q);
    // The placement stays (sync), but adding it again is not possible.
    expect(await exams.addQuestions(id, [await question('Otra')]), 1);
  });

  test('delete exam soft-deletes it and its placements', () async {
    final id = await exams.createExam(groupId: groupId, title: 'E');
    await exams.addQuestions(id, [await question('Q')]);
    await exams.deleteExam(id);
    expect(await exams.getExam(id), isNull);
    expect(await exams.watchExams().first, isEmpty);
    final raw = await db.select(db.examQuestions).get();
    expect(raw.single.deletedAt, isNotNull);
  });

  test('free plan: active exam limit via entitlements', () async {
    const free = Entitlements.free;
    for (var i = 0; i < 3; i++) {
      expect(
        free.canCreateExam(activeExams: await exams.countActiveExams()),
        isTrue,
      );
      await exams.createExam(groupId: groupId, title: 'E$i');
    }
    expect(
      free.canCreateExam(activeExams: await exams.countActiveExams()),
      isFalse,
    );

    // Graded exams stop counting.
    final first = (await exams.watchExams().first).last.exam.id;
    await exams.setStatus(first, ExamStatus.graded);
    expect(
      free.canCreateExam(activeExams: await exams.countActiveExams()),
      isTrue,
    );
    expect(Entitlements.premium.canCreateExam(activeExams: 999), isTrue);
  });

  test('ExamScoring', () {
    expect(ExamScoring.totalPoints([0.1, 0.2]), 0.3);
    expect(ExamScoring.totalPoints([]), 0);
    expect(ExamScoring.format(2), '2');
    expect(ExamScoring.format(1.5), '1.5');
  });
}
