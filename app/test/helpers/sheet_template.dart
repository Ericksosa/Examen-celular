import 'package:barcode/barcode.dart';
import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// Draws a blank answer sheet of [layout] straight from its geometry
/// (markers, QR, bubble rings), like the PDF prints it. Used to test layouts
/// that have no rendered template yet.
cv.Mat renderTemplate(
  AnswerSheetLayout layout,
  SheetQrPayload qr, {
  double pxPerMm = 8,
}) {
  int px(double mm) => (mm * pxPerMm).round();
  final page = cv.Mat.fromScalar(
    px(layout.heightMm),
    px(layout.widthMm),
    cv.MatType.CV_8UC1,
    cv.Scalar.all(255),
  );
  void box(double l, double t, double w, double h, double value) =>
      cv.rectangle(
        page,
        cv.Rect(px(l), px(t), px(l + w) - px(l), px(t + h) - px(t)),
        cv.Scalar.all(value),
        thickness: -1,
      );

  for (final m in layout.markers) {
    final r = m.rect;
    box(r.left, r.top, r.width, r.height, 0);
    final cell = r.width / 6;
    for (var y = 0; y < 4; y++) {
      for (var x = 0; x < 4; x++) {
        if (m.dataCells[y][x] == '0') {
          box(r.left + (x + 1) * cell, r.top + (y + 1) * cell, cell, cell, 255);
        }
      }
    }
  }

  final q = layout.qrRect;
  for (final e in Barcode.qrCode().make(
    qr.encode(),
    width: q.width * pxPerMm,
    height: q.height * pxPerMm,
  )) {
    if (e is BarcodeBar && e.black) {
      cv.rectangle(
        page,
        cv.Rect(
          px(q.left) + e.left.round(),
          px(q.top) + e.top.round(),
          e.width.ceil(),
          e.height.ceil(),
        ),
        cv.Scalar.all(0),
        thickness: -1,
      );
    }
  }

  for (final b in layout.bubbles) {
    cv.circle(
      page,
      cv.Point(px(b.center.x), px(b.center.y)),
      px(b.radius),
      cv.Scalar.all(110),
      thickness: 2,
      lineType: cv.LINE_AA,
    );
  }
  return page;
}
