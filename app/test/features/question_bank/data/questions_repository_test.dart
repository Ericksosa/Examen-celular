import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/curriculum/data/curriculum_loader.dart';
import 'package:examen_app/features/question_bank/data/questions_repository.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late QuestionsRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = QuestionsRepository(db);
    await CurriculumLoader(
      db,
      source: () async => [
        jsonEncode({
          'id': 'tst',
          'name': 'Prueba',
          'language': 'es',
          'version': 1,
          'nodes': [
            {
              'id': 'tst.g4',
              'type': 'grade',
              'name': '4.º',
              'children': [
                {'id': 'tst.g4.mat', 'type': 'area', 'name': 'Matemática'},
                {'id': 'tst.g4.len', 'type': 'area', 'name': 'Lengua'},
              ],
            },
            {
              'id': 'tst.g5',
              'type': 'grade',
              'name': '5.º',
              'children': [
                {'id': 'tst.g5.mat', 'type': 'area', 'name': 'Matemática'},
              ],
            },
          ],
        }),
      ],
    ).load();
  });
  tearDown(() => db.close());

  var n = 0;
  QuestionDraft mc(String stem, {List<String> tags = const []}) {
    final a = QuestionOption(id: 'a${n++}', text: 'Sí');
    final b = QuestionOption(id: 'b${n++}', text: 'No');
    return QuestionDraft(
      type: QuestionType.multipleChoice,
      stem: stem,
      options: [a, b],
      correctOptionIds: {a.id},
      curriculumNodeIds: tags,
    );
  }

  QuestionDraft tf(String stem) => QuestionDraft(
    type: QuestionType.trueFalse,
    stem: stem,
    options: TrueFalseIds.options,
    correctOptionIds: {TrueFalseIds.trueId},
  );

  Future<List<String>> stems(QuestionFilter f) async => [
    for (final q in await repo.watchQuestions(f).first) q.stem,
  ];

  test('create and read back as a draft', () async {
    final draft = mc('  ¿2 **+** 2?  ', tags: ['tst.g4.mat']);
    final id = await repo.create(draft.copyWith(defaultPoints: 2.5));
    final q = (await repo.getQuestion(id))!;
    final back = QuestionsRepository.toDraft(q);
    expect(back.stem, '¿2 **+** 2?');
    expect(back.options, draft.options);
    expect(back.correctOptionIds, draft.correctOptionIds);
    expect(back.defaultPoints, 2.5);
    expect(back.curriculumNodeIds, ['tst.g4.mat']);
    expect(q.visibility, QuestionVisibility.private);
  });

  test('invalid drafts are rejected', () async {
    expect(() => repo.create(mc('')), throwsArgumentError);
  });

  test('update, duplicate and soft delete', () async {
    final id = await repo.create(mc('Original'));
    await repo.update(id, mc('Editada'));
    expect((await repo.getQuestion(id))!.stem, 'Editada');

    final copy = (await repo.duplicate(id))!;
    expect(copy, isNot(id));
    expect((await repo.getQuestion(copy))!.stem, 'Editada');

    await repo.delete(id);
    expect(await repo.getQuestion(id), isNull);
    expect(await stems(const QuestionFilter()), ['Editada']);
    final raw = await db.select(db.questions).get();
    expect(raw, hasLength(2), reason: 'kept for sync');
  });

  test(
    'filter by type and search (case-insensitive, accents, LIKE chars)',
    () async {
      await repo.create(mc('La capital de República Dominicana'));
      await repo.create(tf('El agua hierve a 100 °C'));
      await repo.create(mc('Calcula el 50% de 80'));

      expect(await stems(const QuestionFilter(type: QuestionType.trueFalse)), [
        'El agua hierve a 100 °C',
      ]);
      expect(await stems(const QuestionFilter(search: 'REPÚBLICA')), [
        'La capital de República Dominicana',
      ]);
      expect(await stems(const QuestionFilter(search: '50%')), [
        'Calcula el 50% de 80',
      ]);
      expect(await stems(const QuestionFilter(search: '_')), isEmpty);
    },
  );

  test(
    'filter by curriculum: a grade finds questions tagged with its areas',
    () async {
      await repo.create(mc('Suma', tags: ['tst.g4.mat']));
      await repo.create(mc('Sustantivos', tags: ['tst.g4.len']));
      await repo.create(mc('Fracciones', tags: ['tst.g5.mat']));
      await repo.create(mc('Sin etiqueta'));

      final grade4 = await repo.subtreeIds('tst.g4');
      expect(grade4, {'tst.g4', 'tst.g4.mat', 'tst.g4.len'});
      expect((await stems(QuestionFilter(curriculumNodeIds: grade4))).toSet(), {
        'Suma',
        'Sustantivos',
      });
      expect(
        await stems(
          QuestionFilter(
            curriculumNodeIds: await repo.subtreeIds('tst.g5.mat'),
          ),
        ),
        ['Fracciones'],
      );
      expect(
        await stems(
          QuestionFilter(
            type: QuestionType.multipleChoice,
            search: 'sus',
            curriculumNodeIds: grade4,
          ),
        ),
        ['Sustantivos'],
      );
    },
  );

  test('images are stored in the database', () async {
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final imageId = await repo.saveImage(bytes, 'image/png');
    final id = await repo.create(
      mc('Con imagen').copyWith(imageId: () => imageId),
    );
    final q = (await repo.getQuestion(id))!;
    final img = (await repo.getImage(q.imageId!))!;
    expect(img.bytes, bytes);
    expect(img.mimeType, 'image/png');
  });

  test('filter equality (used as provider key)', () {
    expect(
      const QuestionFilter(search: 'a', curriculumNodeIds: {'x', 'y'}),
      const QuestionFilter(search: 'a', curriculumNodeIds: {'y', 'x'}),
    );
    expect(
      const QuestionFilter(search: 'a'),
      isNot(const QuestionFilter(search: 'b')),
    );
  });
}
