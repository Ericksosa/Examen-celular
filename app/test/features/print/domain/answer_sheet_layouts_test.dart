import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the smallest layout that fits, on the chosen paper', () {
    int? id(int q, int o, [SheetPaper p = SheetPaper.letter]) =>
        AnswerSheetLayout.forExam(
          questions: q,
          maxOptions: o,
          paper: p,
        )?.layoutId;
    expect(id(20, 4), 1);
    expect(id(21, 4), 2);
    expect(id(10, 5), 2);
    expect(id(50, 5), 2);
    expect(id(20, 4, SheetPaper.a4), 3);
    expect(id(40, 3, SheetPaper.a4), 4);
    expect(id(51, 4), isNull);
    expect(id(10, 6), isNull);
    expect(AnswerSheetLayout.maxQuestions, 100);
    List<int>? sheets(int q, int o, [SheetPaper p = SheetPaper.letter]) => [
      for (final l
          in AnswerSheetLayout.sheetsForExam(
                questions: q,
                maxOptions: o,
                paper: p,
              ) ??
              const <AnswerSheetLayout>[])
        l.layoutId,
    ];
    expect(sheets(30, 4), [2]);
    expect(sheets(80, 4), [2, 5]);
    expect(sheets(100, 5, SheetPaper.a4), [4, 6]);
    expect(sheets(101, 4), isEmpty);
    expect(AnswerSheetLayout.byId(5)!.firstQuestion, 50);
  });

  test('every layout keeps bubbles inside the page and apart', () {
    for (final l in AnswerSheetLayout.all) {
      expect(l.bubbles, hasLength(l.questionCount * l.optionCount));
      for (final b in l.bubbles) {
        expect(l.printableArea.containsRect(b.bounds), isTrue);
        expect(b.center.y, greaterThan(l.instructionsRect.bottom));
      }
      // Same markers and QR place as layout 1 relative to the page corners.
      expect(l.qrRect.right, closeTo(l.widthMm - 12 - 14 - 6, 1e-9));
    }
  });
}
