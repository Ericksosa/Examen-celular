import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/widgets/design_system.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:examen_app/features/question_bank/presentation/question_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('shows validation errors, then saves a valid question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    String? popped;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  popped = await context.push<String>('/edit'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(path: '/edit', builder: (_, _) => const QuestionEditorScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp.router(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Saving an empty question lists what is missing.
    await tester.tap(find.widgetWithText(AppButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe el enunciado.'), findsOneWidget);
    expect(find.text('Hay opciones vacías.'), findsOneWidget);
    expect(find.text('Marca al menos una respuesta correcta.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('stem')),
      '¿Cuánto es **2 × 3**?',
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Quitar opción').last);
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const Key('option_0')), '6');
    await tester.enterText(find.byKey(const Key('option_1')), '5');
    await tester.tap(find.byKey(const Key('correct_0')));
    await tester.pumpAndSettle();
    // Markup preview shows the plain text.
    expect(find.text('¿Cuánto es 2 × 3?', findRichText: true), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Guardar'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    expect(popped, isNotNull);
    final q = (await tester.runAsync(
      () => QuestionsRepository(db).getQuestion(popped!),
    ))!;
    final draft = QuestionsRepository.toDraft(q);
    expect(draft.stem, '¿Cuánto es **2 × 3**?');
    expect(draft.options.map((o) => o.text), ['6', '5']);
    expect(draft.correctOptionIds, {draft.options.first.id});
    expect(draft.type, QuestionType.multipleChoice);

    await tester.runAsync(db.close);
  });
}
