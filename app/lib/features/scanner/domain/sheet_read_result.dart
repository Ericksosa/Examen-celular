import 'dart:typed_data';

import '../../print/domain/sheet_qr_payload.dart';
import 'bubble_classifier.dart';

enum SheetReadStatus {
  ok,

  /// Fewer than 3 corner markers found: the sheet is not (fully) in view.
  sheetNotFound,

  /// The image bytes could not be decoded.
  invalidImage,
}

/// Everything the reader extracted from one photo. Plain Dart, so it can be
/// returned from an isolate.
class SheetReadResult {
  const SheetReadResult({
    required this.status,
    required this.markersFound,
    required this.elapsed,
    this.qr,
    this.qrText,
    this.answers = const [],
    this.debugWarpedPng,
    this.sheetJpeg,
  });

  final SheetReadStatus status;

  /// Ids of the corner markers detected (0–3).
  final List<int> markersFound;

  /// Decoded and validated QR; null if unreadable or invalid.
  final SheetQrPayload? qr;

  /// Raw QR text, if any was decoded (useful when it fails validation).
  final String? qrText;

  /// One reading per question, in order. Empty unless [status] is ok.
  final List<QuestionReading> answers;
  final Duration elapsed;

  /// Perspective-corrected sheet (PNG), only when requested for debugging.
  final Uint8List? debugWarpedPng;

  /// The straightened sheet as a small JPEG (3 px/mm), for audit and for
  /// Revisión. Same proportions as the page.
  final Uint8List? sheetJpeg;

  bool get isOk => status == SheetReadStatus.ok;

  int get doubtfulCount => answers.where((a) => a.isDoubtful).length;
}
