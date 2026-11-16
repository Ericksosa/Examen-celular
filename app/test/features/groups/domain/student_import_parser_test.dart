import 'package:examen_app/features/groups/domain/list_numbering.dart';
import 'package:examen_app/features/groups/domain/student_import_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = StudentImportParser();

  group('guessMapping', () {
    test('header with name and number, in any order', () {
      final m = parser.guessMapping([
        ['Nombre', 'No.'],
        ['Ana', '1'],
      ]);
      expect(m.hasHeader, isTrue);
      expect(m.nameColumns, [0]);
      expect(m.listNumberColumn, 1);
    });

    test('names and surnames in separate columns, accented header', () {
      final m = parser.guessMapping([
        ['Número', 'Apellidos', 'Nombres'],
        ['1', 'Peña', 'José'],
      ]);
      expect(m.hasHeader, isTrue);
      expect(m.nameColumns, [2, 1]);
      expect(m.listNumberColumn, 0);
    });

    test('no header: text column is the name, int column the number', () {
      final m = parser.guessMapping([
        ['3', 'Carlos'],
        ['1', 'Ana'],
        ['2', 'Beatriz'],
      ]);
      expect(m.hasHeader, isFalse);
      expect(m.nameColumns, [1]);
      expect(m.listNumberColumn, 0);
    });

    test('unknown header over a numeric column is still a header', () {
      final m = parser.guessMapping([
        ['Orden', 'Estudiante del curso'],
        ['1', 'Ana'],
        ['2', 'Luis'],
      ]);
      expect(m.hasHeader, isTrue);
      expect(m.nameColumns, [1]);
    });

    test('empty file', () {
      expect(parser.guessMapping([]).nameColumns, [0]);
    });
  });

  group('parse', () {
    test('columns in another order, sorted by list number', () {
      final r = parser.parse(
        [
          ['Nombre', 'No.'],
          ['Carlos', '3'],
          ['Ana', '1'],
          ['Beatriz', '2'],
        ],
        const ColumnMapping(
          nameColumns: [0],
          listNumberColumn: 1,
          hasHeader: true,
        ),
      );
      expect(r.students.map((s) => s.name), ['Ana', 'Beatriz', 'Carlos']);
      expect(r.discarded, isEmpty);
    });

    test('blank rows and rows without a name are reported', () {
      final r = parser.parse([
        ['Ana', '1'],
        ['', ''],
        ['   ', ''],
        ['', '4'],
        ['Luis', '2'],
      ], const ColumnMapping(nameColumns: [0], listNumberColumn: 1));
      expect(r.students.map((s) => s.name), ['Ana', 'Luis']);
      expect(r.discarded.map((d) => (d.sourceRow, d.reason)), [
        (2, DiscardReason.empty),
        (3, DiscardReason.empty),
        (4, DiscardReason.missingName),
      ]);
    });

    test('duplicates ignore case, accents and extra spaces; ñ is kept', () {
      final r = parser.parse([
        ['José  Peña'],
        ['jose peña'],
        ['JOSÉ PEÑA '],
        ['José Pena'],
      ], const ColumnMapping(nameColumns: [0]));
      expect(r.students.map((s) => s.name), ['José Peña', 'José Pena']);
      expect(r.discarded.map((d) => d.reason), [
        DiscardReason.duplicate,
        DiscardReason.duplicate,
      ]);
    });

    test('names already in the group count as duplicates', () {
      final r = parser.parse(
        [
          ['Ana'],
          ['María'],
        ],
        const ColumnMapping(nameColumns: [0]),
        existingNames: ['maria'],
      );
      expect(r.students.map((s) => s.name), ['Ana']);
      expect(r.discarded.single.reason, DiscardReason.duplicate);
    });

    test('name and surname columns are joined; tildes and ñ preserved', () {
      final r = parser.parse([
        ['Apellidos', 'Nombres'],
        ['Núñez Báez', 'Íñigo'],
      ], const ColumnMapping(nameColumns: [1, 0], hasHeader: true));
      expect(r.students.single.name, 'Íñigo Núñez Báez');
    });

    test('rows without a number keep file order after numbered ones', () {
      final r = parser.parse([
        ['Zoe', ''],
        ['Ana', '2'],
        ['Luis', 'x'],
        ['Beto', '1'],
      ], const ColumnMapping(nameColumns: [0], listNumberColumn: 1));
      expect(r.students.map((s) => s.name), ['Beto', 'Ana', 'Zoe', 'Luis']);
    });

    test('short rows do not crash', () {
      final r = parser.parse([
        ['Ana'],
        ['Luis', '2', 'extra'],
      ], const ColumnMapping(nameColumns: [0], listNumberColumn: 1));
      expect(r.students.map((s) => s.name), ['Luis', 'Ana']);
    });

    test('250 rows', () {
      final rows = [
        ['No.', 'Nombre'],
        for (var i = 250; i >= 1; i--) ['$i', 'Estudiante $i'],
      ];
      final m = parser.guessMapping(rows);
      final r = parser.parse(rows, m);
      expect(r.students, hasLength(250));
      expect(r.students.first.name, 'Estudiante 1');
      expect(r.students.last.name, 'Estudiante 250');
      expect(r.discarded, isEmpty);
    });
  });

  test('parseListNumber accepts Excel floats, rejects the rest', () {
    expect(StudentImportParser.parseListNumber('12'), 12);
    expect(StudentImportParser.parseListNumber(' 7.0 '), 7);
    expect(StudentImportParser.parseListNumber('7.5'), isNull);
    expect(StudentImportParser.parseListNumber('0'), isNull);
    expect(StudentImportParser.parseListNumber('-3'), isNull);
    expect(StudentImportParser.parseListNumber('abc'), isNull);
  });

  group('ListNumbering.reorder', () {
    test('move down to the final position', () {
      expect(ListNumbering.reorder(['a', 'b', 'c', 'd'], 0, 2), [
        'b',
        'c',
        'a',
        'd',
      ]);
    });

    test('move up', () {
      expect(ListNumbering.reorder(['a', 'b', 'c', 'd'], 3, 1), [
        'a',
        'd',
        'b',
        'c',
      ]);
    });

    test('to the end', () {
      expect(ListNumbering.reorder(['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
    });
  });
}
