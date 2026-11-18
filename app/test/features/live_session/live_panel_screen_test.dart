import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/live_session/data/live_controller.dart';
import 'package:examen_app/features/live_session/presentation/live_panel_screen.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('coming back from the background shows a warning', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // No wakelock plugin in tests.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/wakelock'),
      (_) async => null,
    );

    final db = AppDatabase(NativeDatabase.memory());
    final live = (await tester.runAsync(() async {
      final groups = GroupsRepository(db);
      final groupId = await groups.createGroup(name: '5A');
      await groups.addStudents(groupId, ['Ana']);
      final exams = ExamsRepository(db);
      final examId = await exams.createExam(groupId: groupId, title: 'Quiz');
      final q = await QuestionsRepository(db).create(
        const QuestionDraft(
          type: QuestionType.multipleChoice,
          stem: '¿2 + 2?',
          options: [
            QuestionOption(id: 'a', text: '4'),
            QuestionOption(id: 'b', text: '5'),
          ],
          correctOptionIds: {'a'},
        ),
      );
      await exams.addQuestions(examId, [q]);
      return LiveController.start(
        db: db,
        examId: examId,
        duration: const Duration(minutes: 30),
        allowBack: false,
        trueLabel: 'V',
        falseLabel: 'F',
        asset: null,
        port: 0,
      );
    }))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LivePanelScreen(examId: live.exam.id, controller: live),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('segundo plano'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(
      find.textContaining('La app estuvo en segundo plano'),
      findsOneWidget,
    );

    await tester.tap(find.text('Entendido'));
    await tester.pump();
    expect(find.textContaining('segundo plano'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => live.server.stop());
    await tester.runAsync(db.close);
  });
}
