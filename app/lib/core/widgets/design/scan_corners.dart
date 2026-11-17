import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Which token the corners use (DESIGN.md §1.1, §3).
enum ScanCornerColor { text, primary, azulClaro }

/// Four L-shaped corners like the answer-sheet markers, drawn around [child].
/// Only for scanning/printing contexts, so they keep their meaning.
class ScanCorners extends StatelessWidget {
  const ScanCorners({
    super.key,
    required this.child,
    this.length = 16,
    this.stroke = 3,
    this.inset = AppSpacing.s8,
    this.color = ScanCornerColor.text,
  }) : assert(length >= 12 && length <= 46),
       assert(stroke >= 3 && stroke <= 5);

  final Widget child;

  /// Arm length, 12–46.
  final double length;

  /// Stroke width, 3–5.
  final double stroke;

  /// Distance from the edges.
  final double inset;
  final ScanCornerColor color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final paint = switch (color) {
      ScanCornerColor.text => c.text,
      ScanCornerColor.primary => c.primary,
      ScanCornerColor.azulClaro => c.azulClaro,
    };
    return CustomPaint(
      foregroundPainter: _CornersPainter(
        color: paint,
        length: length,
        stroke: stroke,
        inset: inset,
      ),
      child: child,
    );
  }
}

class _CornersPainter extends CustomPainter {
  _CornersPainter({
    required this.color,
    required this.length,
    required this.stroke,
    required this.inset,
  });

  final Color color;
  final double length;
  final double stroke;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.square;
    final h = stroke / 2;
    final l = inset + h;
    final t = inset + h;
    final r = size.width - inset - h;
    final b = size.height - inset - h;
    final arm = length - h;
    final path = Path()
      ..moveTo(l, t + arm)
      ..lineTo(l, t)
      ..lineTo(l + arm, t)
      ..moveTo(r - arm, t)
      ..lineTo(r, t)
      ..lineTo(r, t + arm)
      ..moveTo(r, b - arm)
      ..lineTo(r, b)
      ..lineTo(r - arm, b)
      ..moveTo(l + arm, b)
      ..lineTo(l, b)
      ..lineTo(l, b - arm);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornersPainter old) =>
      old.color != color ||
      old.length != length ||
      old.stroke != stroke ||
      old.inset != inset;
}
