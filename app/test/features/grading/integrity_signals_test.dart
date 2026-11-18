import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/grading/domain/exam_results.dart';
import 'package:examen_app/features/grading/domain/integrity_signals.dart';
import 'package:examen_app/features/exams/domain/exam_enums.dart';
import 'package:flutter_test/flutter_test.dart';

GradedSheet _sheet(String name, List<int?> chosen, List<int> key) =>
    GradedSheet(
      submissionId: name,
      studentId: name,
      studentName: name,
      listNumber: 1,
      version: 'A',
      score: 0,
      maxScore: 0,
      grade: 0,
      chosen: {for (var i = 0; i < chosen.length; i++) 'q$i': chosen[i]},
      correct: {
        for (var i = 0; i < chosen.length; i++) 'q$i': chosen[i] == key[i],
      },
    );

void main() {
  final exam = Exam(
    id: 'e',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    teacherId: '',
    groupId: 'g',
    title: 'T',
    instructions: '',
    mode: ExamMode.printed,
    gradeScale: 100,
    status: ExamStatus.ready,
    shuffleQuestions: true,
    shuffleOptions: true,
  );
  const key = [0, 0, 0, 0, 0, 0];

  ExamResults results(List<GradedSheet> sheets) => ExamResults.compute(
    exam: exam,
    groupName: '',
    groupSubject: '',
    studentCount: sheets.length,
    passMark: 70,
    questions: [
      for (var i = 0; i < key.length; i++) ResultQuestion(id: 'q$i', stem: ''),
    ],
    originalOrder: [for (var i = 0; i < key.length; i++) 'q$i'],
    sheets: sheets,
  );

  test('identical wrong answers make a pair; same right answers do not', () {
    final r = results([
      _sheet('Ana', [1, 2, 3, 1, 0, 0], key),
      _sheet('Beto', [1, 2, 3, 2, 0, 0], key),
      _sheet('Carla', [0, 0, 0, 0, 0, 0], key),
      _sheet('Dani', [0, 0, 0, 0, 0, 0], key),
    ]);
    final pairs = IntegritySignals.similarPairs(r);
    expect(pairs, hasLength(1));
    expect(
      {pairs.single.a.studentName, pairs.single.b.studentName},
      {'Ana', 'Beto'},
    );
    expect(pairs.single.sameWrong, 3);
  });

  test('too fast: far below the median time', () {
    final t0 = DateTime(2026, 1, 1, 8);
    LiveTrace trace(int minutes) => LiveTrace(
      approvedAt: t0,
      submittedAt: t0.add(Duration(minutes: minutes)),
    );
    expect(
      IntegritySignals.tooFast({
        'a': trace(30),
        'b': trace(32),
        'c': trace(28),
        'd': trace(5),
      }),
      {'d'},
    );
    expect(IntegritySignals.tooFast({'a': trace(1)}), isEmpty);
  });

  test('split screen counts as leaving the app', () {
    const t = LiveTrace(counts: {'hidden': 1, 'split_screen': 2, 'blur': 3});
    expect(t.leftApp, 3);
    expect(t.leftMoment, 3);
  });
}
