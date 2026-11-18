import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'v5 database (before versions and preferences) upgrades to v8',
    () async {
      final dir = Directory.systemTemp.createTempSync('migration');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/db.sqlite');

      // Build a v5 database: current schema minus what v6 added.
      final v6 = AppDatabase(NativeDatabase(file));
      final groupId = await GroupsRepository(v6).createGroup(name: '5A');
      final examId = await ExamsRepository(
        v6,
      ).createExam(groupId: groupId, title: 'Parcial');
      for (final sql in [
        'DROP TABLE integrity_events',
        'DROP TABLE live_sessions',
        'DROP TABLE submissions',
        'DROP TABLE exam_versions',
        'DROP TABLE app_preferences',
        'ALTER TABLE exams DROP COLUMN shuffle_questions',
        'ALTER TABLE exams DROP COLUMN shuffle_options',
        'ALTER TABLE exam_questions DROP COLUMN pinned',
        'ALTER TABLE exam_questions DROP COLUMN voided',
        'PRAGMA user_version = 5',
      ]) {
        await v6.customStatement(sql);
      }
      await v6.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final exam = await ExamsRepository(db).getExam(examId);
      expect(exam!.title, 'Parcial');
      expect(exam.shuffleQuestions, isTrue);
      expect(exam.shuffleOptions, isTrue);
      expect(await db.select(db.examVersions).get(), isEmpty);
      expect(await db.select(db.appPreferences).get(), isEmpty);
    },
  );

  test(
    'v7 database (installed before voiding and scan images) upgrades',
    () async {
      final dir = Directory.systemTemp.createTempSync('migration7');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/db.sqlite');
      final v8 = AppDatabase(NativeDatabase(file));
      final groupId = await GroupsRepository(v8).createGroup(name: '5A');
      await ExamsRepository(v8).createExam(groupId: groupId, title: 'P');
      for (final sql in [
        'ALTER TABLE exam_questions DROP COLUMN voided',
        'ALTER TABLE submissions DROP COLUMN scan_image',
        'PRAGMA user_version = 7',
      ]) {
        await v8.customStatement(sql);
      }
      await v8.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final cols = [
        for (final r
            in await db.customSelect('PRAGMA table_info(submissions)').get())
          r.read<String>('name'),
      ];
      expect(cols, contains('scan_image'));
      final eq = [
        for (final r
            in await db.customSelect('PRAGMA table_info(exam_questions)').get())
          r.read<String>('name'),
      ];
      expect(eq, contains('voided'));
    },
  );
}
