import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Builds a minimal but valid .xlsx in memory for tests.
///
/// Strings go to sharedStrings (as Excel does) unless [inlineStrings];
/// `num` values are written as numbers; `null` leaves the cell out.
/// [extraFirstSheet] adds an empty sheet before the data one.
Uint8List buildXlsx(
  List<List<Object?>> rows, {
  bool inlineStrings = false,
  bool extraFirstSheet = false,
}) {
  String esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  String col(int i) {
    var n = i + 1;
    var s = '';
    while (n > 0) {
      s = String.fromCharCode(65 + (n - 1) % 26) + s;
      n = (n - 1) ~/ 26;
    }
    return s;
  }

  final shared = <String>[];
  final sheet = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<sheetData>',
  );
  for (final (r, row) in rows.indexed) {
    sheet.write('<row r="${r + 1}">');
    for (final (c, v) in row.indexed) {
      if (v == null) continue;
      final ref = '${col(c)}${r + 1}';
      if (v is num) {
        sheet.write('<c r="$ref"><v>$v</v></c>');
      } else if (inlineStrings) {
        sheet.write(
          '<c r="$ref" t="inlineStr"><is><t>${esc('$v')}</t></is></c>',
        );
      } else {
        shared.add('$v');
        sheet.write('<c r="$ref" t="s"><v>${shared.length - 1}</v></c>');
      }
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData></worksheet>');

  const emptySheet =
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetData/></worksheet>';
  final sheets = [if (extraFirstSheet) emptySheet, sheet.toString()];

  final zip = Archive()
    ..addFile(
      ArchiveFile.string(
        'xl/workbook.xml',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            '<sheets>${[for (var i = 0; i < sheets.length; i++) '<sheet name="Hoja${i + 1}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}</sheets>'
            '</workbook>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '${[for (var i = 0; i < sheets.length; i++) '<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>'].join()}'
            '</Relationships>',
      ),
    );
  for (final (i, s) in sheets.indexed) {
    zip.addFile(ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', s));
  }
  if (shared.isNotEmpty) {
    zip.addFile(
      ArchiveFile.string(
        'xl/sharedStrings.xml',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
            '${shared.map((s) => '<si><t>${esc(s)}</t></si>').join()}</sst>',
      ),
    );
  }
  return ZipEncoder().encodeBytes(zip);
}
