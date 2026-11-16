import 'dart:io';
import 'dart:typed_data';

import 'package:examen_app/features/print/data/answer_sheet_pdf_builder.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  final font = pw.Font.ttf(
    ByteData.sublistView(
      File('assets/fonts/NotoSans-Variable.ttf').readAsBytesSync(),
    ),
  );
  const texts = AnswerSheetTexts(
    title: 'Hoja de respuestas',
    info: 'Examen · Versión A · Estudiante 1',
    nameLabel: 'Nombre:',
    instructions: 'Rellena un círculo por pregunta.',
  );

  SheetQrPayload payload(String student, {int layoutId = 1}) => SheetQrPayload(
    layoutId: layoutId,
    examId: 'ex1',
    version: ExamVersion.a,
    studentId: student,
  );

  test('builds a valid multi-page PDF', () async {
    final bytes = await AnswerSheetPdfBuilder(font: font).build([
      AnswerSheetPage(payload: payload('1'), texts: texts),
      AnswerSheetPage(payload: payload('2'), texts: texts),
    ]);
    final text = String.fromCharCodes(bytes.take(8));
    expect(text, startsWith('%PDF-'));
    final pages = RegExp(
      r'/Type\s*/Page\b',
    ).allMatches(String.fromCharCodes(bytes));
    expect(pages, hasLength(2));
  });

  test('rejects a payload for another layout', () {
    expect(
      () => AnswerSheetPdfBuilder(font: font).build([
        AnswerSheetPage(payload: payload('1', layoutId: 2), texts: texts),
      ]),
      throwsArgumentError,
    );
  });
}
