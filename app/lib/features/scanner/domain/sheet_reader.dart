import 'dart:math' as math;
import 'dart:typed_data';

import 'package:opencv_dart/opencv_dart.dart' as cv;

import '../../print/domain/answer_sheet_layout.dart';
import '../../print/domain/sheet_qr_payload.dart';
import 'bubble_classifier.dart';
import 'sheet_read_result.dart';

/// Reads an answer sheet from a still image. Independent of the camera, so
/// it runs on fixture images in tests and inside an isolate in the app.
///
/// Pipeline: ArUco corner markers → homography to a canonical sheet image at
/// [pxPerMm] → illumination flattening → QR decode in its known region →
/// bubble darkness → [BubbleClassifier].
class SheetReader {
  /// [layout] forces one layout; by default the QR says which one it is
  /// (letter is tried first, then A4).
  SheetReader({
    AnswerSheetLayout? layout,
    this.classifier = const BubbleClassifier(),
  }) : _fixed = layout,
       _current = layout ?? AnswerSheetLayout.standard();

  final AnswerSheetLayout? _fixed;

  /// Layout used by the current step of the read.
  AnswerSheetLayout _current;
  AnswerSheetLayout get layout => _current;
  final BubbleClassifier classifier;

  /// Resolution of the canonical (warped) sheet.
  static const double pxPerMm = 6;

  /// Longest side used for marker detection; larger photos are downscaled.
  static const int detectMaxSide = 1600;

  /// Fraction of the bubble radius measured for darkness: keeps the printed
  /// ring out of the measurement.
  static const double innerRadiusRatio = 0.62;

  /// Local search (mm) around each bubble to absorb wrinkles and small
  /// misalignments.
  static const double searchMm = 1.0;

  int get _sheetW => (layout.widthMm * pxPerMm).round();
  int get _sheetH => (layout.heightMm * pxPerMm).round();

  /// Reads an encoded image (JPEG/PNG...).
  SheetReadResult readEncoded(Uint8List bytes, {bool debugImage = false}) {
    final sw = Stopwatch()..start();
    final gray = cv.imdecode(bytes, cv.IMREAD_GRAYSCALE);
    try {
      if (gray.isEmpty) {
        return SheetReadResult(
          status: SheetReadStatus.invalidImage,
          markersFound: const [],
          elapsed: sw.elapsed,
        );
      }
      return readGray(gray, debugImage: debugImage, stopwatch: sw);
    } finally {
      gray.dispose();
    }
  }

