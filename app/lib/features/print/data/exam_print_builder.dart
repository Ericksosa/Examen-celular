import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../exams/domain/version_shuffler.dart';
import '../domain/answer_sheet_layout.dart';
import '../domain/sheet_qr_payload.dart';
import 'answer_sheet_pdf_builder.dart';

/// One question as printed on the exam: plain text (markup already removed),
/// option texts and the indexes of the correct options.
class PrintQuestion {
  const PrintQuestion({
    required this.stem,
    required this.options,
    required this.correct,
    required this.points,
  });

  final String stem;
  final List<String> options;
  final Set<int> correct;
  final String points;
}

/// User-visible texts of the printout, already localized by the caller.
class ExamPrintTexts {
  const ExamPrintTexts({
    required this.title,
    required this.subtitle,
    required this.nameLabel,
    required this.instructions,
    required this.keyTitle,
    required this.keyWarning,
    required this.sheetTitle,
    required this.sheetInstructions,
    required this.sheetInfo,
    required this.pointsLabel,
    required this.versionLabel,
    this.dateLabel = '',
  });

  final String title;

  /// Group and total points.
  final String subtitle;
  final String nameLabel;
  final String instructions;
  final String keyTitle;
  final String keyWarning;
  final String sheetTitle;
  final String sheetInstructions;

  /// Line printed on each sheet; receives the student label ("" for extra
  /// sheets) and the version label ("" when there is one version).
  final String Function(String student, String version) sheetInfo;

  /// "Fecha:" (a line to write it by hand).
  final String dateLabel;

  /// "Versión B".
  final String Function(String letter) versionLabel;

  /// "(2 pts)".
  final String Function(String points) pointsLabel;
}

/// One version of the exam with its questions already in that version's
/// order (and options in that version's order).
class PrintVersion {
  const PrintVersion({required this.version, required this.questions});

  final ExamVersion version;
  final List<PrintQuestion> questions;
}

/// A student who gets a named answer sheet.
class PrintStudent {
  const PrintStudent({
    required this.id,
    required this.label,
    this.version = ExamVersion.a,
  });

  /// Goes in the QR (must match [SheetQrPayload]'s id pattern).
  final String id;

  /// Printed on the sheet ("3 · Ana Pérez").
  final String label;

  /// Version the student gets (alternated by list number).
  final ExamVersion version;
}

/// Composes the whole printout of an exam in one PDF: the exam, one answer
/// sheet per student, blank extra sheets and the teacher's key, for every
/// version. Pure Dart, offline, letter size (A4 comes with task 1.6).
class ExamPrintBuilder {
  ExamPrintBuilder({required this.font});

  final pw.Font font;

  /// Paper of the exam and key pages: the same as the answer sheets.
  PdfPageFormat _format = PdfPageFormat.letter;

  Future<Uint8List> build({
    required String examId,
    required ExamPrintTexts texts,
    required List<PrintVersion> versions,
    required List<PrintStudent> students,
    required int extraSheets,
    List<AnswerSheetLayout>? sheetLayouts,
    bool includeExam = true,
    bool includeKey = true,
  }) {
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
    final many = versions.length > 1;
    String label(ExamVersion v) => many ? texts.versionLabel(v.code) : '';
    if (includeExam) {
      for (final v in versions) {
        _addExam(doc, texts, v.questions, label(v.version));
      }
    }

    final layouts = sheetLayouts ?? [AnswerSheetLayout.standard()];
    _format = PdfPageFormat(
      layouts.first.widthMm * PdfPageFormat.mm,
      layouts.first.heightMm * PdfPageFormat.mm,
    );
    final builders = [
      for (final l in layouts) AnswerSheetPdfBuilder(font: font, layout: l),
    ];
    AnswerSheetPage page(
      AnswerSheetLayout l,
      String studentId,
      String student,
      ExamVersion v,
    ) => AnswerSheetPage(
      payload: SheetQrPayload(
        layoutId: l.layoutId,
        examId: examId,
        version: v,
        studentId: studentId,
      ),
      texts: AnswerSheetTexts(
        title: texts.sheetTitle,
        info: texts.sheetInfo(student, label(v)),
        nameLabel: texts.nameLabel,
        instructions: texts.sheetInstructions,
      ),
    );
    // Each student's sheets one after the other (1/2, 2/2).
    void sheetsFor(String id, String label, ExamVersion v) {
      for (final (i, b) in builders.indexed) {
        b.addPages(doc, [page(layouts[i], id, label, v)]);
      }
    }

    for (final s in students) {
      sheetsFor(s.id, s.label, s.version);
    }
    for (var i = 0; i < extraSheets; i++) {
      sheetsFor(
        'extra-${i + 1}',
        '',
        VersionShuffler.versionFor(i, versions.length),
      );
    }

    if (includeKey) _addKey(doc, texts, versions);
    return doc.save();
  }

  /// Pages of the exam (4 per sheet side would need versions; one column).
  static int examPages(int questionCount) =>
      questionCount == 0 ? 1 : (questionCount / 8).ceil();

  void _addExam(
    pw.Document doc,
    ExamPrintTexts texts,
    List<PrintQuestion> questions,
    String version,
  ) {
    doc.addPage(
      pw.MultiPage(
        pageFormat: _format,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  texts.title,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              if (version.isNotEmpty)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1.5),
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    version,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(texts.subtitle, style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 16),
          pw.Text(
            '${texts.nameLabel} ________________________________'
            '${texts.dateLabel.isEmpty ? '' : '   ${texts.dateLabel} ______________'}',
            style: const pw.TextStyle(fontSize: 12),
          ),
          if (texts.instructions.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              texts.instructions,
              style: const pw.TextStyle(fontSize: 11),
            ),
          ],
          pw.Divider(height: 28),
          for (final (i, q) in questions.indexed)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 14),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          '${i + 1}. ${q.stem}',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Text(
                        texts.pointsLabel(q.points),
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  for (final (j, o) in q.options.indexed)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 16, top: 2),
                      child: pw.Text(
                        '${_letter(j)}) $o',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _addKey(
    pw.Document doc,
    ExamPrintTexts texts,
    List<PrintVersion> versions,
  ) {
    String key(PrintQuestion q) =>
        [for (final c in q.correct.toList()..sort()) _letter(c)].join(', ');
    final count = versions.first.questions.length;
    doc.addPage(
      pw.MultiPage(
        pageFormat: _format,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => [
          pw.Text(
            texts.keyTitle,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '${texts.title} · ${texts.keyWarning}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 20),
          if (versions.length == 1)
            pw.Wrap(
              spacing: 24,
              runSpacing: 10,
              children: [
                for (final (i, q) in versions.single.questions.indexed)
                  pw.SizedBox(
                    width: 90,
                    child: pw.Text(
                      '${i + 1}.  ${key(q)}',
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            )
          else
            pw.TableHelper.fromTextArray(
              headers: [
                '#',
                for (final v in versions) texts.versionLabel(v.version.code),
              ],
              data: [
                for (var i = 0; i < count; i++)
                  ['${i + 1}', for (final v in versions) key(v.questions[i])],
              ],
              headerStyle: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 12),
              cellAlignment: pw.Alignment.center,
              headerAlignment: pw.Alignment.center,
              border: pw.TableBorder.all(width: 0.5),
            ),
        ],
      ),
    );
  }

  static String _letter(int i) => i < AnswerSheetLayout.optionLabels.length
      ? AnswerSheetLayout.optionLabels[i]
      : String.fromCharCode(65 + i);
}
