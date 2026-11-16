import 'package:examen_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on the home screen in Spanish', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ExamenApp()));
    await tester.pumpAndSettle();

    expect(find.text('Examen en Celular'), findsOneWidget);
    expect(
      find.text(
        'Aquí vas a crear, imprimir y corregir tus exámenes, incluso sin internet.',
      ),
      findsOneWidget,
    );
  });
}
