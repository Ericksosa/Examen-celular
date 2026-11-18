import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/answer_sheet_pdf_builder.dart';
import '../domain/sheet_qr_payload.dart';

/// Prototype: previews / prints sample answer sheets (one per version A–D).
class AnswerSheetPreviewScreen extends StatelessWidget {
  const AnswerSheetPreviewScreen({super.key});

  static const String fontAsset = 'assets/fonts/NotoSans-Variable.ttf';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.answerSheetPreviewTitle),
      body: PdfPreview(
        build: (_) => _buildSample(l10n),
        initialPageFormat: PdfPageFormat.letter,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        pdfFileName: 'answer_sheet.pdf',
      ),
    );
  }

  Future<Uint8List> _buildSample(AppLocalizations l10n) async {
    final font = pw.Font.ttf(await rootBundle.load(fontAsset));
    final builder = AnswerSheetPdfBuilder(font: font);
    final pages = [
      for (final version in ExamVersion.values)
        AnswerSheetPage(
          payload: SheetQrPayload(
            layoutId: builder.layout.layoutId,
            examId: 'demo',
            version: version,
            studentId: '${version.index + 1}',
          ),
          texts: AnswerSheetTexts(
            title: l10n.answerSheetTitle,
            info: l10n.answerSheetInfo(
              l10n.answerSheetSampleExam,
              version.code,
              '${version.index + 1}',
            ),
            nameLabel: l10n.answerSheetNameLabel,
            instructions: l10n.answerSheetInstructions,
          ),
        ),
    ];
    return builder.build(pages);
  }
}
