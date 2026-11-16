import 'dart:isolate';
import 'dart:typed_data';

import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/sheet_read_result.dart';
import '../domain/sheet_reader.dart';

part 'sheet_scan_service.g.dart';

/// Runs the sheet reader off the UI thread.
class SheetScanService {
  const SheetScanService();

  /// Full read of a captured photo (JPEG/PNG bytes).
  Future<SheetReadResult> readPhoto(Uint8List bytes) =>
      Isolate.run(() => SheetReader().readEncoded(bytes));

  /// Number of corner markers visible in a preview frame, given its 8-bit
  /// luma plane (YUV "Y" plane). Used to auto-capture when the whole sheet is
  /// in view.
  Future<int> countMarkers({
    required Uint8List luma,
    required int width,
    required int height,
    required int bytesPerRow,
  }) => Isolate.run(() {
    final full = cv.Mat.fromList(height, bytesPerRow, cv.MatType.CV_8UC1, luma);
    final gray = full.region(cv.Rect(0, 0, width, height));
    try {
      return SheetReader().detectMarkers(gray).length;
    } finally {
      gray.dispose();
      full.dispose();
    }
  });
}

@Riverpod(keepAlive: true)
SheetScanService sheetScanService(Ref ref) => const SheetScanService();
