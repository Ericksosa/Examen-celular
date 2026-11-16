import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final layout = AnswerSheetLayout.standard();

  test('has 20 questions x 4 options and one marker per corner', () {
    expect(layout.bubbles, hasLength(80));
    expect(layout.markers.map((m) => m.arucoId), [0, 1, 2, 3]);
    for (var q = 0; q < 20; q++) {
      for (var o = 0; o < 4; o++) {
        final b = layout.bubble(q, o);
        expect((b.question, b.option), (q, o));
      }
    }
  });

  test('everything printed stays inside the printable area', () {
    final area = layout.printableArea;
    final rects = [
      ...layout.markers.map((m) => m.rect),
      layout.qrRect,
      layout.titleRect,
      layout.nameRect,
      layout.instructionsRect,
      ...layout.bubbles.map((b) => b.bounds),
    ];
    for (final r in rects) {
      expect(area.containsRect(r), isTrue, reason: '$r outside $area');
    }
  });

  test('regions do not overlap and bubbles keep a 3 mm clearance', () {
    final blocks = [
      ...layout.markers.map((m) => m.rect),
      layout.qrRect,
      layout.titleRect,
      layout.nameRect,
      layout.instructionsRect,
    ];
    for (var i = 0; i < blocks.length; i++) {
      for (var j = i + 1; j < blocks.length; j++) {
        expect(
          blocks[i].overlaps(blocks[j]),
          isFalse,
          reason: '${blocks[i]} overlaps ${blocks[j]}',
        );
      }
    }
    final bubbles = layout.bubbles.map((b) => b.bounds.inflate(1.5)).toList();
    for (var i = 0; i < bubbles.length; i++) {
      for (final block in blocks) {
        expect(bubbles[i].overlaps(block), isFalse);
      }
      for (var j = i + 1; j < bubbles.length; j++) {
        expect(bubbles[i].overlaps(bubbles[j]), isFalse);
      }
    }
  });

  test('markers sit in their named corners', () {
    final c = layout.page.center;
    for (final m in layout.markers) {
      final p = m.rect.center;
      final left = p.x < c.x, top = p.y < c.y;
      final expected = switch ((top, left)) {
        (true, true) => SheetCorner.topLeft,
        (true, false) => SheetCorner.topRight,
        (false, false) => SheetCorner.bottomRight,
        (false, true) => SheetCorner.bottomLeft,
      };
      expect(m.corner, expected);
    }
  });
}
