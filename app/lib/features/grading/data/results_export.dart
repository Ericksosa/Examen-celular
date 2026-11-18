import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/export/xlsx_writer.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../exams/domain/exam_enums.dart';
import '../../question_bank/domain/markup.dart';
import '../domain/exam_results.dart';

/// Exports of an exam's results (task 1.9): Excel (grades, questions,
/// competencies) and a printable PDF. Pure Dart, offline.
class ResultsExport {
  ResultsExport(this.l10n, {this.signals = const []});

  final AppLocalizations l10n;

  /// (student, signal) already worded; an extra sheet when not empty.
  final List<(String, String)> signals;

  static String letters(Iterable<int> options) => [
    for (final o in options.toList()..sort()) String.fromCharCode(65 + o),
  ].join(', ');

  String _fmt(double? v) => v == null ? '' : ExamScoring.format(v);

  List<List<Object?>> gradeRows(ExamResults r) => [
    [
      l10n.exportColNumber,
      l10n.exportColStudent,
      l10n.exportColVersion,
      l10n.exportColScore,
      l10n.exportColMax,
      l10n.exportColGrade,
      l10n.exportColPassed,
      for (final q in r.questions) l10n.resultsQuestionShort(q.number),
    ],
    for (final s in r.sheets)
      [
        s.listNumber,
        s.studentName ?? l10n.resultsExtraSheet,
        s.version,
        s.score,
        s.maxScore,
        s.grade,
        s.grade >= r.passMark ? l10n.exportYes : l10n.exportNo,
        for (final q in r.questions)
          switch (s.chosen[q.question.id]) {
            null => '',
            final o => String.fromCharCode(65 + o),
          },
      ],
  ];

  List<List<Object?>> questionRows(ExamResults r) => [
    [
      l10n.exportColQuestion,
      l10n.exportColText,
      l10n.exportColKey,
      l10n.exportColCorrect,
      l10n.exportColCommonWrong,
    ],
    for (final q in r.questions)
      [
        q.number,
        Markup.plain(q.question.stem),
        letters(q.question.correct),
        q.question.voided ? l10n.exportVoided : (q.correctShare * 100).round(),
        switch (q.commonWrongOption) {
          null => '',
          final o => String.fromCharCode(65 + o),
        },
      ],
  ];

  List<List<Object?>> tagRows(ExamResults r) => [
    [l10n.exportSheetTags, l10n.exportColQuestions, l10n.exportColCorrect],
    for (final t in r.byTag)
      [t.name, t.questions, (t.correctShare * 100).round()],
  ];

  Uint8List xlsx(ExamResults r) => const XlsxWriter().write([
    XlsxSheet(name: l10n.exportSheetGrades, rows: gradeRows(r)),
    XlsxSheet(name: l10n.exportSheetQuestions, rows: questionRows(r)),
    if (r.byTag.isNotEmpty)
      XlsxSheet(name: l10n.exportSheetTags, rows: tagRows(r)),
    if (signals.isNotEmpty)
      XlsxSheet(
        name: l10n.exportSheetSignals,
        rows: [
          [l10n.exportColStudent, l10n.exportColSignal],
          for (final (who, what) in signals) [who, what],
          [],
          [l10n.signalsDisclaimer],
        ],
      ),
  ]);

  Future<Uint8List> pdf(ExamResults r, pw.Font font) {
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
    final bold = pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold);
    const cell = pw.TextStyle(fontSize: 10);
    pw.Widget table(List<List<Object?>> rows) => pw.TableHelper.fromTextArray(
      headers: [for (final h in rows.first) '$h'],
      data: [
        for (final row in rows.skip(1))
          [for (final c in row) c is double ? _fmt(c) : '${c ?? ''}'],
      ],
      headerStyle: bold,
      cellStyle: cell,
      border: pw.TableBorder.all(width: 0.5),
      cellAlignment: pw.Alignment.centerLeft,
    );
    final grades = gradeRows(r);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(40),
        build: (_) => [
          pw.Text(
            r.exam.title,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            [
              r.groupSubject,
              r.groupName,
            ].where((x) => x.isNotEmpty).join(' · '),
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            l10n.exportSummary(
              _fmt(r.average),
              _fmt(r.highest),
              _fmt(r.lowest),
              r.passed,
              r.sheets.length,
            ),
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 14),
          // Grades without the per-question letters (they do not fit).
          table([for (final row in grades) row.take(7).toList()]),
          pw.SizedBox(height: 18),
          pw.Text(
            l10n.exportSheetQuestions,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          table(questionRows(r)),
          if (r.byTag.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              l10n.exportSheetTags,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            table(tagRows(r)),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
