// PLAN 1.15 / 1.7 — performance baseline on the development PC. Not a
// replacement for measuring on a mid-range Android phone (docs/rendimiento.md):
// it catches regressions and gives the order of magnitude.
import 'dart:io';
import 'dart:typed_data';

import 'package:examen_app/features/print/data/exam_print_builder.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/scanner/domain/sheet_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

import '../helpers/synthetic_sheets.dart';

void main() {
  test('PDF for a group of 40: exams A–D, 40 sheets, key', () async {
    final font = pw.Font.ttf(
      ByteData.sublistView(
        File('assets/fonts/NotoSans-Variable.ttf').readAsBytesSync(),
      ),
    );
    final texts = ExamPrintTexts(
      title: 'Fracciones — unidad 3',
      subtitle: '5A · 20 pts',
      nameLabel: 'Nombre:',
      instructions: 'Lee con calma.',
      keyTitle: 'Clave de respuestas',
      keyWarning: 'no la entregues',
      sheetTitle: 'Hoja de respuestas',
      sheetInstructions: 'Rellena un círculo.',
      sheetInfo: (s, v) => [s, v].join(' · '),
      pointsLabel: (p) => '($p pts)',
      versionLabel: (l) => 'Versión $l',
    );
    final questions = [
      for (var i = 0; i < 20; i++)
        PrintQuestion(
          stem: '¿Cuánto es $i/4 + 1/4? Simplifica el resultado.',
          options: const ['1/2', '3/4', '1', '5/4'],
          correct: {i % 4},
          points: '1',
        ),
    ];
    final sw = Stopwatch()..start();
    final bytes = await ExamPrintBuilder(font: font).build(
      examId: 'perf',
      texts: texts,
      versions: [
        for (final v in ExamVersion.values)
          PrintVersion(version: v, questions: questions),
      ],
      students: [
        for (var i = 0; i < 40; i++)
          PrintStudent(
            id: 's$i',
            label: 'Estudiante $i',
            version: ExamVersion.values[i % 4],
          ),
      ],
      extraSheets: 0,
    );
    sw.stop();
    // ignore: avoid_print
    print(
      'PERF pdf40: ${sw.elapsedMilliseconds} ms, ${bytes.length ~/ 1024} KB',
    );
    expect(sw.elapsed, lessThan(const Duration(seconds: 20)));
  });

  test('reading one photographed sheet', () {
    final sheets = SyntheticSheetGenerator(seed: 7).generate(10);
    final reader = SheetReader();
    reader.readEncoded(sheets.first.jpeg); // Warm-up.
    final times = <int>[];
    for (final s in sheets) {
      final r = reader.readEncoded(s.jpeg);
      times.add(r.elapsed.inMilliseconds);
    }
    times.sort();
    final median = times[times.length ~/ 2];
    // ignore: avoid_print
    print('PERF sheet: median $median ms, max ${times.last} ms');
    expect(median, lessThan(1000));
  });
}
