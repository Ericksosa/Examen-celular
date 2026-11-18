import 'dart:math' as math;
import 'dart:typed_data';

import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

import 'sheet_template.dart';
import 'sheet_truth.dart';

/// Rendered from the real PDF (see test/fixtures/sheets/README.md).
const String templatePath =
    'test/fixtures/sheets/templates/layout1_demo_B_17.png';

final SheetQrPayload templateQr = SheetQrPayload(
  layoutId: 1,
  examId: 'demo',
  version: ExamVersion.b,
  studentId: '17',
);

class SyntheticSheet {
  SyntheticSheet(this.name, this.jpeg, this.truth);

  final String name;
  final Uint8List jpeg;
  final SheetTruth truth;
}

enum _Ink { pen, pencil, lightPencil }

/// Deterministic generator of filled-in, photographed answer sheets.
///
/// Marks: clean fills, sloppy partial fills, blanks, double marks, half
/// erasures, stray marks outside the bubbles. Photo: perspective, rotation
/// (including upside down), crumple warp, uneven light and shadows,
/// photocopied paper, blur, sensor noise and JPEG compression.
class SyntheticSheetGenerator {
  /// Layout 1 uses the template rendered from the real PDF; other layouts
  /// are drawn from their geometry ([renderTemplate]).
  SyntheticSheetGenerator({int seed = 2026, AnswerSheetLayout? layout})
    : _rnd = math.Random(seed),
      layout = layout ?? AnswerSheetLayout.standard(),
      qr = (layout ?? AnswerSheetLayout.standard()).layoutId == 1
          ? templateQr
          : SheetQrPayload(
              layoutId: layout!.layoutId,
              examId: 'demo',
              version: ExamVersion.c,
              studentId: '23',
            );

  final math.Random _rnd;
  final AnswerSheetLayout layout;

  /// QR printed on the template.
  final SheetQrPayload qr;

  double _r(double a, double b) => a + _rnd.nextDouble() * (b - a);
  bool _p(double p) => _rnd.nextDouble() < p;

  List<SyntheticSheet> generate(int count) {
    final template = layout.layoutId == 1
        ? cv.imread(templatePath, flags: cv.IMREAD_GRAYSCALE)
        : renderTemplate(layout, qr);
    if (template.isEmpty) throw StateError('missing $templatePath');
    final sheets = [for (var i = 0; i < count; i++) _one(template, i)];
    template.dispose();
    return sheets;
  }

