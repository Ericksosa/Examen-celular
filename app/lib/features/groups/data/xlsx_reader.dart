import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Minimal .xlsx (Office Open XML) reader: cell values as text, nothing else.
///
/// We read xlsx ourselves because `package:excel` pins an `xml` version that
/// is incompatible with `package:pdf`. `archive` and `xml` already come with
/// `pdf`, so this adds no new third-party code. Pure Dart: works on web.
class XlsxReader {
  const XlsxReader();

  /// Rows of the first sheet (in workbook order) that has any value.
  /// Row and column positions match Excel: gaps become blank cells/rows.
  /// Throws [FormatException] if the bytes are not a readable xlsx.
  List<List<String>> read(Uint8List bytes) {
    final Archive zip;
    try {
      zip = ZipDecoder().decodeBytes(bytes);
    } catch (e) {
      throw FormatException('not a zip file: $e');
    }
    XmlDocument doc(String path) {
      final file = zip.findFile(path);
      final data = file?.readBytes();
      if (data == null) throw FormatException('missing $path');
      return XmlDocument.parse(utf8.decode(data, allowMalformed: true));
    }

    final shared = zip.findFile('xl/sharedStrings.xml') == null
        ? const <String>[]
        : [
            for (final si in doc(
              'xl/sharedStrings.xml',
            ).findAllElements('si', namespaceUri: '*'))
              _text(si),
          ];

    for (final path in _sheetPaths(doc)) {
      if (zip.findFile(path) == null) continue;
      final rows = _readSheet(doc(path), shared);
      if (rows.any((r) => r.any((c) => c.trim().isNotEmpty))) return rows;
    }
    return const [];
  }

  /// Sheet XML paths in workbook order, resolved through the relationships.
  List<String> _sheetPaths(XmlDocument Function(String) doc) {
    final rels = <String, String>{
      for (final r in doc(
        'xl/_rels/workbook.xml.rels',
      ).findAllElements('Relationship', namespaceUri: '*'))
        r.getAttribute('Id') ?? '': r.getAttribute('Target') ?? '',
    };
    return [
      for (final sheet in doc(
        'xl/workbook.xml',
      ).findAllElements('sheet', namespaceUri: '*'))
        if (rels[_attr(sheet, 'id')] case final target?)
          target.startsWith('/') ? target.substring(1) : 'xl/$target',
    ];
  }

  List<List<String>> _readSheet(XmlDocument sheet, List<String> shared) {
    final rows = <List<String>>[];
    for (final row in sheet.findAllElements('row', namespaceUri: '*')) {
      final r = int.tryParse(row.getAttribute('r') ?? '');
      final index = r != null ? r - 1 : rows.length;
      while (rows.length < index) {
        rows.add(<String>[]);
      }
      final cells = <String>[];
      for (final c in row.findElements('c', namespaceUri: '*')) {
        final col = _column(c.getAttribute('r')) ?? cells.length;
        while (cells.length < col) {
          cells.add('');
        }
        cells.add(_cellValue(c, shared));
      }
      if (index < rows.length) {
        rows[index] = cells;
      } else {
        rows.add(cells);
      }
    }
    return rows;
  }

  String _cellValue(XmlElement c, List<String> shared) {
    final v = c.getElement('v', namespaceUri: '*')?.innerText ?? '';
    switch (c.getAttribute('t')) {
      case 's':
        final i = int.tryParse(v);
        return i != null && i >= 0 && i < shared.length ? shared[i] : '';
      case 'inlineStr':
        final inline = c.getElement('is', namespaceUri: '*');
        return inline == null ? '' : _text(inline);
      case 'str':
        return v;
      case 'b':
        return v == '1' ? 'TRUE' : 'FALSE';
      case 'e':
        return '';
      default:
        final n = double.tryParse(v);
        if (n != null && n == n.truncateToDouble() && n.abs() < 1e15) {
          return '${n.toInt()}';
        }
        return v;
    }
  }

  /// Text of a string item: plain `<t>` or rich-text runs, without phonetic
  /// hints (`<rPh>`).
  static String _text(XmlElement item) => item.descendantElements
      .where((e) => e.localName == 't' && e.parentElement?.localName != 'rPh')
      .map((e) => e.innerText)
      .join();

  /// Column index of a cell reference: "A1" → 0, "AB12" → 27.
  static int? _column(String? ref) {
    if (ref == null) return null;
    var n = 0;
    var letters = 0;
    for (final unit in ref.codeUnits) {
      if (unit >= 65 && unit <= 90) {
        n = n * 26 + (unit - 64);
        letters++;
      } else {
        break;
      }
    }
    return letters == 0 ? null : n - 1;
  }

  /// `r:id` regardless of the namespace prefix.
  static String? _attr(XmlElement e, String local) {
    for (final a in e.attributes) {
      if (a.name.local == local && a.name.prefix != null) return a.value;
    }
    return null;
  }
}
