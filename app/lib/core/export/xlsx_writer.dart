import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// One worksheet: a name and rows of cells (String or num; null = empty).
class XlsxSheet {
  const XlsxSheet({required this.name, required this.rows});

  final String name;
  final List<List<Object?>> rows;
}

/// Minimal .xlsx writer (Office Open XML), the counterpart of `XlsxReader`:
/// text and numbers, first row in bold, nothing else. Pure Dart, no new
/// dependency (`archive` already comes with `pdf`). Opens in Excel, Google
/// Sheets and LibreOffice.
class XlsxWriter {
  const XlsxWriter();

  Uint8List write(List<XlsxSheet> sheets) {
    final archive = Archive();
    void add(String path, String xml) {
      final bytes = utf8.encode(xml);
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    }

    final names = <String>[];
    for (final s in sheets) {
      var name = s.name.replaceAll(RegExp(r'[\/?*\[\]:]'), ' ').trim();
      if (name.isEmpty) name = 'Hoja';
      if (name.length > 31) name = name.substring(0, 31);
      var unique = name;
      for (var i = 2; names.contains(unique); i++) {
        unique = '${name.substring(0, name.length.clamp(0, 28))} $i';
      }
      names.add(unique);
    }

    add('[Content_Types].xml', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
${[for (var i = 1; i <= sheets.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join('\n')}
</Types>''');
    add('_rels/.rels', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''');
    add('xl/workbook.xml', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets>
${[for (var i = 0; i < names.length; i++) '<sheet name="${_esc(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join('\n')}
</sheets>
</workbook>''');
    add('xl/_rels/workbook.xml.rels', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
${[for (var i = 1; i <= sheets.length; i++) '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>'].join('\n')}
<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''');
    add('xl/styles.xml', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>
<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>
<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>
<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>
</styleSheet>''');

    for (final (i, sheet) in sheets.indexed) {
      final rows = StringBuffer();
      for (final (r, row) in sheet.rows.indexed) {
        rows.write('<row r="${r + 1}">');
        for (final (c, value) in row.indexed) {
          if (value == null) continue;
          final ref = '${columnName(c)}${r + 1}';
          final style = r == 0 ? ' s="1"' : '';
          if (value is num && value.isFinite) {
            rows.write('<c r="$ref"$style><v>$value</v></c>');
          } else {
            rows.write(
              '<c r="$ref" t="inlineStr"$style><is><t xml:space="preserve">'
              '${_esc('$value')}</t></is></c>',
            );
          }
        }
        rows.write('</row>');
      }
      add('xl/worksheets/sheet${i + 1}.xml', '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<sheetData>$rows</sheetData>
</worksheet>''');
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// 0 → A, 25 → Z, 26 → AA.
  static String columnName(int index) {
    var n = index + 1;
    final out = StringBuffer();
    while (n > 0) {
      final m = (n - 1) % 26;
      out.write(String.fromCharCode(65 + m));
      n = (n - 1) ~/ 26;
    }
    return out.toString().split('').reversed.join();
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      // Control characters are not valid in XML 1.0.
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
}