  /// Reads an 8-bit single-channel image.
  SheetReadResult readGray(
    cv.Mat gray, {
    bool debugImage = false,
    Stopwatch? stopwatch,
  }) {
    final sw = stopwatch ?? (Stopwatch()..start());
    final markers = detectMarkers(gray);
    final found = markers.keys.toList()..sort();
    if (markers.length < 3) {
      return SheetReadResult(
        status: SheetReadStatus.sheetNotFound,
        markersFound: found,
        elapsed: sw.elapsed,
      );
    }

    // One base layout per paper size: same markers and QR place, so the
    // QR can be read before knowing the layout.
    final bases = _fixed != null
        ? [_fixed]
        : [
            for (final paper in SheetPaper.values)
              AnswerSheetLayout.all.firstWhere((l) => l.paper == paper),
          ];
    late cv.Mat warped;
    late cv.Mat norm;
    String? qrText;
    SheetQrPayload? qr;
    for (final (i, base) in bases.indexed) {
      _current = base;
      warped = _warp(gray, markers);
      norm = _flattenIllumination(warped);
      qrText = _decodeQr(warped, norm);
      final payload = qrText == null ? null : SheetQrPayload.tryDecode(qrText);
      final target = payload == null
          ? null
          : (_fixed ?? AnswerSheetLayout.byId(payload.layoutId));
      if (target != null &&
          target.paper == base.paper &&
          target.layoutId == payload!.layoutId) {
        _current = target;
        qr = payload;
        break;
      }
      if (i < bases.length - 1) {
        warped.dispose();
        norm.dispose();
      }
    }
    if (qr == null) {
      // No readable QR: read with the first base so the teacher still sees
      // the marks (the scanner asks for the sheet again).
      if (bases.length > 1) {
        warped.dispose();
        norm.dispose();
        _current = bases.first;
        warped = _warp(gray, markers);
        norm = _flattenIllumination(warped);
      }
    }
    try {
      final fills = _measureFills(norm);
      final answers = classifier.classify(fills);

      Uint8List? png;
      if (debugImage) {
        png = cv.imencode('.png', warped).$2;
      }
      // Small JPEG of the straightened sheet: kept with the grade (audit)
      // and shown in Revisión. Half the reading resolution is enough.
      final small = cv.resize(warped, (_sheetW ~/ 2, _sheetH ~/ 2));
      final jpeg = cv
          .imencode(
            '.jpg',
            small,
            params: cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, 70]),
          )
          .$2;
      small.dispose();
      return SheetReadResult(
        status: SheetReadStatus.ok,
        markersFound: found,
        qr: qr,
        qrText: qrText,
        answers: answers,
        elapsed: sw.elapsed,
        debugWarpedPng: png,
        sheetJpeg: jpeg,
      );
    } finally {
      warped.dispose();
      norm.dispose();
    }
  }

  /// Detects the corner markers; returns id → 4 corners (marker TL, TR, BR,
  /// BL as printed) in [gray] pixel coordinates. Cheap enough for live
  /// preview frames.
  Map<int, List<(double, double)>> detectMarkers(cv.Mat gray) {
    final longest = math.max(gray.rows, gray.cols);
    final scale = longest > detectMaxSide ? detectMaxSide / longest : 1.0;
    final small = scale < 1
        ? cv.resize(gray, (
            (gray.cols * scale).round(),
            (gray.rows * scale).round(),
          ), interpolation: cv.INTER_AREA)
        : gray;
    final params = cv.ArucoDetectorParameters.empty()
      ..cornerRefinementMethod = 1; // CORNER_REFINE_SUBPIX
    final dictionary = cv.ArucoDictionary.predefined(
      cv.PredefinedDictionaryType.DICT_4X4_50,
    );
    final detector = cv.ArucoDetector.create(dictionary, params);
    try {
      final (corners, ids, rejected) = detector.detectMarkers(small);
      final result = <int, List<(double, double)>>{};
      final idList = ids.toList();
      for (var i = 0; i < idList.length; i++) {
        final id = idList[i];
        if (id < 0 || id >= layout.markers.length || result.containsKey(id)) {
          continue;
        }
        result[id] = [for (final p in corners[i]) (p.x / scale, p.y / scale)];
      }
      corners.dispose();
      ids.dispose();
      rejected.dispose();
      return result;
    } finally {
      detector.dispose();
      params.dispose();
      dictionary.dispose();
      if (!identical(small, gray)) small.dispose();
    }
  }

  cv.Mat _warp(cv.Mat gray, Map<int, List<(double, double)>> markers) {
    final src = <double>[];
    final dst = <double>[];
    for (final MapEntry(key: id, value: pts) in markers.entries) {
      final r = layout.markers[id].rect;
      final page = [
        (r.left, r.top),
        (r.right, r.top),
        (r.right, r.bottom),
        (r.left, r.bottom),
      ];
      for (var k = 0; k < 4; k++) {
        src.addAll([pts[k].$1, pts[k].$2]);
        dst.addAll([page[k].$1 * pxPerMm, page[k].$2 * pxPerMm]);
      }
    }
    final n = src.length ~/ 2;
    final srcMat = cv.Mat.fromList(n, 1, cv.MatType.CV_32FC2, src);
    final dstMat = cv.Mat.fromList(n, 1, cv.MatType.CV_32FC2, dst);
    final h = cv.findHomography(srcMat, dstMat);
    try {
      return cv.warpPerspective(gray, h, (
        _sheetW,
        _sheetH,
      ), borderMode: cv.BORDER_REPLICATE);
    } finally {
      srcMat.dispose();
      dstMat.dispose();
      h.dispose();
    }
  }

  /// Divides by an estimate of the blank paper (ink removed by a max filter,
  /// then blurred) so shadows and light gradients disappear: paper ≈ 255.
  cv.Mat _flattenIllumination(cv.Mat warped) {
    final kSize = (pxPerMm * 4).round() | 1; // wider than a filled bubble
    final kernel = cv.getStructuringElement(cv.MORPH_RECT, (kSize, kSize));
    final paper = cv.dilate(warped, kernel);
    final smooth = cv.gaussianBlur(paper, (kSize * 2 + 1, kSize * 2 + 1), 0);
    final norm = cv.divide(warped, smooth, scale: 255);
    kernel.dispose();
    paper.dispose();
    smooth.dispose();
    return norm;
  }

  /// Tries progressively more expensive variants of the QR region; most
  /// sheets decode on the first one.
  String? _decodeQr(cv.Mat warped, cv.Mat norm) {
    // Tight crop: wider margins would pull in the neighbouring ArUco marker,
    // whose squares confuse the QR finder-pattern search.
    final r = layout.qrRect.inflate(2.5);
    final x0 = (r.left * pxPerMm).round().clamp(0, _sheetW - 1);
    final y0 = (r.top * pxPerMm).round().clamp(0, _sheetH - 1);
    final x1 = (r.right * pxPerMm).round().clamp(x0 + 1, _sheetW);
    final y1 = (r.bottom * pxPerMm).round().clamp(y0 + 1, _sheetH);
    final rect = cv.Rect(x0, y0, x1 - x0, y1 - y0);
    final detector = cv.QRCodeDetector.empty();
    final owned = <cv.Mat>[];
    cv.Mat keep(cv.Mat m) {
      owned.add(m);
      return m;
    }

    // White quiet zone so the code never touches the crop border.
    cv.Mat pad(cv.Mat m) => keep(
      cv.copyMakeBorder(
        m,
        24,
        24,
        24,
        24,
        cv.BORDER_CONSTANT,
        value: cv.Scalar.all(255),
      ),
    );
    cv.Mat up(cv.Mat m) =>
        keep(cv.resize(m, (0, 0), fx: 2, fy: 2, interpolation: cv.INTER_CUBIC));

    try {
      final plain = pad(keep(warped.region(rect)));
      final flat = pad(keep(norm.region(rect)));
      final variants = <cv.Mat Function()>[
        () => plain,
        () => up(flat),
        () => keep(
          cv.threshold(up(flat), 0, 255, cv.THRESH_BINARY | cv.THRESH_OTSU).$2,
        ),
      ];
      for (final variant in variants) {
        final img = variant();
        final (text, points, straight) = detector.detectAndDecode(img);
        points.dispose();
        straight.dispose();
        if (text.isNotEmpty) return text;
      }
      // Crumpled paper: curved-surface decoder.
      final (text, points, straight) = detector.detectAndDecodeCurved(up(flat));
      points.dispose();
      straight.dispose();
      if (text.isNotEmpty) return text;
      return null;
    } finally {
      detector.dispose();
      for (final m in owned) {
        m.dispose();
      }
    }
  }

  /// Darkness (0–1) of each bubble's interior, per question.
  List<List<double>> _measureFills(cv.Mat norm) {
    final data = norm.data;
    final w = norm.cols;
    final h = norm.rows;
    final search = (searchMm * pxPerMm).round();

    double meanDark(List<(int, int)> offsets, int cx, int cy) {
      var sum = 0;
      var n = 0;
      for (final (dx, dy) in offsets) {
        final x = cx + dx, y = cy + dy;
        if (x < 0 || y < 0 || x >= w || y >= h) continue;
        sum += 255 - data[y * w + x];
        n++;
      }
      return n == 0 ? 0 : sum / (255 * n);
    }

    final radiusPx = layout.bubbles.first.radius * pxPerMm;
    final inner = _disk(radiusPx * innerRadiusRatio);
    final ring = _annulus(radiusPx * 0.85, radiusPx * 1.15);

    final fills = List.generate(
      layout.questionCount,
      (_) => List<double>.filled(layout.optionCount, 0),
    );
    for (final b in layout.bubbles) {
      final cx0 = (b.center.x * pxPerMm).round();
      final cy0 = (b.center.y * pxPerMm).round();
      // Align on the printed ring: it is always there, filled or not.
      var best = -1.0;
      var bx = cx0, by = cy0;
      for (var dy = -search; dy <= search; dy++) {
        for (var dx = -search; dx <= search; dx++) {
          final score = meanDark(ring, cx0 + dx, cy0 + dy);
          if (score > best) {
            best = score;
            bx = cx0 + dx;
            by = cy0 + dy;
          }
        }
      }
      fills[b.question][b.option] = meanDark(inner, bx, by);
    }
    return fills;
  }

  static List<(int, int)> _disk(double r) => [
    for (var y = -r.ceil(); y <= r.ceil(); y++)
      for (var x = -r.ceil(); x <= r.ceil(); x++)
        if (x * x + y * y <= r * r) (x, y),
  ];

  static List<(int, int)> _annulus(double r0, double r1) => [
    for (var y = -r1.ceil(); y <= r1.ceil(); y++)
      for (var x = -r1.ceil(); x <= r1.ceil(); x++)
        if (x * x + y * y <= r1 * r1 && x * x + y * y >= r0 * r0) (x, y),
  ];
}
