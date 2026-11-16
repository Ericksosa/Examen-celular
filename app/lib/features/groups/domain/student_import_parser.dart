/// Turns raw spreadsheet rows (from .xlsx or .csv) into students to import.
///
/// Pure logic: no I/O, no Flutter. The UI shows [StudentImportResult] as a
/// preview before anything is written to the database.
library;

/// Which columns of the file hold the student data.
class ColumnMapping {
  const ColumnMapping({
    required this.nameColumns,
    this.listNumberColumn,
    this.hasHeader = false,
  });

  /// Columns joined with a space to form the name (e.g. names + surnames).
  final List<int> nameColumns;

  /// Optional column with the list number, used only to order the students.
  final int? listNumberColumn;

  /// Whether the first row is a header (skipped).
  final bool hasHeader;

  ColumnMapping copyWith({
    List<int>? nameColumns,
    int? Function()? listNumberColumn,
    bool? hasHeader,
  }) => ColumnMapping(
    nameColumns: nameColumns ?? this.nameColumns,
    listNumberColumn: listNumberColumn != null
        ? listNumberColumn()
        : this.listNumberColumn,
    hasHeader: hasHeader ?? this.hasHeader,
  );
}

enum DiscardReason {
  /// Every cell of the row is blank.
  empty,

  /// The row has data but the name columns are blank.
  missingName,

  /// Same name as an earlier row, or as a student already in the group.
  duplicate,
}

class ImportedStudent {
  const ImportedStudent({
    required this.name,
    required this.sourceRow,
    this.listNumber,
  });

  final String name;

  /// List number read from the file, if any (only used for ordering).
  final int? listNumber;

  /// 1-based row in the file, as the teacher sees it in Excel.
  final int sourceRow;
}

class DiscardedRow {
  const DiscardedRow({
    required this.sourceRow,
    required this.reason,
    required this.text,
  });

  final int sourceRow;
  final DiscardReason reason;

  /// The row's non-blank cells, for the report.
  final String text;
}

class StudentImportResult {
  const StudentImportResult({required this.students, required this.discarded});

  /// Students in final order: by list number when the file has one, then in
  /// file order.
  final List<ImportedStudent> students;
  final List<DiscardedRow> discarded;
}

class StudentImportParser {
  const StudentImportParser();

  static const Set<String> _nameHeaders = {
    'nombre',
    'nombres',
    'nombre completo',
    'nombres y apellidos',
    'estudiante',
    'estudiantes',
    'alumno',
    'alumnos',
    'alumna',
    'name',
    'full name',
    'student',
    'nome',
  };
  static const Set<String> _surnameHeaders = {
    'apellido',
    'apellidos',
    'surname',
    'last name',
    'sobrenome',
  };
  static const Set<String> _numberHeaders = {
    'no',
    'no.',
    'nº',
    'n°',
    'n',
    'num',
    'num.',
    'numero',
    'numero de lista',
    'no. de lista',
    'lista',
    '#',
    'number',
  };

  /// Best guess of the mapping, so most files import without touching it.
  ColumnMapping guessMapping(List<List<String>> rows) {
    final width = _width(rows);
    if (width == 0) return const ColumnMapping(nameColumns: [0]);

    final header = rows.first.map(normalize).toList();
    int? find(Set<String> keys) {
      for (var c = 0; c < header.length; c++) {
        if (keys.contains(header[c])) return c;
      }
      return null;
    }

    final name = find(_nameHeaders);
    final surname = find(_surnameHeaders);
    final number = find(_numberHeaders);
    if (name != null || surname != null) {
      return ColumnMapping(
        nameColumns: [?name, ?surname],
        listNumberColumn: number,
        hasHeader: true,
      );
    }

    // No header: the name is the column with the most text cells, the number
    // the one with the most integer cells.
    final textCount = List.filled(width, 0);
    final intCount = List.filled(width, 0);
    for (final row in rows) {
      for (var c = 0; c < row.length; c++) {
        final v = row[c].trim();
        if (v.isEmpty) continue;
        if (parseListNumber(v) != null) {
          intCount[c]++;
        } else {
          textCount[c]++;
        }
      }
    }
    var nameCol = 0;
    for (var c = 1; c < width; c++) {
      if (textCount[c] > textCount[nameCol]) nameCol = c;
    }
    int? numberCol;
    for (var c = 0; c < width; c++) {
      if (c == nameCol || intCount[c] == 0) continue;
      if (numberCol == null || intCount[c] > intCount[numberCol]) numberCol = c;
    }
    // A first row that is all text over a numeric column is a header.
    final first = rows.first;
    final hasHeader =
        numberCol != null &&
        numberCol < first.length &&
        first[numberCol].trim().isNotEmpty &&
        parseListNumber(first[numberCol]) == null;
    return ColumnMapping(
      nameColumns: [nameCol],
      listNumberColumn: numberCol,
      hasHeader: hasHeader,
    );
  }

