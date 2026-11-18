import 'dart:io';
import 'dart:typed_data';

import 'package:examen_app/features/print/data/exam_print_builder.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  final font = pw.Font.ttf(
    ByteData.sublistView(
      File('assets/fonts/NotoSans-Variable.ttf').readAsBytesSync(),
    ),
  );
  final texts = ExamPrintTexts(
    title: 'Fracciones',
    subtitle: '5A · 10 pts',
    nameLabel: 'Nombre:',
    instructions: '',
    keyTitle: 'Clave de respuestas',
    keyWarning: 'no la entregues',
    sheetTitle: 'Hoja de respuestas',
    sheetInstructions: 'Rellena un círculo.',
    sheetInfo: (s, v) => [s, v].join(' · '),
    pointsLabel: (p) => '($p pts)',
    versionLabel: (l) => 'Versión $l',
  );

  List<PrintQuestion> questions(int n) => [
    for (var i = 0; i < n; i++)
      PrintQuestion(
        stem: 'Pregunta $i',
        options: const ['1', '2', '3', '4'],
        correct: {i % 4},
        points: '1',
      ),
  ];

  int pages(Uint8List bytes) =>
      RegExp(r'/Type\s*/Page\b').allMatches(String.fromCharCodes(bytes)).length;

  test(
    'one exam per version, a sheet per student and extra, one key',
    () async {
      final versions = [
        for (final v in ExamVersion.values)
          PrintVersion(version: v, questions: questions(5)),
      ];
      final bytes = await ExamPrintBuilder(font: font).build(
        examId: 'ex1',
        texts: texts,
        versions: versions,
        students: [
          for (var i = 0; i < 6; i++)
            PrintStudent(
              id: 's$i',
              label: '$i',
              version: ExamVersion.values[i % 4],
            ),
        ],
        extraSheets: 3,
      );
      // 4 exams of 1 page + 6 + 3 sheets + 1 key page.
      expect(pages(bytes), 4 + 6 + 3 + 1);
    },
  );

  test('a single version prints once', () async {
    final bytes = await ExamPrintBuilder(font: font).build(
      examId: 'ex1',
      texts: texts,
      versions: [PrintVersion(version: ExamVersion.a, questions: questions(3))],
      students: const [],
      extraSheets: 2,
      includeKey: false,
    );
    expect(pages(bytes), 1 + 2);
  });
}
