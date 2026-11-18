import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';

/// QR code drawn on the device (no network), dark modules on white.
class AppQrCode extends StatelessWidget {
  const AppQrCode({
    super.key,
    required this.data,
    this.size = 220,
    this.semanticLabel,
  });

  final String data;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _QrPainter(data)),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F1B33);
    for (final e in Barcode.qrCode().make(
      data,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        // Slight overlap avoids hairlines between modules.
        canvas.drawRect(
          Rect.fromLTWH(e.left, e.top, e.width + 0.5, e.height + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