  StudentImportResult parse(
    List<List<String>> rows,
    ColumnMapping mapping, {
    Iterable<String> existingNames = const [],
  }) {
    final seen = {for (final n in existingNames) normalize(n)};
    final students = <ImportedStudent>[];
    final discarded = <DiscardedRow>[];

    for (var r = mapping.hasHeader ? 1 : 0; r < rows.length; r++) {
      final row = rows[r];
      final sourceRow = r + 1;
      final text = row.map((c) => c.trim()).where((c) => c.isNotEmpty);
      if (text.isEmpty) {
        discarded.add(
          DiscardedRow(
            sourceRow: sourceRow,
            reason: DiscardReason.empty,
            text: '',
          ),
        );
        continue;
      }
      final name = cleanName(
        mapping.nameColumns
            .where((c) => c < row.length)
            .map((c) => row[c])
            .join(' '),
      );
      if (name.isEmpty) {
        discarded.add(
          DiscardedRow(
            sourceRow: sourceRow,
            reason: DiscardReason.missingName,
            text: text.join(' · '),
          ),
        );
        continue;
      }
      if (!seen.add(normalize(name))) {
        discarded.add(
          DiscardedRow(
            sourceRow: sourceRow,
            reason: DiscardReason.duplicate,
            text: name,
          ),
        );
        continue;
      }
      final numberCol = mapping.listNumberColumn;
      students.add(
        ImportedStudent(
          name: name,
          sourceRow: sourceRow,
          listNumber: numberCol != null && numberCol < row.length
              ? parseListNumber(row[numberCol])
              : null,
        ),
      );
    }

    // Stable sort: numbered students first by number, the rest in file order.
    final indexed = students.indexed.toList()
      ..sort((a, b) {
        final na = a.$2.listNumber, nb = b.$2.listNumber;
        if (na != null && nb != null && na != nb) return na.compareTo(nb);
        if (na != null && nb == null) return -1;
        if (na == null && nb != null) return 1;
        return a.$1.compareTo(b.$1);
      });
    return StudentImportResult(
      students: [for (final e in indexed) e.$2],
      discarded: discarded,
    );
  }

  /// Positive integer, accepting Excel's "12.0".
  static int? parseListNumber(String raw) {
    final v = raw.trim();
    final asInt = int.tryParse(v);
    if (asInt != null) return asInt > 0 ? asInt : null;
    final asDouble = double.tryParse(v);
    if (asDouble != null &&
        asDouble > 0 &&
        asDouble == asDouble.truncateToDouble()) {
      return asDouble.toInt();
    }
    return null;
  }

  /// Trims and collapses inner whitespace; keeps accents and case.
  static String cleanName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Lowercase, no accents, single spaces: used to compare names and headers.
  static String normalize(String raw) {
    final lower = cleanName(raw).toLowerCase();
    final buf = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      buf.write(_accents[ch] ?? ch);
    }
    return buf.toString();
  }

  static const Map<String, String> _accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  static int _width(List<List<String>> rows) =>
      rows.fold(0, (w, r) => r.length > w ? r.length : w);
}