  SyntheticSheet _one(cv.Mat template, int index) {
    final pxPerMm = template.cols / layout.widthMm;
    final photocopy = _p(0.25);
    final ink = _Ink.values[_rnd.nextInt(3)];
    final tags = <String>[ink.name, if (photocopy) 'photocopy'];

    // Paper: optionally photocopied before the student writes on it.
    final paper = photocopy ? _photocopy(template) : template.clone();

    final answers = <String>[];
    final erased = <String>[];
    for (var q = 0; q < layout.questionCount; q++) {
      final roll = _rnd.nextDouble();
      final n = layout.optionCount;
      final pick = _rnd.nextInt(n);
      var filled = '';
      var rubbed = '';
      if (roll < 0.66) {
        filled = AnswerSheetLayout.optionLabels[pick];
      } else if (roll < 0.74) {
        // blank
      } else if (roll < 0.82) {
        final other = (pick + 1 + _rnd.nextInt(n - 1)) % n;
        filled = [
          pick,
          other,
        ].map((o) => AnswerSheetLayout.optionLabels[o]).join();
      } else if (roll < 0.95) {
        final other = (pick + 1 + _rnd.nextInt(n - 1)) % n;
        filled = AnswerSheetLayout.optionLabels[pick];
        rubbed = AnswerSheetLayout.optionLabels[other];
      } else {
        rubbed = AnswerSheetLayout.optionLabels[pick];
      }
      for (var o = 0; o < n; o++) {
        final letter = AnswerSheetLayout.optionLabels[o];
        final b = layout.bubble(q, o);
        if (filled.contains(letter)) _drawFill(paper, b, pxPerMm, ink);
        if (rubbed.contains(letter)) _drawErased(paper, b, pxPerMm);
      }
      answers.add(_sorted(filled));
      erased.add(rubbed);
    }
    if (_p(0.3)) {
      _drawStrayMarks(paper, pxPerMm);
      tags.add('stray');
    }

    // Crumpled and flattened again: most wrinkles are mild; a few are severe.
    final crumple = _p(0.5);
    final heavy = crumple && _p(0.3);
    if (crumple) tags.add(heavy ? 'crumpled_heavy' : 'crumpled');
    final warped = crumple ? _crumple(paper, pxPerMm, heavy: heavy) : paper;

    final upsideDown = _p(0.15);
    if (upsideDown) tags.add('180');
    final photo = _photograph(warped, upsideDown, tags);
    if (!identical(warped, paper)) warped.dispose();
    paper.dispose();

    final quality = 55 + _rnd.nextInt(36);
    final (_, jpeg) = cv.imencode(
      '.jpg',
      photo,
      params: cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, quality]),
    );
    photo.dispose();
    final name = 'syn_${index.toString().padLeft(2, '0')}_${tags.join('-')}';
    return SyntheticSheet(
      name,
      jpeg,
      SheetTruth(qr: qr, answers: answers, erased: erased),
    );
  }

  static String _sorted(String s) => (s.split('')..sort()).join();

  cv.Mat _photocopy(cv.Mat src) {
    final out = src.convertTo(cv.MatType.CV_8UC1, alpha: 0.8, beta: _r(25, 45));
    final blurred = cv.gaussianBlur(out, (3, 3), 0.8);
    out.dispose();
    _addNoise(blurred, 6);
    return blurred;
  }

  cv.Point _pt(double x, double y) => cv.Point(x.round(), y.round());

  void _drawFill(cv.Mat img, BubbleSpec b, double s, _Ink ink) {
    final base = switch (ink) {
      _Ink.pen => _r(20, 60),
      _Ink.pencil => _r(70, 115),
      _Ink.lightPencil => _r(110, 145),
    };
    final sloppy = _p(0.15);
    final cx = (b.center.x + _r(-0.35, 0.35)) * s;
    final cy = (b.center.y + _r(-0.35, 0.35)) * s;
    final ax = b.radius * s * (sloppy ? _r(0.75, 0.9) : _r(0.88, 1.08));
    final ay = b.radius * s * (sloppy ? _r(0.75, 0.9) : _r(0.88, 1.08));
    final ox = sloppy ? _r(-0.2, 0.2) * b.radius * s : 0.0;
    final oy = sloppy ? _r(-0.2, 0.2) * b.radius * s : 0.0;
    cv.ellipse(
      img,
      _pt(cx + ox, cy + oy),
      _pt(ax, ay),
      _r(0, 180),
      0,
      360,
      cv.Scalar.all(base),
      thickness: -1,
      lineType: cv.LINE_AA,
    );
    if (ink != _Ink.pen) {
      // Pencil texture: lighter streaks across the fill.
      for (var i = 0; i < 8; i++) {
        final a = _r(0, math.pi);
        final d = _r(-0.8, 0.8) * b.radius * s;
        final px = cx + math.cos(a + math.pi / 2) * d;
        final py = cy + math.sin(a + math.pi / 2) * d;
        final l = b.radius * s * 0.9;
        cv.line(
          img,
          _pt(px - math.cos(a) * l, py - math.sin(a) * l),
          _pt(px + math.cos(a) * l, py + math.sin(a) * l),
          cv.Scalar.all(base + _r(20, 45)),
          thickness: 1,
          lineType: cv.LINE_AA,
        );
      }
    }
  }

  void _drawErased(cv.Mat img, BubbleSpec b, double s) {
    final cx = b.center.x * s, cy = b.center.y * s;
    final r = b.radius * s;
    cv.ellipse(
      img,
      _pt(cx + _r(-1, 1), cy + _r(-1, 1)),
      _pt(r * _r(0.8, 1.05), r * _r(0.8, 1.05)),
      _r(0, 180),
      0,
      360,
      cv.Scalar.all(_r(200, 228)),
      thickness: -1,
      lineType: cv.LINE_AA,
    );
    for (var i = 0; i < 4; i++) {
      cv.line(
        img,
        _pt(cx + _r(-r, r), cy + _r(-r, r)),
        _pt(cx + _r(-r, r), cy + _r(-r, r)),
        cv.Scalar.all(_r(165, 205)),
        thickness: 2,
        lineType: cv.LINE_AA,
      );
    }
  }

  /// Ticks next to question numbers and a doodle in the margin.
  void _drawStrayMarks(cv.Mat img, double s) {
    for (var i = 0; i < 3; i++) {
      final q = _rnd.nextInt(layout.questionCount);
      final c = layout.questionLabelCenters[q];
      final x = (c.x + 6) * s, y = c.y * s;
      cv.line(
        img,
        _pt(x - 4, y),
        _pt(x, y + 5),
        cv.Scalar.all(60),
        thickness: 2,
      );
      cv.line(
        img,
        _pt(x, y + 5),
        _pt(x + 9, y - 8),
        cv.Scalar.all(60),
        thickness: 2,
      );
    }
    final y = (240 + _r(0, 20)) * s;
    cv.line(
      img,
      _pt(40 * s, y),
      _pt(170 * s, y + _r(-10, 10)),
      cv.Scalar.all(80),
      thickness: 3,
    );
  }

  /// Smooth random displacement plus fold shading. Mild: up to ~0.5 mm,
  /// long waves. Heavy: up to ~1.6 mm with shorter waves.
  cv.Mat _crumple(cv.Mat src, double s, {required bool heavy}) {
    final w = src.cols, h = src.rows;
    const sw = 85, sh = 110; // coarse grid, upsampled
    final amp = (heavy ? _r(0.3, 0.8) : _r(0.1, 0.25)) * s;
    final waves = [
      for (var i = 0; i < 4; i++)
        (
          heavy ? _r(1.5, 5) : _r(1, 3),
          heavy ? _r(1.5, 5) : _r(1, 3),
          _r(0, 2 * math.pi),
          _r(0, 2 * math.pi),
        ),
    ];
    final mx = <double>[], my = <double>[], shade = <double>[];
    for (var j = 0; j < sh; j++) {
      for (var i = 0; i < sw; i++) {
        final u = i / (sw - 1), v = j / (sh - 1);
        var dx = 0.0, dy = 0.0, f = 0.0;
        for (final (fx, fy, px, py) in waves) {
          dx += math.sin(2 * math.pi * (fx * u + fy * v) + px);
          dy += math.cos(2 * math.pi * (fy * u - fx * v) + py);
          f += math.sin(2 * math.pi * (fx * u + fy * v) + px);
        }
        mx.add(u * (w - 1) + amp * dx / 2);
        my.add(v * (h - 1) + amp * dy / 2);
        shade.add(1 - 0.06 * f.abs() / 2);
      }
    }
    final mxs = cv.Mat.fromList(sh, sw, cv.MatType.CV_32FC1, mx);
    final mys = cv.Mat.fromList(sh, sw, cv.MatType.CV_32FC1, my);
    final shs = cv.Mat.fromList(sh, sw, cv.MatType.CV_32FC1, shade);
    final mapX = cv.resize(mxs, (w, h), interpolation: cv.INTER_LINEAR);
    final mapY = cv.resize(mys, (w, h), interpolation: cv.INTER_LINEAR);
    final shadeFull = cv.resize(shs, (w, h), interpolation: cv.INTER_LINEAR);
    final moved = cv.remap(
      src,
      mapX,
      mapY,
      cv.INTER_LINEAR,
      borderMode: cv.BORDER_REPLICATE,
    );
    final out = _multiplyBy(moved, shadeFull);
    for (final m in [mxs, mys, shs, mapX, mapY, shadeFull, moved]) {
      m.dispose();
    }
    return out;
  }

  /// Places the sheet on a table under perspective, then lighting and noise.
  cv.Mat _photograph(cv.Mat sheet, bool upsideDown, List<String> tags) {
    const fw = 1536, fh = 2048; // ~3 MP portrait phone photo
    final frame = cv.Mat.fromScalar(
      fh,
      fw,
      cv.MatType.CV_8UC1,
      cv.Scalar.all(_r(70, 160)),
    );
    _addNoise(frame, 10);

    final angle = (upsideDown ? math.pi : 0) + _r(-12, 12) * math.pi / 180;
    final tilt = _r(0, 0.10);
    if (tilt > 0.06) tags.add('angled');
    // The teacher frames the whole sheet: retry until it fits with a margin.
    late List<cv.Point2f> corners;
    for (var attempt = 0; ; attempt++) {
      final fill = _r(0.70, 0.92) * math.pow(0.95, attempt);
      final pageH = fh * fill;
      final pageW = pageH * layout.widthMm / layout.heightMm;
      final cx = fw / 2 + _r(-0.05, 0.05) * fw,
          cy = fh / 2 + _r(-0.03, 0.03) * fh;
      corners = [
        for (final (u, v) in const [
          (-0.5, -0.5),
          (0.5, -0.5),
          (0.5, 0.5),
          (-0.5, 0.5),
        ])
          () {
            // Perspective: the far edge shrinks.
            final shrink = 1 - tilt * (0.5 - v);
            final x = u * pageW * shrink + _r(-0.015, 0.015) * pageW;
            final y = v * pageH + _r(-0.015, 0.015) * pageH;
            return cv.Point2f(
              cx + x * math.cos(angle) - y * math.sin(angle),
              cy + x * math.sin(angle) + y * math.cos(angle),
            );
          }(),
      ];
      const margin = 30;
      final fits = corners.every(
        (p) =>
            p.x >= margin &&
            p.y >= margin &&
            p.x <= fw - margin &&
            p.y <= fh - margin,
      );
      if (fits) break;
    }
    final src = cv.VecPoint2f.fromList([
      cv.Point2f(0, 0),
      cv.Point2f(sheet.cols.toDouble(), 0),
      cv.Point2f(sheet.cols.toDouble(), sheet.rows.toDouble()),
      cv.Point2f(0, sheet.rows.toDouble()),
    ]);
    final dst = cv.VecPoint2f.fromList(corners);
    final m = cv.getPerspectiveTransform2f(src, dst);
    cv.warpPerspective(
      sheet,
      m,
      (fw, fh),
      dst: frame,
      flags: cv.INTER_AREA,
      borderMode: cv.BORDER_TRANSPARENT,
    );
    m.dispose();

    // Uneven light: smooth random gain field, plus an occasional shadow.
    final darkest = _r(0.5, 0.9);
    final gains = [for (var i = 0; i < 9; i++) _r(darkest, 1.0)];
    final g = cv.Mat.fromList(3, 3, cv.MatType.CV_32FC1, gains);
    final gain = cv.resize(g, (fw, fh), interpolation: cv.INTER_CUBIC);
    g.dispose();
    if (_p(0.35)) {
      tags.add('shadow');
      final shadow = cv.Mat.fromScalar(
        fh,
        fw,
        cv.MatType.CV_32FC1,
        cv.Scalar.all(1),
      );
      cv.ellipse(
        shadow,
        _pt(_r(0, fw.toDouble()), _r(0, fh.toDouble())),
        _pt(_r(200, 600), _r(300, 900)),
        _r(0, 180),
        0,
        360,
        cv.Scalar.all(_r(0.55, 0.8)),
        thickness: -1,
      );
      final soft = cv.gaussianBlur(shadow, (151, 151), 0);
      final combined = cv.multiply(gain, soft);
      combined.copyTo(gain);
      for (final x in [shadow, soft, combined]) {
        x.dispose();
      }
    }
    if (darkest < 0.62) tags.add('dim');
    final lit = _multiplyBy(frame, gain);
    gain.dispose();
    frame.dispose();

    final sigma = _r(0, 1.6);
    final blurred = sigma < 0.3 ? lit : cv.gaussianBlur(lit, (0, 0), sigma);
    if (!identical(blurred, lit)) lit.dispose();
    if (sigma > 1.2) tags.add('blurry');
    _addNoise(blurred, _r(2, 7));
    return blurred;
  }

  cv.Mat _multiplyBy(cv.Mat img8, cv.Mat gain32) {
    final f = img8.convertTo(cv.MatType.CV_32FC1);
    final prod = cv.multiply(f, gain32);
    final out = prod.convertTo(cv.MatType.CV_8UC1);
    f.dispose();
    prod.dispose();
    return out;
  }

  void _addNoise(cv.Mat img8, double sd) {
    final noise = cv.Mat.zeros(img8.rows, img8.cols, cv.MatType.CV_16SC1);
    cv.randn(noise, cv.Scalar.all(0), cv.Scalar.all(sd));
    final f = img8.convertTo(cv.MatType.CV_16SC1);
    final sum = cv.add(f, noise);
    sum.convertTo(cv.MatType.CV_8UC1).copyTo(img8);
    for (final m in [noise, f, sum]) {
      m.dispose();
    }
  }
}
