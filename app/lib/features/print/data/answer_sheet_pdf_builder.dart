import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/answer_sheet_layout.dart';
import '../domain/sheet_qr_payload.dart';

/// User-visible texts printed on a sheet, already localized by the caller.
class AnswerSheetTexts {
  const AnswerSheetTexts({
    required this.title,
    required this.info,
    required this.nameLabel,
    required this.instructions,
  });

  final String title;

  /// e.g. "Examen de prueba · Versión A · Estudiante 17".
  final String info;
  final String nameLabel;
  final String instructions;
}

/// One printed answer sheet (one page).
class AnswerSheetPage {
  const AnswerSheetPage({required this.payload, required this.texts});

  final SheetQrPayload payload;
  final AnswerSheetTexts texts;
}

/// Builds answer sheet PDFs from [AnswerSheetLayout]. Pure Dart: works on
/// every platform, offline (QR drawn locally by package:barcode).
class AnswerSheetPdfBuilder {
  AnswerSheetPdfBuilder({required this.font, AnswerSheetLayout? layout})
    : layout = layout ?? AnswerSheetLayout.standard();

  final pw.Font font;
  final AnswerSheetLayout layout;

  static const PdfColor _ink = PdfColors.black;
  static const PdfColor _ring = PdfColor.fromInt(0xFF404040);

  /// Light enough that the reader barely sees it inside an empty bubble.
  static const PdfColor _letter = PdfColor.fromInt(0xFFB8B8B8);

  Future<Uint8List> build(List<AnswerSheetPage> pages) {
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
    addPages(doc, pages);
    return doc.save();
  }

  /// Adds the sheets to [doc], so they can be printed together with the
  /// exam and the key.
  void addPages(pw.Document doc, List<AnswerSheetPage> pages) {
    for (final page in pages) {
      if (page.payload.layoutId != layout.layoutId) {
        throw ArgumentError('payload layoutId does not match the layout');
      }
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(
            layout.widthMm * PdfPageFormat.mm,
            layout.heightMm * PdfPageFormat.mm,
          ),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Stack(children: _pageChildren(page)),
        ),
      );
    }
  }

  List<pw.Widget> _pageChildren(AnswerSheetPage page) => [
    for (final m in layout.markers) ..._marker(m),
    _at(
      layout.qrRect,
      pw.BarcodeWidget(
        barcode: pw.Barcode.qrCode(
          errorCorrectLevel: pw.BarcodeQRCorrectionLevel.quartile,
        ),
        data: page.payload.encode(),
        drawText: false,
      ),
    ),
    _at(
      layout.titleRect,
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(page.texts.title, style: const pw.TextStyle(fontSize: 15)),
          pw.SizedBox(height: 2),
          pw.Text(page.texts.info, style: const pw.TextStyle(fontSize: 8.5)),
        ],
      ),
    ),
    _at(
      layout.nameRect,
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            page.texts.nameLabel,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(width: 2 * PdfPageFormat.mm),
          pw.Expanded(
            child: pw.Container(
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: _ring, width: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    _at(
      layout.instructionsRect,
      pw.Text(page.texts.instructions, style: const pw.TextStyle(fontSize: 8)),
    ),
    for (var q = 0; q < layout.questionCount; q++)
      _centeredText(
        layout.questionLabelCenters[q],
        '${layout.firstQuestion + q + 1}',
        const pw.TextStyle(fontSize: 10, color: _ink),
      ),
    for (final b in layout.bubbles) _bubble(b),
  ];

  /// Solid black square, then white cells where the ArUco data bit is white.
  List<pw.Widget> _marker(MarkerSpec m) {
    final cell = m.rect.width / 6;
    return [
      _at(m.rect, pw.Container(color: _ink)),
      for (var r = 0; r < 4; r++)
        for (var c = 0; c < 4; c++)
          if (m.dataCells[r][c] == '0')
            _at(
              MmRect(
                m.rect.left + (c + 1) * cell,
                m.rect.top + (r + 1) * cell,
                cell,
                cell,
              ),
              pw.Container(color: PdfColors.white),
            ),
    ];
  }

  pw.Widget _bubble(BubbleSpec b) => _at(
    b.bounds,
    pw.Container(
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        border: pw.Border.all(color: _ring, width: 0.7),
      ),
      alignment: pw.Alignment.center,
      child: pw.Text(
        AnswerSheetLayout.optionLabels[b.option],
        style: const pw.TextStyle(fontSize: 6.5, color: _letter),
      ),
    ),
  );

  pw.Widget _centeredText(MmPoint c, String text, pw.TextStyle style) => _at(
    MmRect(c.x - 5, c.y - 3, 10, 6),
    pw.Center(child: pw.Text(text, style: style)),
  );

  static pw.Widget _at(MmRect r, pw.Widget child) => pw.Positioned(
    left: r.left * PdfPageFormat.mm,
    top: r.top * PdfPageFormat.mm,
    child: pw.SizedBox(
      width: r.width * PdfPageFormat.mm,
      height: r.height * PdfPageFormat.mm,
      child: child,
    ),
  );
}
