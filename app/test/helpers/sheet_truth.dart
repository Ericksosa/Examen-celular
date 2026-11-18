import 'dart:convert';

import 'package:examen_app/features/print/domain/answer_sheet_layout.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/scanner/domain/bubble_classifier.dart';
import 'package:examen_app/features/scanner/domain/sheet_read_result.dart';

/// Ground truth for one fixture image.
///
/// JSON sidecar format (`<image>.json`):
/// ```json
/// {
///   "qr": {"examId": "demo", "version": "B", "studentId": "17"},
///   "answers": ["A", "", "BD", ...],   // 20 entries: filled letters
///   "erased":  ["", "C", "", ...],     // optional: half-erased letters
///   "notes": "free text"
/// }
/// ```
/// `"qr": null` means the QR is expected to be unreadable (e.g. covered).
class SheetTruth {
  SheetTruth({required this.qr, required this.answers, List<String>? erased})
    : erased = erased ?? List.filled(answers.length, '');

  factory SheetTruth.fromJson(Map<String, dynamic> json) {
    final qr = json['qr'] as Map<String, dynamic>?;
    return SheetTruth(
      qr: qr == null
          ? null
          : SheetQrPayload(
              layoutId: (qr['layoutId'] as int?) ?? 1,
              examId: qr['examId'] as String,
              version: ExamVersionCode.fromCode(qr['version'] as String)!,
              studentId: qr['studentId'] as String,
            ),
      answers: (json['answers'] as List).cast<String>(),
      erased: (json['erased'] as List?)?.cast<String>(),
    );
  }

  final SheetQrPayload? qr;
  final List<String> answers;
  final List<String> erased;

  Map<String, dynamic> toJson() => {
    'qr': qr == null
        ? null
        : {
            'examId': qr!.examId,
            'version': qr!.version.code,
            'studentId': qr!.studentId,
          },
    'answers': answers,
    'erased': erased,
  };

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

enum _TruthBubble { filled, empty, erased }

/// Comparison of one reading against its truth.
class SheetScore {
  SheetScore({required this.name, required this.result, required this.truth}) {
    if (!result.isOk) {
      bubblesTotal = truth.answers.length * 4;
      return;
    }
    qrOk = truth.qr == null ? result.qr == null : result.qr == truth.qr;
    // Read with another layout (QR lost): nothing comparable.
    if (result.answers.length != truth.answers.length) {
      qrOk = false;
      return;
    }
    for (var q = 0; q < truth.answers.length; q++) {
      final reading = result.answers[q];
      for (var o = 0; o < reading.bubbles.length; o++) {
        final letter = AnswerSheetLayout.optionLabels[o];
        final t = truth.answers[q].contains(letter)
            ? _TruthBubble.filled
            : truth.erased[q].contains(letter)
            ? _TruthBubble.erased
            : _TruthBubble.empty;
        final r = reading.bubbles[o];
        final ok = switch (t) {
          _TruthBubble.filled => r == BubbleState.filled,
          _TruthBubble.empty => r == BubbleState.empty,
          _TruthBubble.erased => r != BubbleState.filled,
        };
        bubblesTotal++;
        if (ok) bubblesOk++;
      }

      final expected = truth.answers[q];
      if (reading.isDoubtful) {
        flagged++;
        continue;
      }
      final readLetters = switch (reading.state) {
        QuestionState.answered =>
          AnswerSheetLayout.optionLabels[reading.selected!],
        _ => '',
      };
      if (readLetters != expected) {
        silentErrors++;
        silentDetails.add('P${q + 1}: leída "$readLetters", real "$expected"');
      }
    }
  }

  final String name;
  final SheetReadResult result;
  final SheetTruth truth;

  bool qrOk = false;
  int bubblesTotal = 0;
  int bubblesOk = 0;

  /// Questions sent to manual review.
  int flagged = 0;

  /// Questions read wrong without being flagged: the critical metric.
  int silentErrors = 0;
  final List<String> silentDetails = [];
}

/// Aggregates scores into a Markdown report section.
String accuracySection(String title, List<SheetScore> scores) {
  if (scores.isEmpty) {
    return '## $title\n\nSin imágenes.\n';
  }
  final found = scores.where((s) => s.result.isOk).length;
  final qr = scores.where((s) => s.qrOk).length;
  final total = scores.fold(0, (a, s) => a + s.bubblesTotal);
  final ok = scores.fold(0, (a, s) => a + s.bubblesOk);
  final flagged = scores.fold(0, (a, s) => a + s.flagged);
  final silent = scores.fold(0, (a, s) => a + s.silentErrors);
  final questions = scores.length * scores.first.truth.answers.length;
  final ms = scores.map((s) => s.result.elapsed.inMilliseconds).toList()
    ..sort();
  String pct(int a, int b) =>
      b == 0 ? '-' : '${(100 * a / b).toStringAsFixed(2)} %';

  final b = StringBuffer()
    ..writeln('## $title')
    ..writeln()
    ..writeln('| Métrica | Valor |')
    ..writeln('|---|---|')
    ..writeln('| Hojas | ${scores.length} |')
    ..writeln('| Hoja detectada | ${pct(found, scores.length)} |')
    ..writeln('| QR leído y correcto | ${pct(qr, scores.length)} |')
    ..writeln(
      '| **Burbujas bien leídas** | **${pct(ok, total)}** ($ok / $total) |',
    )
    ..writeln(
      '| Preguntas dudosas (a revisión) | ${pct(flagged, questions)} ($flagged) |',
    )
    ..writeln(
      '| **Errores silenciosos** (mal leídas y no marcadas) | **$silent** |',
    )
    ..writeln(
      '| Tiempo de lectura (mediana / máx.) | ${ms[ms.length ~/ 2]} ms / ${ms.last} ms |',
    )
    ..writeln()
    ..writeln(
      '| Imagen | Hoja | QR | Burbujas | Dudosas | Errores silenciosos | ms |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final s in scores) {
    b.writeln(
      '| ${s.name} | ${s.result.isOk ? 'sí' : 'NO (${s.result.markersFound.length} marcadores)'} '
      '| ${s.qrOk ? 'sí' : 'NO'} | ${s.bubblesOk}/${s.bubblesTotal} | ${s.flagged} '
      '| ${s.silentErrors}${s.silentDetails.isEmpty ? '' : ' (${s.silentDetails.join('; ')})'} '
      '| ${s.result.elapsed.inMilliseconds} |',
    );
  }
  return b.toString();
}
