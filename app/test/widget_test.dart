import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/app.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/preferences/preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('app starts on Inicio in Spanish and navigates by section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => PreferencesRepository(db).set(Preferences.kOnboardingDone, 'true'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const ExamenApp(),
      ),
    );
    await settle(tester);

    expect(find.text('examen en celular'), findsOneWidget);
    expect(find.text('Todo guardado en el teléfono'), findsOneWidget);
    // No exams yet: the recents explain what the app is for.
    expect(
      find.text(
        'Aquí vas a crear, imprimir y corregir tus exámenes, incluso sin internet.',
      ),
      findsOneWidget,
    );

    // Bottom navigation with the five sections.
    for (final label in ['Inicio', 'Grupos', 'Exámenes', 'Banco', 'Informes']) {
      expect(find.bySemanticsLabel(label), findsWidgets);
    }

    await tester.tap(find.text('Grupos').last);
    await settle(tester);
    expect(find.text('Nuevo grupo'), findsOneWidget);

    await tester.tap(find.text('Informes').last);
    await settle(tester);
    expect(find.text('Calificaciones por grupo y período'), findsOneWidget);

    // Dispose the providers before the test ends (drift streams).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('first launch: onboarding saves the preferences', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const ExamenApp(),
      ),
    );
    await settle(tester);

    expect(find.text('Crea, imprime\ny corrige'), findsOneWidget);
    await tester.tap(find.text('Empezar'));
    await settle(tester);
    expect(find.text('Paso 1 de 3'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await settle(tester);
    expect(find.text('Paso 2 de 3'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ana Rodríguez');
    await tester.tap(find.text('Otro país'));
    await tester.tap(find.text('Continuar'));
    await settle(tester);
    await tester.tap(find.text('De 0 a 20'));
    await tester.tap(find.text('Empezar'));
    await settle(tester);

    final prefs = (await tester.runAsync(
      () => PreferencesRepository(db).get(),
    ))!;
    expect(prefs.onboardingDone, isTrue);
    expect(prefs.teacherName, 'Ana Rodríguez');
    expect(prefs.curriculumModuleId, 'generic');
    expect((prefs.gradeScale, prefs.passMark), (20.0, 14.0));
    expect(find.text('examen en celular'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
