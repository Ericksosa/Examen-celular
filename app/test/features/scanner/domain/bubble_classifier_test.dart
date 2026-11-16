import 'package:examen_app/features/scanner/domain/bubble_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classifier = BubbleClassifier();

  /// A typical pencil sheet: one clear mark per question, empty ≈ 0.05.
  List<List<double>> sheet(Map<int, List<double>> overrides) => [
    for (var q = 0; q < 20; q++)
      overrides[q] ?? [for (var o = 0; o < 4; o++) o == q % 4 ? 0.8 : 0.05],
  ];

  test('reads one clear mark per question', () {
    final r = classifier.classify(sheet({}));
    for (var q = 0; q < 20; q++) {
      expect(r[q].state, QuestionState.answered);
      expect(r[q].selected, q % 4);
      expect(r[q].isDoubtful, isFalse);
      expect(r[q].confidence, greaterThan(0.5));
    }
  });

  test('blank question', () {
    final r = classifier.classify(
      sheet({
        3: [0.04, 0.06, 0.05, 0.07],
      }),
    );
    expect(r[3].state, QuestionState.blank);
    expect(r[3].selected, isNull);
    expect(r[3].isDoubtful, isFalse);
  });

  test('double mark', () {
    final r = classifier.classify(
      sheet({
        5: [0.82, 0.05, 0.76, 0.04],
      }),
    );
    expect(r[5].state, QuestionState.multiple);
    expect(r[5].isDoubtful, isTrue);
  });

  test('half-erased mark next to the real answer is doubtful', () {
    final r = classifier.classify(
      sheet({
        7: [0.33, 0.05, 0.05, 0.8],
      }),
    );
    expect(r[7].state, QuestionState.uncertain);
    expect(r[7].selected, 3);
    expect(r[7].bubbles[0], BubbleState.ambiguous);
  });

  test('only a faint mark is doubtful, best guess pre-selected', () {
    final r = classifier.classify(
      sheet({
        9: [0.05, 0.38, 0.05, 0.05],
      }),
    );
    expect(r[9].state, QuestionState.uncertain);
    expect(r[9].selected, 1);
  });

  test('calibration adapts to a dark photocopy', () {
    // Paper reads ~0.25, marks ~0.95: fixed thresholds would call paper
    // ambiguous.
    final fills = [
      for (var q = 0; q < 20; q++)
        [for (var o = 0; o < 4; o++) o == q % 4 ? 0.95 : 0.25],
    ];
    final r = classifier.classify(fills);
    expect(r.every((q) => q.state == QuestionState.answered), isTrue);
  });

  test('calibration adapts to light pencil', () {
    final fills = [
      for (var q = 0; q < 20; q++)
        [for (var o = 0; o < 4; o++) o == q % 4 ? 0.48 : 0.04],
    ];
    final r = classifier.classify(fills);
    expect(r.every((q) => q.state == QuestionState.answered), isTrue);
  });

  test('an all-blank sheet falls back to fixed thresholds', () {
    final fills = [
      for (var q = 0; q < 20; q++) [0.05, 0.06, 0.04, 0.07],
    ];
    expect(
      classifier.calibrate([for (final q in fills) ...q]),
      isA<FillThresholds>().having((t) => t.filled, 'filled', 0.5),
    );
    final r = classifier.classify(fills);
    expect(r.every((q) => q.state == QuestionState.blank), isTrue);
  });
}
