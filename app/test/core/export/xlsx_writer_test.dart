import 'package:examen_app/core/export/xlsx_writer.dart';
import 'package:examen_app/features/groups/data/xlsx_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('what we write reads back (text, numbers, accents, symbols)', () {
    final bytes = const XlsxWriter().write([
      const XlsxSheet(
        name: 'Notas',
        rows: [
          ['N.º', 'Estudiante', 'Nota'],
          [1, 'Ana Pérez', 85.5],
          [2, 'Beto <&> "Díaz"', null],
        ],
      ),
      const XlsxSheet(
        name: 'Preguntas: P/1',
        rows: [
          ['P1'],
        ],
      ),
    ]);
    expect(XlsxReader().read(bytes), [
      ['N.º', 'Estudiante', 'Nota'],
      ['1', 'Ana Pérez', '85.5'],
      ['2', 'Beto <&> "Díaz"'],
    ]);
  });

  test('column names', () {
    expect(XlsxWriter.columnName(0), 'A');
    expect(XlsxWriter.columnName(25), 'Z');
    expect(XlsxWriter.columnName(26), 'AA');
    expect(XlsxWriter.columnName(701), 'ZZ');
  });
}
