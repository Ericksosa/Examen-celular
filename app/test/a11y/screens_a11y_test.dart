// PLAN 1.15 — accessibility of the real screens at phone width:
// no overflow with the system text at 200 %, tap targets of 48 px, labeled
// buttons and readable text contrast (Flutter's accessibility guidelines).
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/home/home_screen.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/exams/presentation/exam_editor_screen.dart';
import 'package:examen_app/features/exams/presentation/exam_preview_screen.dart';
import 'package:examen_app/features/exams/presentation/exams_list_screen.dart';
import 'package:examen_app/features/grading/presentation/exam_results_screen.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/groups/presentation/group_detail_screen.dart';
import 'package:examen_app/features/groups/presentation/groups_list_screen.dart';
import 'package:examen_app/features/print/presentation/print_screen.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:examen_app/features/question_bank/presentation/question_bank_screen.dart';
import 'package:examen_app/features/reports/presentation/reports_screen.dart';
import 'package:examen_app/features/settings/presentation/settings_screen.dart';
import 'package:examen_app/features/student/presentation/student_mode_screen.dart';
import 'package:examen_app/features/auth/presentation/account_screen.dart';
import 'package:examen_app/features/exams/presentation/exam_form_screen.dart';
import 'package:examen_app/features/exams/presentation/exam_versions_screen.dart';
import 'package:examen_app/features/groups/presentation/group_form_screen.dart';
import 'package:examen_app/features/groups/presentation/student_import_screen.dart';
import 'package:examen_app/features/live_session/presentation/live_panel_screen.dart';
import 'package:examen_app/features/question_bank/presentation/question_editor_screen.dart';
import 'package:examen_app/features/settings/presentation/onboarding_screen.dart';
import 'package:examen_app/features/subscription/presentation/plans_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(AppDatabase, String, String)> seed(WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final ids = (await tester.runAsync(() async {
      final groups = GroupsRepository(db);
      final groupId = await groups.createGroup(
        name: '4to B',
        grade: '4.º de Primaria',
        subjectArea: 'Matemática',
      );
      for (var i = 1; i <= 3; i++) {
        await groups.addStudent(groupId, 'Estudiante número $i');
      }
      final questions = QuestionsRepository(db);
      final q1 = await questions.create(
        const QuestionDraft(
          type: QuestionType.multipleChoice,
          stem: '¿Cuál es la capital de la República Dominicana?',
          options: [
            QuestionOption(id: 'a', text: 'Santo Domingo'),
            QuestionOption(id: 'b', text: 'Santiago de los Caballeros'),
          ],
          correctOptionIds: {'a'},
          defaultPoints: 2,
        ),
      );
      final exams = ExamsRepository(db);
      final id = await exams.createExam(
        groupId: groupId,
        title: 'Fracciones — unidad 3, primer parcial',
        instructions: 'Lee con calma.',
      );
      await exams.addQuestions(id, [q1]);
      return (groupId, id);
    }))!;
    return (db, ids.$1, ids.$2);
  }

  Widget app(AppDatabase db, Widget home) => ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  final screens = <String, Widget Function(String group, String exam)>{
    'Inicio': (_, _) => const HomeScreen(),
    'Grupos': (_, _) => const GroupsListScreen(),
    'Detalle de grupo': (g, _) => GroupDetailScreen(groupId: g),
    'Exámenes': (_, _) => const ExamsListScreen(),
    'Editor': (_, e) => ExamEditorScreen(examId: e),
    'Vista previa': (_, e) => ExamPreviewScreen(examId: e),
    'Impresión': (_, e) => PrintScreen(examId: e),
    'Resultados': (_, e) => ExamResultsScreen(examId: e),
    'Banco': (_, _) => const QuestionBankScreen(),
    'Informes': (_, _) => const ReportsScreen(),
    'Configuración': (_, _) => const SettingsScreen(),
    'Estudiante: unirse': (_, _) => StudentModeScreen(onExit: () {}),
    'Onboarding': (_, _) => const OnboardingScreen(),
    'Planes': (_, _) => const PlansScreen(),
    'Cuenta': (_, _) => const AccountScreen(),
    'Nuevo grupo': (_, _) => const GroupFormScreen(),
    'Editar grupo': (g, _) => GroupFormScreen(groupId: g),
    'Importar estudiantes': (g, _) => StudentImportScreen(groupId: g),
    'Nuevo examen': (_, _) => const ExamFormScreen(),
    'Editar examen': (_, e) => ExamFormScreen(examId: e),
    'Nueva pregunta': (_, _) => const QuestionEditorScreen(),
    'Versiones': (_, e) => ExamVersionsScreen(examId: e),
    'Modo Aula: configurar': (_, e) => LivePanelScreen(examId: e),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name: 200 % text, tap targets, labels, contrast', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The system text size, as a phone set to the largest size.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final (db, groupId, examId) = await seed(tester);

      await tester.pumpWidget(app(db, build(groupId, examId)));
      await settle(tester);

      // Overflow and layout errors fail the test by themselves.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
      // Unmount and let drift close its streams before the test ends.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
    });
  }
}
