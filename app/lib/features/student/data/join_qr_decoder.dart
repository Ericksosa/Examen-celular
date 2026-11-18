import 'dart:isolate';
import 'dart:typed_data';

import 'package:opencv_dart/opencv_dart.dart' as cv;

/// Reads the session QR of the teacher's screen (native only: OpenCV through
/// dart:ffi). Runs off the UI thread.
abstract final class JoinQrDecoder {
  /// From a preview frame's 8-bit luma plane.
  static Future<String?> fromLuma({
    required Uint8List luma,
    required int width,
    required int height,
    required int bytesPerRow,
  }) => Isolate.run(() {
    final full = cv.Mat.fromList(height, bytesPerRow, cv.MatType.CV_8UC1, luma);
    final gray = full.region(cv.Rect(0, 0, width, height));
    try {
      return _decode(gray);
    } finally {
      gray.dispose();
      full.dispose();
    }
  });

  /// From a captured photo (JPEG/PNG), for cameras without a frame stream.
  static Future<String?> fromPhoto(Uint8List bytes) => Isolate.run(() {
    final gray = cv.imdecode(bytes, cv.IMREAD_GRAYSCALE);
    try {
      return gray.isEmpty ? null : _decode(gray);
    } finally {
      gray.dispose();
    }
  });

  static String? _decode(cv.Mat gray) {
    final detector = cv.QRCodeDetector.empty();
    try {
      final (text, points, straight) = detector.detectAndDecode(gray);
      points.dispose();
      straight.dispose();
      return text.isEmpty ? null : text;
    } finally {
      detector.dispose();
    }
  }
}
