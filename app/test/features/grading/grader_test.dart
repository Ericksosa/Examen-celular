import 'package:examen_app/features/grading/domain/grader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const key = [
    [0],
    [2],
    [1],
    [3],
  ];
  const points = [1.0, 1.0, 2.0, 1.0];

  test('scale 0–100: correct, wrong and unanswered', () {
    final r = Grader.grade(
      key: key,
      points: points,
      answers: [0, 1, 1, null],
      scale: 100,
    );
    expect(r.score, 3);
    expect(r.maxScore, 5);
    expect(r.grade, 60);
    expect(r.correct, [true, false, true, false]);
  });

  test('other scales', () {
    final answers = [0, 2, 1, 3];
    expect(
      Grader.grade(key: key, points: points, answers: answers, scale: 20).grade,
      20,
    );
    expect(
      Grader.grade(
        key: key,
        points: points,
        answers: [0, null, null, null],
        scale: 10,
      ).grade,
      2,
    );
  });

  test('voided question counts for nobody', () {
    final r = Grader.grade(
      key: key,
      points: points,
      answers: [0, 1, 1, 3],
      scale: 100,
      voided: {1},
    );
    expect(r.maxScore, 4);
    expect(r.grade, 100);
    expect(r.correct[1], isNull);
  });

  test('changing the key changes the grade', () {
    final answers = [0, 1, 1, 3];
    final before = Grader.grade(
      key: key,
      points: points,
      answers: answers,
      scale: 100,
    );
    final after = Grader.grade(
      key: const [
        [0],
        [1],
        [1],
        [3],
      ],
      points: points,
      answers: answers,
      scale: 100,
    );
    expect(before.grade, 80);
    expect(after.grade, 100);
  });

  test('two correct options: either one counts', () {
    final r = Grader.grade(
      key: const [
        [0, 2],
      ],
      points: const [1],
      answers: const [2],
      scale: 100,
    );
    expect(r.grade, 100);
  });

  test('all blank and empty exam', () {
    expect(
      Grader.grade(
        key: key,
        points: points,
        answers: const [],
        scale: 100,
      ).grade,
      0,
    );
    expect(
      Grader.grade(
        key: const [],
        points: const [],
        answers: const [],
        scale: 100,
      ).grade,
      0,
    );
  });

  test('pass mark converts between scales', () {
    expect(Grader.passMarkFor(passMark: 70, prefScale: 100, examScale: 20), 14);
  });
}
