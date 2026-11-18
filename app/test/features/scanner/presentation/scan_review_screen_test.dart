import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/scanner/domain/bubble_classifier.dart';
import 'package:examen_app/features/scanner/domain/sheet_read_result.dart';
import 'package:examen_app/features/scanner/presentation/scan_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SheetReadResult result({SheetQrPayload? qr}) {
    final fills = [
      for (var q = 0; q < 20; q++)
        [for (var o = 0; o < 4; o++) o == q % 4 ? 0.8 : 0.05],
    ];
    fills[1] = [0.8, 0.05, 0.78, 0.05]; // double mark
    fills[2] = [0.05, 0.35, 0.05, 0.05]; // faint
    return SheetReadResult(
      status: SheetReadStatus.ok,
      markersFound: const [0, 1, 2, 3],
      elapsed: const Duration(milliseconds: 140),
      qr: qr,
      answers: const BubbleClassifier().classify(fills),
    );
  }

  Widget app(SheetReadResult r) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ScanReviewScreen(result: r),
  );

  testWidgets('shows QR data, doubtful count and reasons', (tester) async {
    await tester.pumpWidget(
      app(
        result(
          qr: SheetQrPayload(
            layoutId: 1,
            examId: 'demo',
            version: ExamVersion.b,
            studentId: '17',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estudiante 17'), findsOneWidget);
    expect(find.text('Versión B · leída en 140 ms'), findsOneWidget);
    expect(find.text('1 de 2 por revisar'), findsOneWidget);
    expect(
      find.text(
        'La pregunta 2 tiene dos marcas. Toca la que vale o déjala en '
        'blanco: nunca se cuenta sola.',
      ),
      findsOneWidget,
    );
    expect(find.text('DUDOSA'), findsNWidgets(2));
  });

  testWidgets('warns when the QR is missing', (tester) async {
    await tester.pumpWidget(app(result()));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No se pudo leer el código QR. Tendrás que indicar el estudiante a mano.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping a bubble corrects the question', (tester) async {
    await tester.pumpWidget(app(result()));
    await tester.pumpAndSettle();

    // Question 2 (double mark): pick C.
    final row2 = find.ancestor(of: find.text('2'), matching: find.byType(Row));
    await tester.tap(find.descendant(of: row2.first, matching: find.text('C')));
    await tester.pumpAndSettle();

    expect(find.text('Corregida a mano'), findsOneWidget);
    // Next doubtful question: the faint mark of question 3.
    expect(find.text('DUDOSA'), findsOneWidget);
    expect(find.text('2 de 2 por revisar'), findsOneWidget);
  });
}
