// Scanner accuracy on fixture images. Writes build/scanner_accuracy_report.md.
//
// Set DUMP_SHEETS=1 to also save the synthetic photos and their
// perspective-corrected versions to build/synthetic_sheets/ for inspection.
import 'dart:convert';
import 'dart:io';

import 'package:examen_app/features/scanner/domain/sheet_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/sheet_truth.dart';
import '../../../helpers/synthetic_sheets.dart';

const int syntheticCount = 40;
const String realDir = 'test/fixtures/sheets/real';

/// Real photos are only enforced once there are enough of them.
const int realMinForAssert = 30;

void main() {
  final reader = SheetReader();
  final dump = Platform.environment['DUMP_SHEETS'] == '1';
  final synthetic = <SheetScore>[];
  final real = <SheetScore>[];

  test('synthetic sheets', () {
    final sheets = SyntheticSheetGenerator().generate(syntheticCount);
    final outDir = Directory('build/synthetic_sheets');
    if (dump) outDir.createSync(recursive: true);
    for (final s in sheets) {
      final result = reader.readEncoded(s.jpeg, debugImage: dump);
      synthetic.add(SheetScore(name: s.name, result: result, truth: s.truth));
      if (dump) {
        File('${outDir.path}/${s.name}.jpg').writeAsBytesSync(s.jpeg);
        File(
          '${outDir.path}/${s.name}.json',
        ).writeAsStringSync(s.truth.toPrettyJson());
        if (result.debugWarpedPng != null) {
          File(
            '${outDir.path}/${s.name}_warped.png',
          ).writeAsBytesSync(result.debugWarpedPng!);
        }
      }
    }

    final total = synthetic.fold(0, (a, s) => a + s.bubblesTotal);
    final ok = synthetic.fold(0, (a, s) => a + s.bubblesOk);
    final silent = synthetic.fold(0, (a, s) => a + s.silentErrors);
    expect(
      synthetic.every((s) => s.result.isOk),
      isTrue,
      reason: 'sheet not found',
    );
    expect(ok / total, greaterThanOrEqualTo(0.99), reason: 'bubble accuracy');
    expect(silent, 0, reason: 'silent errors');
    // Severely crumpled sheets may lose the QR; the review screen then asks
    // the teacher for the student. Everything else must read it.
    final normal = synthetic.where((s) => !s.name.contains('crumpled_heavy'));
    expect(
      normal.where((s) => s.qrOk).length / normal.length,
      greaterThanOrEqualTo(0.95),
      reason: 'QR read rate (excluding heavily crumpled)',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('real photos', () {
    final dir = Directory(realDir);
    final images = dir.existsSync()
        ? (dir
              .listSync()
              .whereType<File>()
              .where(
                (f) => RegExp(
                  r'\.(jpe?g|png)$',
                  caseSensitive: false,
                ).hasMatch(f.path),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path)))
        : <File>[];
    for (final img in images) {
      final sidecar = File(img.path.replaceFirst(RegExp(r'\.[^.]+$'), '.json'));
      if (!sidecar.existsSync()) continue;
      final truth = SheetTruth.fromJson(
        jsonDecode(sidecar.readAsStringSync()) as Map<String, dynamic>,
      );
      final result = reader.readEncoded(img.readAsBytesSync());
      real.add(
        SheetScore(
          name: img.uri.pathSegments.last,
          result: result,
          truth: truth,
        ),
      );
    }
    if (real.length >= realMinForAssert) {
      final total = real.fold(0, (a, s) => a + s.bubblesTotal);
      final ok = real.fold(0, (a, s) => a + s.bubblesOk);
      expect(ok / total, greaterThanOrEqualTo(0.99));
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  tearDownAll(() {
    final report = StringBuffer()
      ..writeln('# Reporte de exactitud del escáner')
      ..writeln()
      ..writeln(
        'Generado por `flutter test test/features/scanner/domain/sheet_reader_accuracy_test.dart`.',
      )
      ..writeln()
      ..writeln(
        '- **Burbujas bien leídas:** marcadas leídas como marcadas, vacías como vacías; una borrada a medias cuenta como bien si no se lee como marcada.',
      )
      ..writeln(
        '- **Errores silenciosos:** preguntas leídas mal **sin** marcarse como dudosas. Es la métrica crítica: una dudosa la revisa el maestro, un error silencioso no.',
      )
      ..writeln()
      ..writeln(
        accuracySection(
          'Hojas sintéticas ($syntheticCount, semilla fija)',
          synthetic,
        ),
      )
      ..writeln()
      ..writeln(accuracySection('Fotos reales ($realDir)', real));
    if (real.isNotEmpty && real.length < realMinForAssert) {
      report.writeln(
        '\n> Hay ${real.length} fotos reales; la meta de 99 % se exige a partir de $realMinForAssert.',
      );
    }
    final file = File('build/scanner_accuracy_report.md')
      ..createSync(recursive: true);
    file.writeAsStringSync(report.toString());
  });
}
