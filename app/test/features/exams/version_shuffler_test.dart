import 'dart:math' as math;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/exams/data/exam_versions_repository.dart';
import 'package:examen_app/features/exams/data/exams_repository.dart';
import 'package:examen_app/features/exams/domain/version_shuffler.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

List<ShuffleQuestion> _questions(int n, {Set<int> pinned = const {}}) => [
  for (var i = 0; i < n; i++)
    ShuffleQuestion(
      id: 'q$i',
      optionIds: ['q$i-a', 'q$i-b', 'q$i-c', 'q$i-d'],
      correctOptionIds: {'q$i-${'abcd'[i % 4]}'},
      pinned: pinned.contains(i),
    ),
];

void main() {
  group('VersionShuffler', () {
    const all = ShuffleSettings();

    test('same seed and questions give the same version', () {
      final q = _questions(20);
      for (final v in ExamVersion.values) {
        final a = VersionShuffler.build(
          version: v,
          seed: 12345,
          questions: q,
          settings: all,
        );
        final b = VersionShuffler.build(
          version: v,
          seed: 12345,
          questions: q,
          settings: all,
        );
        expect(a.questionOrder, b.questionOrder);
        expect(a.optionOrders, b.optionOrders);
        expect(a.answerKey, b.answerKey);
      }
    });

    test('golden values: printed versions never change across releases', () {
      final r = SeededRandom(42);
      expect(
        [for (var i = 0; i < 8; i++) r.nextInt(100)],
        [
          65, 51, 68, 47, 71, 35, 26, 26, //
        ],
      );
      final b = VersionShuffler.build(
        version: ExamVersion.b,
        seed: 7,
        questions: [
          for (var i = 0; i < 6; i++)
            ShuffleQuestion(
              id: 'q$i',
              optionIds: const ['a', 'b', 'c', 'd'],
              correctOptionIds: const {'a'},
            ),
        ],
        settings: all,
      );
      expect(b.questionOrder, ['q2', 'q5', 'q1', 'q0', 'q3', 'q4']);
      expect(b.answerKey, [
        [0], [3], [0], [0], [3], [3], //
      ]);
    });

    test('version A keeps the teacher order', () {
      final q = _questions(10);
      final a = VersionShuffler.build(
        version: ExamVersion.a,
        seed: 99,
        questions: q,
        settings: all,
      );
      expect(a.questionOrder, [for (final x in q) x.id]);
      for (final x in q) {
        expect(a.optionOrders[x.id], x.optionIds);
      }
    });

    test('no version loses or repeats questions or options', () {
      final rnd = math.Random(1);
      for (var round = 0; round < 50; round++) {
        final q = _questions(1 + rnd.nextInt(40));
        for (final v in ExamVersion.values) {
          final p = VersionShuffler.build(
            version: v,
            seed: rnd.nextInt(0x7FFFFFFF),
            questions: q,
            settings: all,
          );
          expect(p.questionOrder.toSet(), {for (final x in q) x.id});
          expect(p.questionOrder, hasLength(q.length));
          for (final x in q) {
            expect(p.optionOrders[x.id]!..sort(), [...x.optionIds]..sort());
          }
        }
      }
    });

    test('versions B–D differ from A with enough questions', () {
      final q = _questions(15);
      final orders = {
        for (final v in ExamVersion.values)
          VersionShuffler.build(
            version: v,
            seed: 1000 + v.index,
            questions: q,
            settings: all,
          ).questionOrder.join(','),
      };
      expect(orders, hasLength(4));
    });

    test('answer key points to the correct option after shuffling', () {
      final q = _questions(12);
      final byId = {for (final x in q) x.id: x};
      for (final v in ExamVersion.values) {
        final p = VersionShuffler.build(
          version: v,
          seed: 555,
          questions: q,
          settings: all,
        );
        for (final (pos, id) in p.questionOrder.indexed) {
          final options = p.optionOrders[id]!;
          expect([
            for (final k in p.answerKey[pos]) options[k],
          ], byId[id]!.correctOptionIds.toList());
        }
      }
    });

    test('pinned questions stay in place', () {
      final q = _questions(10, pinned: {0, 1});
      for (final v in ExamVersion.values) {
        final p = VersionShuffler.build(
          version: v,
          seed: 31337 + v.index,
          questions: q,
          settings: all,
        );
        expect(p.questionOrder.take(2), ['q0', 'q1']);
      }
    });

    test('settings: only options, only questions, none', () {
      final q = _questions(10);
      final onlyOptions = VersionShuffler.build(
        version: ExamVersion.c,
        seed: 8,
        questions: q,
        settings: const ShuffleSettings(shuffleQuestions: false),
      );
      expect(onlyOptions.questionOrder, [for (final x in q) x.id]);

      final onlyQuestions = VersionShuffler.build(
        version: ExamVersion.c,
        seed: 8,
        questions: q,
        settings: const ShuffleSettings(shuffleOptions: false),
      );
      for (final x in q) {
        expect(onlyQuestions.optionOrders[x.id], x.optionIds);
      }

      expect(
        const ShuffleSettings(
          shuffleQuestions: false,
          shuffleOptions: false,
        ).versionCount,
        1,
      );
    });

    test('true/false options never move', () {
      final q = [
        const ShuffleQuestion(
          id: 'tf',
          optionIds: ['true', 'false'],
          correctOptionIds: {'false'},
          optionsCanMove: false,
        ),
      ];
      for (var seed = 0; seed < 20; seed++) {
        final p = VersionShuffler.build(
          version: ExamVersion.d,
          seed: seed,
          questions: q,
          settings: all,
        );
        expect(p.optionOrders['tf'], ['true', 'false']);
        expect(p.answerKey, [
          [1],
        ]);
      }
    });

    test('versions alternate by list position', () {
      expect(
        [for (var i = 0; i < 6; i++) VersionShuffler.versionFor(i, 4).code],
        ['A', 'B', 'C', 'D', 'A', 'B'],
      );
      expect(VersionShuffler.versionFor(5, 1), ExamVersion.a);
    });
  });

  group('ExamVersionsRepository', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    late AppDatabase db;
    late ExamsRepository exams;
    late ExamVersionsRepository versions;
    late String examId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      exams = ExamsRepository(db);
      versions = ExamVersionsRepository(db, random: math.Random(3));
      final groupId = await GroupsRepository(db).createGroup(name: '5A');
      examId = await exams.createExam(groupId: groupId, title: 'Parcial');
      final questions = QuestionsRepository(db);
      final ids = <String>[];
      for (var i = 0; i < 8; i++) {
        final opts = [
          for (var j = 0; j < 4; j++) QuestionOption(id: 'o$i$j', text: '$j'),
        ];
        ids.add(
          await questions.create(
            QuestionDraft(
              type: QuestionType.multipleChoice,
              stem: 'Q$i',
              options: opts,
              correctOptionIds: {opts[i % 4].id},
            ),
          ),
        );
      }
      await exams.addQuestions(examId, ids);
    });
    tearDown(() => db.close());

    test('sync stores 4 versions and keeps their seeds', () async {
      final first = await versions.sync(examId);
      expect(first.map((p) => p.version.code), ['A', 'B', 'C', 'D']);
      final stored = await versions.getStored(examId);
      expect([for (final p in stored) p.seed], [for (final p in first) p.seed]);
      expect(stored[1].answerKey, first[1].answerKey);

      final again = await versions.sync(examId);
      expect(
        [for (final p in again) p.questionOrder],
        [for (final p in first) p.questionOrder],
      );
    });

    test(
      'turning shuffling off leaves one version; on brings B back',
      () async {
        final first = await versions.sync(examId);
        await versions.setShuffle(examId, questions: false, options: false);
        expect(await versions.sync(examId), hasLength(1));
        expect(await versions.getStored(examId), hasLength(1));

        await versions.setShuffle(examId, questions: true, options: true);
        final back = await versions.sync(examId);
        expect(back[1].seed, first[1].seed);
        expect(back[1].questionOrder, first[1].questionOrder);
      },
    );

    test('pinning keeps the first two questions in place', () async {
      final items = await exams.getItems(examId);
      await versions.setPinned(examId, {
        items[0].examQuestion.id,
        items[1].examQuestion.id,
      });
      for (final p in await versions.sync(examId)) {
        expect(p.questionOrder.take(2), [
          items[0].examQuestion.id,
          items[1].examQuestion.id,
        ]);
      }
    });
  });
}
