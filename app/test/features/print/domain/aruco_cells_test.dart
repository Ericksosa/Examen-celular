import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

void main() {
  test('hard-coded marker cells match OpenCV DICT_4X4_50', () {
    for (final m in AnswerSheetLayout.standard().markers) {
      // 6x6 px image: one px per cell, 1-cell black border.
      final img = cv.arucoGenerateImageMarker(
        cv.PredefinedDictionaryType.DICT_4X4_50,
        m.arucoId,
        6,
        1,
      );
      for (var r = 0; r < 4; r++) {
        for (var c = 0; c < 4; c++) {
          final black = img.at<int>(r + 1, c + 1) == 0;
          expect(
            m.dataCells[r][c] == '1',
            black,
            reason: 'marker ${m.arucoId} cell ($r, $c)',
          );
        }
      }
      img.dispose();
    }
  });
}
