import 'dart:convert';
import 'dart:typed_data';

import 'package:examen_app/features/groups/data/student_file_reader.dart';
import 'package:examen_app/features/groups/domain/student_import_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/xlsx_fixture.dart';

void main() {
  const reader = StudentFileReader();
  const parser = StudentImportParser();

  group('xlsx', () {
    test('reads text and numbers (no ".0"), keeps tildes and ñ', () {
      final bytes = buildXlsx([
        ['No.', 'Nombre'],
        [2, 'Íñigo Núñez'],
        [1.0, 'Ana Peña'],
      ]);
      final rows = reader.read(bytes, 'Lista.XLSX');
      expect(rows, [
        ['No.', 'Nombre'],
        ['2', 'Íñigo Núñez'],
        ['1', 'Ana Peña'],
      ]);
    });

    test('40 students end to end', () {
      final bytes = buildXlsx([
        ['Nombres', 'Apellidos'],
        for (var i = 1; i <= 40; i++) ['Nombre$i', 'Apellido$i'],
      ]);
      final rows = reader.read(bytes, 'grupo.xlsx');
      final r = parser.parse(rows, parser.guessMapping(rows));
      expect(r.students, hasLength(40));
      expect(r.students.first.name, 'Nombre1 Apellido1');
    });

    test('inline strings, gaps, first sheet empty', () {
      final bytes = buildXlsx(
        [
          ['Nombre', null, 'No'],
          [],
          ['Ana & Luis <b>', null, 3],
        ],
        inlineStrings: true,
        extraFirstSheet: true,
      );
      expect(reader.read(bytes, 'x.xlsx'), [
        ['Nombre', '', 'No'],
        <String>[],
        ['Ana & Luis <b>', '', '3'],
      ]);
    });

    test('garbage bytes throw StudentFileException', () {
      expect(
        () => reader.read(Uint8List.fromList([1, 2, 3]), 'x.xlsx'),
        throwsA(isA<StudentFileException>()),
      );
    });
  });

  group('csv', () {
    test('semicolon, Latin-1 (Excel en español), CRLF', () {
      final bytes = Uint8List.fromList(
        latin1.encode('No.;Nombre\r\n1;José Peña\r\n2;María Núñez\r\n'),
      );
      expect(reader.read(bytes, 'lista.csv'), [
        ['No.', 'Nombre'],
        ['1', 'José Peña'],
        ['2', 'María Núñez'],
      ]);
    });

    test('comma, UTF-8 with BOM, quoted field with comma', () {
      final bytes = Uint8List.fromList([
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('Nombre,No\n"Peña, Íñigo",1\nAna,2\n\n\n'),
      ]);
      expect(reader.read(bytes, 'lista.csv'), [
        ['Nombre', 'No'],
        ['Peña, Íñigo', '1'],
        ['Ana', '2'],
      ]);
    });

    test('empty file', () {
      expect(reader.read(Uint8List(0), 'vacio.csv'), isEmpty);
    });
  });

  test('unsupported extension', () {
    expect(
      () => reader.read(Uint8List(1), 'lista.pdf'),
      throwsA(isA<StudentFileException>()),
    );
  });

  test('detectDelimiter', () {
    expect(StudentFileReader.detectDelimiter('a;b;c\n1,2;3'), ';');
    expect(StudentFileReader.detectDelimiter('a,b\n'), ',');
    expect(StudentFileReader.detectDelimiter('a\tb\n'), '\t');
    expect(StudentFileReader.detectDelimiter('solo'), ',');
  });
}
