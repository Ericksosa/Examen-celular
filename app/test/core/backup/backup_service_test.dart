import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/backup/backup_service.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/preferences/preferences_repository.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<AppDatabase> seeded() async {
    final db = AppDatabase(NativeDatabase.memory());
    final groups = GroupsRepository(db);
    final g = await groups.createGroup(name: '5A');
    await groups.addStudents(g, ['Ana Pérez', 'Beto']);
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
    final e = await ExamsRepository(db).createExam(groupId: g, title: 'Quiz');
    await ExamsRepository(db).addQuestions(e, [q]);
    await PreferencesRepository(db).set(Preferences.kTeacherName, 'Erick');
    return db;
  }

  test('export then restore on another device gives the same data', () async {
    final a = await seeded();
    addTearDown(a.close);
    final bytes = await BackupService(a).export();
    expect(BackupService(a).peek(bytes)['students'], 2);

    final b = AppDatabase(NativeDatabase.memory());
    addTearDown(b.close);
    await GroupsRepository(b).createGroup(name: 'Se borra');
    await BackupService(b).restore(bytes);

    final groups = await b.select(b.groups).get();
    expect([for (final g in groups) g.name], ['5A']);
    final students = await b.select(b.students).get();
    expect([for (final s in students) s.name]..sort(), ['Ana Pérez', 'Beto']);
    final items = await ExamsRepository(
      b,
    ).getItems((await b.select(b.exams).getSingle()).id);
    expect(items.single.question.stem, '¿2 + 2?');
    expect((await PreferencesRepository(b).get()).teacherName, 'Erick');
    expect(
      (await b.select(b.exams).getSingle()).createdAt,
      (await a.select(a.exams).getSingle()).createdAt,
    );
  });

  test('a file that is not a backup is rejected and changes nothing', () async {
    final db = await seeded();
    addTearDown(db.close);
    expect(
      () => BackupService(db).restore(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    expect(await db.select(db.groups).get(), hasLength(1));
  });
}
