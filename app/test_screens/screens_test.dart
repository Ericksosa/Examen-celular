// Renders every main screen to PNG (test_screens/out/) with the real fonts,
// light theme and sample data, to compare side by side with mocks/.
//
//   flutter test test_screens/screens_test.dart --update-goldens
//
// Not part of `flutter test` (it lives outside test/).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/app.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/preferences/preferences_repository.dart';
import 'package:examen_app/core/router/app_router.dart';
import 'package:examen_app/features/exams/data/exam_versions_repository.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/grading/data/submissions_repository.dart';
import 'package:examen_app/features/exams/domain/exam_enums.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/groups/data/student_file_picker.dart';
import 'package:examen_app/features/groups/presentation/student_import_screen.dart';
import 'package:examen_app/features/live_session/data/live_controller.dart';
import 'package:examen_app/features/live_session/domain/live_protocol.dart';
import 'package:examen_app/features/live_session/presentation/live_panel_screen.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/scanner/domain/bubble_classifier.dart';
import 'package:examen_app/features/scanner/domain/sheet_read_result.dart';
import 'package:examen_app/features/scanner/presentation/scan_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

class Seed {
  late String mathGroup;
  late String fractionsExam;
  late String readingExam;
}

Future<Seed> _seed(AppDatabase db) async {
  final s = Seed();
  await PreferencesRepository(db).setAll({
    Preferences.kOnboardingDone: 'true',
    Preferences.kTeacherName: 'Ana Rodríguez',
  });
  final groups = GroupsRepository(db);
  final exams = ExamsRepository(db);
  final questions = QuestionsRepository(db);

  s.mathGroup = await groups.createGroup(
    name: '3.º B',
    grade: 'Secundaria',
    subjectArea: 'Matemática',
    schoolYear: '2026–2027',
  );
  final science = await groups.createGroup(
    name: '5.º A',
    subjectArea: 'Ciencias',
    schoolYear: '2026–2027',
  );
  final english = await groups.createGroup(
    name: '2.º C',
    subjectArea: 'Inglés',
    schoolYear: '2026–2027',
  );
  final spanish = await groups.createGroup(
    name: '4.º A',
    subjectArea: 'Lengua Española',
    schoolYear: '2026–2027',
  );
  await groups.addStudents(s.mathGroup, [
    'Ana Pérez',
    'Bruno Díaz',
    'Camila Reyes',
    'Daniel Soto',
    'Elena Cruz',
    'Carla Martínez',
    'Félix Mora',
  ]);
  await groups.addStudents(science, ['Luis Gómez', 'María Rosario']);
  await groups.addStudents(english, ['Pedro Núñez']);
  await groups.addStudents(spanish, ['Rosa Peña']);

  final q1 = await questions.create(
    const QuestionDraft(
      type: QuestionType.multipleChoice,
      stem: '¿Qué fracción es equivalente a 2/4?',
      options: [
        QuestionOption(id: 'a', text: '1/2'),
        QuestionOption(id: 'b', text: '2/3'),
        QuestionOption(id: 'c', text: '3/4'),
        QuestionOption(id: 'd', text: '4/2'),
      ],
      correctOptionIds: {'a'},
    ),
  );
  final q2 = await questions.create(
    const QuestionDraft(
      type: QuestionType.trueFalse,
      stem: '3/5 es mayor que 1/2.',
      options: TrueFalseIds.options,
      correctOptionIds: {TrueFalseIds.trueId},
    ),
  );
  final q3 = await questions.create(
    const QuestionDraft(
      type: QuestionType.multipleChoice,
      stem: '¿Cuál es el productor en una cadena alimentaria?',
      options: [
        QuestionOption(id: 'a', text: 'La planta'),
        QuestionOption(id: 'b', text: 'El conejo'),
        QuestionOption(id: 'c', text: 'El águila'),
      ],
      correctOptionIds: {'a'},
    ),
  );
  await questions.create(
    const QuestionDraft(
      type: QuestionType.multipleChoice,
      stem: 'Elige el pasado de “go”.',
      options: [
        QuestionOption(id: 'a', text: 'went'),
        QuestionOption(id: 'b', text: 'goed'),
        QuestionOption(id: 'c', text: 'gone'),
      ],
      correctOptionIds: {'a'},
    ),
  );

  s.fractionsExam = await exams.createExam(
    groupId: s.mathGroup,
    title: 'Fracciones — unidad 3',
    instructions: 'Rellena la burbuja completa con lápiz.',
  );
  await exams.addQuestions(s.fractionsExam, [q1, q2]);
  await exams.setStatus(s.fractionsExam, ExamStatus.ready);
  // Seven corrected sheets, alternating versions.
  final plans = await ExamVersionsRepository(
    db,
    random: math.Random(4),
  ).sync(s.fractionsExam);
  final mathStudents = await groups.getStudents(s.mathGroup);
  const right = [
    [true, true],
    [true, false],
    [true, true],
    [false, true],
    [true, true],
    [false, false],
    [true, false],
  ];
  for (final (i, st) in mathStudents.indexed) {
    final plan = plans[i % plans.length];
    await SubmissionsRepository(db).saveScan(
      qr: SheetQrPayload(
        layoutId: 1,
        examId: s.fractionsExam,
        version: plan.version,
        studentId: st.id,
      ),
      answers: [
        for (final (q, k) in plan.answerKey.indexed)
          right[i][q] ? k.first : (k.first + 1) % 3,
      ],
    );
  }
  s.readingExam = await exams.createExam(
    groupId: spanish,
    title: 'Lectura comprensiva',
  );
  await exams.setStatus(s.readingExam, ExamStatus.ready);
  final eco = await exams.createExam(groupId: science, title: 'Ecosistemas');
  await exams.addQuestions(eco, [q3]);
  await exams.setStatus(eco, ExamStatus.graded);
  await exams.createExam(groupId: english, title: 'Verbos irregulares');
  return s;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    const fonts = 'assets/fonts';
    await _loadFont('Lexend', ['$fonts/Lexend-Variable.ttf']);
    await _loadFont('NotoSans', ['$fonts/NotoSans-Variable.ttf']);
    await _loadFont('NotoSansMath', ['$fonts/NotoSansMath-Regular.ttf']);
    final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
    await _loadFont('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    ]);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> shoot(
    WidgetTester tester,
    String name,
    String Function(Seed s) route, {
    Size size = const Size(390, 844),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.platformBrightnessTestValue = dark
        ? Brightness.dark
        : Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final db = AppDatabase(NativeDatabase.memory());
    final seed = (await tester.runAsync(() => _seed(db)))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const ExamenApp(),
      ),
    );
    await settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ExamenApp)),
    );
    final path = route(seed);
    if (path != AppRoutes.home) {
      container.read(appRouterProvider).go(path);
      await settle(tester);
    }
    await expectLater(
      find.byType(ExamenApp),
      matchesGoldenFile('out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  final screens = <String, String Function(Seed)>{
    'inicio': (_) => AppRoutes.home,
    'grupos': (_) => AppRoutes.groups,
    'grupo_detalle': (s) => AppRoutes.group(s.mathGroup),
    'grupo_importar': (s) => AppRoutes.groupImport(s.mathGroup),
    'grupo_nuevo': (_) => AppRoutes.groupNew,
    'examenes': (_) => AppRoutes.exams,
    'examen_nuevo': (_) => AppRoutes.examNew,
    'examen_editor': (s) => AppRoutes.exam(s.fractionsExam),
    'examen_vista_previa': (s) => AppRoutes.examPreview(s.fractionsExam),
    'versiones': (s) => AppRoutes.examVersions(s.fractionsExam),
    'imprimir': (s) => AppRoutes.examPrint(s.fractionsExam),
    'resultados': (s) => AppRoutes.examResults(s.fractionsExam),
    'examen_agregar_preguntas': (s) =>
        AppRoutes.examAddQuestions(s.fractionsExam),
    'banco': (_) => AppRoutes.questions,
    'pregunta_nueva': (_) => AppRoutes.questionNew,
    'informes': (_) => AppRoutes.reports,
    'configuracion': (_) => AppRoutes.settings,
    'planes': (_) => AppRoutes.plans,
    'cuenta': (_) => AppRoutes.account,
  };

  final only = Platform.environment['SCREENS']?.split(',');
  if (only == null || only.contains('aula')) {
    testWidgets('aula', (tester) async {
      tester.view.physicalSize = const Size(1280, 860) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      final seed = (await tester.runAsync(() => _seed(db)))!;
      final live = (await tester.runAsync(
        () => LiveController.start(
          db: db,
          examId: seed.fractionsExam,
          duration: const Duration(minutes: 45),
          allowBack: false,
          trueLabel: 'Verdadero',
          falseLabel: 'Falso',
          asset: null,
          port: 0,
        ),
      ))!;
      // Students in every state of the semaphore.
      final room = live.room;
      final now = DateTime.now();
      for (final s in room.roster) {
        room.join(
          token: room.token,
          listNumber: s.listNumber,
          platform: s.listNumber.isEven ? 'web' : 'app',
          now: now,
        );
      }
      for (final s in room.roster.take(5)) {
        room.approve(s.id, now);
        room.answer(s.id, 0, 1);
      }
      final ids = [for (final s in room.roster) s.id];
      room.answer(ids[0], 1, 0);
      room.event(ids[2], LiveEvent.blur, now.subtract(const Duration(seconds: 8)));
      room.event(ids[4], LiveEvent.hidden, now.subtract(const Duration(minutes: 1)));
      room.submit(ids[1], now);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.light(),
            debugShowCheckedModeBanner: false,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LivePanelScreen(examId: seed.fractionsExam, controller: live),
          ),
        ),
      );
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('out/aula.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() => live.server.stop());
      await tester.pump(const Duration(seconds: 1));
    });
  }
  if (only == null || only.contains('onboarding')) {
    testWidgets('onboarding', (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const ExamenApp(),
        ),
      );
      await settle(tester);
      await expectLater(
        find.byType(ExamenApp),
        matchesGoldenFile('out/onboarding_0.png'),
      );
      for (final step in [1, 2, 3]) {
        await tester.tap(find.text(step == 1 ? 'Empezar' : 'Continuar'));
        await settle(tester);
        if (step == 2) {
          await tester.enterText(find.byType(TextField), 'Ana Rodríguez');
          FocusManager.instance.primaryFocus?.unfocus();
          await settle(tester);
        }
        await expectLater(
          find.byType(ExamenApp),
          matchesGoldenFile('out/onboarding_$step.png'),
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
  if (only == null || only.contains('revision')) {
    testWidgets('revision', (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final fills = [
        for (var q = 0; q < 6; q++)
          [for (var o = 0; o < 4; o++) o == q % 4 ? 0.8 : 0.05],
      ];
      fills[2] = [0.8, 0.05, 0.78, 0.05];
      fills[4] = [0.05, 0.05, 0.05, 0.05];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          debugShowCheckedModeBanner: false,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScanReviewScreen(
            result: SheetReadResult(
              status: SheetReadStatus.ok,
              markersFound: const [0, 1, 2, 3],
              elapsed: const Duration(milliseconds: 140),
              qr: SheetQrPayload(
                layoutId: 1,
                examId: 'demo',
                version: ExamVersion.a,
                studentId: '14',
              ),
              answers: const BubbleClassifier().classify(fills),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('out/revision.png'),
      );
    });
  }
  if (only == null || only.contains('importar_preview')) {
    testWidgets('importar_preview', (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      final seed = (await tester.runAsync(() => _seed(db)))!;
      final csv = Uint8List.fromList(
        utf8.encode(
          [
            'N.º,Nombre',
            '1,Luisa Gómez',
            '2,Marco Peña',
            '3,Sara Díaz',
            '4,Tomás Ruiz',
            ',',
            '6,Ana Pérez',
          ].join('\n'),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.light(),
            debugShowCheckedModeBanner: false,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StudentImportScreen(
              groupId: seed.mathGroup,
              pickFile: () async =>
                  PickedStudentFile(name: 'lista_3B.csv', bytes: csv),
            ),
          ),
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Elegir archivo'));
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('out/importar_preview.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
  for (final e in screens.entries) {
    if (only != null && !only.contains(e.key)) continue;
    testWidgets(e.key, (tester) => shoot(tester, e.key, e.value));
  }
  if (only == null || only.contains('inicio_pc')) {
    testWidgets(
      'inicio_pc',
      (tester) => shoot(
        tester,
        'inicio_pc',
        (_) => AppRoutes.home,
        size: const Size(1280, 800),
      ),
    );
  }
}
