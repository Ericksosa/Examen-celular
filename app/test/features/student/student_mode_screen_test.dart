import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:examen_app/features/ads/presentation/ad_slot.dart';
import 'package:examen_app/features/student/presentation/student_mode_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(VoidCallback onExit) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: StudentModeScreen(onExit: onExit),
);

void main() {
  testWidgets('student mode never builds an ad slot (CLAUDE.md rule 2)', (
    tester,
  ) async {
    await tester.pumpWidget(_app(() {}));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Unirme a un examen'), findsOneWidget);
    expect(find.byType(AdSlot), findsNothing);
  });

  testWidgets('a bad typed address shows an error and stays here', (
    tester,
  ) async {
    await tester.pumpWidget(_app(() {}));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'mailto:x');
    await tester.tap(find.text('Conectar'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Esa dirección no es válida'), findsOneWidget);
    expect(find.text('Unirme a un examen'), findsOneWidget);
  });

  testWidgets('"Soy maestro" goes back to the teacher side', (tester) async {
    var exited = false;
    await tester.pumpWidget(_app(() => exited = true));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Soy maestro'));
    expect(exited, isTrue);
  });
}
