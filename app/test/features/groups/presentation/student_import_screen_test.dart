import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/groups/data/student_file_picker.dart';
import 'package:examen_app/features/groups/presentation/student_import_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('preview, discarded report and import', (tester) async {
    // Tall enough to show the mapping form, the report and the preview.
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = GroupsRepository(db);
    final groupId = (await tester.runAsync(() async {
      final id = await repo.createGroup(name: '4to B');
      await repo.addStudent(id, 'Pedro');
      return id;
    }))!;

    // Latin-1 with ";" as Excel in Spanish saves it: one blank row, one
    // duplicate of a row in the file and one of a student already in the group.
    final csv = Uint8List.fromList(
      latin1.encode(
        'No.;Nombre\r\n2;Luis Núñez\r\n1;Ana Peña\r\n;\r\n4;ana peña\r\n5;PEDRO\r\n',
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/import',
          builder: (_, _) => StudentImportScreen(
            groupId: groupId,
            pickFile: () async =>
                PickedStudentFile(name: 'lista.csv', bytes: csv),
          ),
        ),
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
    router.push('/import');
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    await tester.tap(find.text('Elegir archivo'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('2 listos'), findsOneWidget);
    expect(find.text('3 descartados'), findsOneWidget);
    // Numbering continues after the student already in the group.
    expect(
      tester.getTopLeft(find.text('Ana Peña')).dy,
      lessThan(tester.getTopLeft(find.text('Luis Núñez')).dy),
    );
    final preview = find.byKey(StudentImportScreen.previewKey);
    expect(
      find.descendant(of: preview, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: preview, matching: find.text('3')),
      findsOneWidget,
    );
    // Discarded rows at the end of the table, with the reason.
    expect(find.text('Fila 4 vacía'), findsOneWidget);
    expect(find.text('ana peña · duplicada'), findsOneWidget);
    expect(find.text('PEDRO · duplicada'), findsOneWidget);

    await tester.ensureVisible(find.text('Importar 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar 2'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.text('Se importaron 2 estudiantes.'), findsOneWidget);
    final students = (await tester.runAsync(() => repo.getStudents(groupId)))!;
    expect(
      [for (final s in students) '${s.listNumber} ${s.name}'],
      ['1 Pedro', '2 Ana Peña', '3 Luis Núñez'],
    );

    await tester.runAsync(db.close);
  });

  test('columnLetter', () {
    expect(columnLetter(0), 'A');
    expect(columnLetter(25), 'Z');
    expect(columnLetter(26), 'AA');
    expect(columnLetter(27), 'AB');
  });
}
