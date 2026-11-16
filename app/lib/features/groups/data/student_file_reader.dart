import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:xml/xml.dart' show XmlException;

import 'xlsx_reader.dart';

/// The file could not be read as .xlsx or .csv.
class StudentFileException implements Exception {
  const StudentFileException(this.message);

  final String message;

  @override
  String toString() => 'StudentFileException: $message';
}

/// Reads a student list (.xlsx or .csv) into raw string rows. Pure Dart, so
/// it runs on every platform, web included, without internet.
class StudentFileReader {
  const StudentFileReader();

  /// Rows of the first non-empty sheet (xlsx) or of the file (csv).
  /// Trailing blank rows are dropped.
  List<List<String>> read(Uint8List bytes, String fileName) {
    final name = fileName.toLowerCase();
    final List<List<String>> rows;
    if (name.endsWith('.xlsx')) {
      rows = readXlsx(bytes);
    } else if (name.endsWith('.csv') || name.endsWith('.txt')) {
      rows = readCsv(bytes);
    } else {
      throw StudentFileException('unsupported file type: $fileName');
    }
    var end = rows.length;
    while (end > 0 && rows[end - 1].every((c) => c.trim().isEmpty)) {
      end--;
    }
    return rows.sublist(0, end);
  }

  List<List<String>> readXlsx(Uint8List bytes) {
    try {
      return const XlsxReader().read(bytes);
    } on FormatException catch (e) {
      throw StudentFileException('invalid xlsx: ${e.message}');
    } on XmlException catch (e) {
      throw StudentFileException('invalid xlsx: $e');
    }
  }

  List<List<String>> readCsv(Uint8List bytes) {
    final text = decodeText(bytes);
    if (text.trim().isEmpty) return const [];
    // Blank lines are kept so row numbers in the report match the file.
    final rows = Csv(
      fieldDelimiter: detectDelimiter(text),
      autoDetect: false,
      skipEmptyLines: false,
    ).decode(text);
    return [
      for (final r in rows) [for (final c in r) '$c'],
    ];
  }

  /// UTF-8 (with or without BOM); falls back to Latin-1, which is what Excel
  /// on Windows often uses when saving "CSV" in Spanish.
  static String decodeText(Uint8List bytes) {
    var b = bytes;
    if (b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) {
      b = Uint8List.sublistView(b, 3);
    }
    try {
      return utf8.decode(b);
    } on FormatException {
      return latin1.decode(b);
    }
  }

  /// `;` is common in Spanish-locale Excel exports, where `,` is the decimal
  /// separator. Picks the most frequent of `;`, `,`, tab in the first line.
  static String detectDelimiter(String text) {
    final firstLine = text
        .split('\n')
        .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
    var best = ',';
    var bestCount = 0;
    for (final d in const [';', ',', '\t']) {
      final count = d.allMatches(firstLine).length;
      if (count > bestCount) {
        best = d;
        bestCount = count;
      }
    }
    return best;
  }
}
