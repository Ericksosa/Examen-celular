import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/exams/presentation/exam_editor_screen.dart';
import 'package:examen_app/features/exams/presentation/exam_preview_screen.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(AppDatabase, String)> seed(WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final examId = (await tester.runAsync(() async {
      final groupId = await GroupsRepository(db).createGroup(name: '4to B');
      final questions = QuestionsRepository(db);
      final q1 = await questions.create(
        const QuestionDraft(
          type: QuestionType.multipleChoice,
          stem: '¿Capital de RD?',
          options: [
            QuestionOption(id: 'a', text: 'Santo Domingo'),
            QuestionOption(id: 'b', text: 'Santiago'),
          ],
          correctOptionIds: {'a'},
          defaultPoints: 2,
        ),
      );
      final q2 = await questions.create(
        const QuestionDraft(
          type: QuestionType.trueFalse,
          stem: 'El sol es una estrella',
          options: TrueFalseIds.options,
          correctOptionIds: {TrueFalseIds.trueId},
          defaultPoints: 1.5,
        ),
      );
      final exams = ExamsRepository(db);
      final id = await exams.createExam(
        groupId: groupId,
        title: 'Parcial 1',
        instructions: 'Lee con calma.',
      );
      await exams.addQuestions(id, [q1, q2]);
      return id;
    }))!;
    return (db, examId);
  }

  Widget app(AppDatabase db, Widget home) => ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
  }

  testWidgets('editor lists questions in order with the total', (tester) async {
    final (db, examId) = await seed(tester);
    await tester.pumpWidget(app(db, ExamEditorScreen(examId: examId)));
    await settle(tester);

    expect(find.text('Preguntas'), findsWidgets);
    expect(find.text('Parcial 1'), findsOneWidget);
    expect(find.text('2 preguntas'), findsOneWidget);
    expect(find.text('3.5 pts'), findsOneWidget);
    expect(find.text('Selección múltiple · 2 pts'), findsOneWidget);
    expect(find.text('Verdadero / falso · 1.5 pts'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('¿Capital de RD?', findRichText: true)).dy,
      lessThan(
        tester
            .getTopLeft(find.text('El sol es una estrella', findRichText: true))
            .dy,
      ),
    );

    // Dispose the providers (and their drift streams). The in-memory
    // database is not closed: closing it under the fake clock hangs.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('preview shows instructions, lettered options and V/F', (
    tester,
  ) async {
    final (db, examId) = await seed(tester);
    await tester.pumpWidget(app(db, ExamPreviewScreen(examId: examId)));
    await settle(tester);

    expect(find.text('Lee con calma.'), findsOneWidget);
    expect(find.text('Santo Domingo', findRichText: true), findsOneWidget);
    expect(find.text('Verdadero', findRichText: true), findsOneWidget);
    expect(find.text('Falso', findRichText: true), findsOneWidget);
    expect(find.text('A) '), findsNWidgets(2));
    expect(find.text('(2 pts)'), findsOneWidget);
    expect(find.text('(1.5 pts)'), findsOneWidget);

    // Dispose the providers (and their drift streams). The in-memory
    // database is not closed: closing it under the fake clock hangs.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
