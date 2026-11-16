import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/curriculum/data/curriculum_loader.dart';
import 'package:examen_app/features/curriculum/data/curriculum_repository.dart';
import 'package:examen_app/features/curriculum/domain/curriculum_module_spec.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:flutter_test/flutter_test.dart';

String moduleJson({
  int version = 1,
  List<Map<String, Object?>> nodes = const [],
}) => jsonEncode({
  'id': 'tst',
  'country': 'XX',
  'name': 'Prueba',
  'language': 'es',
  'version': version,
  'nodes': nodes,
});

Map<String, Object?> node(
  String id,
  String type, [
  List<Map<String, Object?>>? children,
]) => {'id': id, 'type': type, 'name': id, 'children': ?children};

List<File> bundledFiles() =>
    Directory('assets/curriculum')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('parse', () {
    test('flattens the tree, parents first, with order and parent ids', () {
      final spec = CurriculumModuleSpec.parse(
        moduleJson(
          nodes: [
            node('a', 'level', [
              node('a.1', 'grade', [node('a.1.m', 'area')]),
              node('a.2', 'grade'),
            ]),
          ],
        ),
      );
      expect(spec.nodes.map((n) => n.id), ['a', 'a.1', 'a.1.m', 'a.2']);
      expect(spec.nodes.map((n) => n.parentId), [null, 'a', 'a.1', 'a']);
      expect(spec.nodes.map((n) => n.sortOrder), [0, 0, 0, 1]);
      expect(spec.nodes[2].type, CurriculumNodeType.area);
    });

    void rejects(String source, String fragment) => expect(
      () => CurriculumModuleSpec.parse(source),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(fragment),
        ),
      ),
    );

    test('rejects duplicate ids', () {
      rejects(
        moduleJson(nodes: [node('a', 'grade'), node('a', 'grade')]),
        'duplicate id "a"',
      );
    });

    test('rejects a child type above its parent', () {
      rejects(
        moduleJson(
          nodes: [
            node('g', 'grade', [node('l', 'level')]),
          ],
        ),
        'a level cannot be inside a grade',
      );
    });

    test('rejects unknown types, missing names and bad versions', () {
      rejects(moduleJson(nodes: [node('x', 'unit')]), 'unknown type');
      rejects(
        moduleJson(
          nodes: [
            {'id': 'x', 'type': 'grade'},
          ],
        ),
        '"name" is required',
      );
      rejects(moduleJson(version: 0), 'version');
      rejects('{"id": ', 'invalid JSON');
    });
  });

  group('bundled modules', () {
    test('every asset parses and ids are globally unique', () {
      final files = bundledFiles();
      expect(
        files.map((f) => f.uri.pathSegments.last),
        containsAll(['do.json', 'generic.json']),
      );
      final ids = <String>{};
      for (final f in files) {
        final spec = CurriculumModuleSpec.parse(f.readAsStringSync());
        expect(ids.add(spec.id), isTrue, reason: 'module id ${spec.id}');
        for (final n in spec.nodes) {
          expect(n.id.startsWith('${spec.id}.'), isTrue, reason: n.id);
          expect(ids.add(n.id), isTrue, reason: 'node id ${n.id}');
        }
      }
    });

    test('RD: 2 levels, 4 cycles, 12 grades, an area set per grade, '
        'no competencies or indicators (pending MINERD validation)', () {
      final spec = CurriculumModuleSpec.parse(
        File('assets/curriculum/do.json').readAsStringSync(),
      );
      int count(CurriculumNodeType t) =>
          spec.nodes.where((n) => n.type == t).length;
      expect(spec.country, 'DO');
      expect(count(CurriculumNodeType.level), 2);
      expect(count(CurriculumNodeType.cycle), 4);
      expect(count(CurriculumNodeType.grade), 12);
      expect(count(CurriculumNodeType.competency), 0);
      expect(count(CurriculumNodeType.indicator), 0);
      final grades = spec.nodes.where(
        (n) => n.type == CurriculumNodeType.grade,
      );
      for (final g in grades) {
        expect(
          spec.nodes.where((n) => n.parentId == g.id),
          isNotEmpty,
          reason: g.id,
        );
      }
    });

    test('generic: 12 grades without a country', () {
      final spec = CurriculumModuleSpec.parse(
        File('assets/curriculum/generic.json').readAsStringSync(),
      );
      expect(spec.country, isEmpty);
      expect(
        spec.nodes.where((n) => n.type == CurriculumNodeType.grade),
        hasLength(12),
      );
    });
  });

  group('loader', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    CurriculumRepository repoFor(CurriculumLoader loader) =>
        CurriculumRepository(db, loader.load());

    test('imports the bundled modules into a consistent tree', () async {
      final sources = [for (final f in bundledFiles()) f.readAsStringSync()];
      final loader = CurriculumLoader(db, source: () async => sources);
      expect(await loader.load(), {
        'do': CurriculumLoadOutcome.imported,
        'generic': CurriculumLoadOutcome.imported,
      });
      final repo = CurriculumRepository(db, Future.value());

      expect(
        (await repo.modules()).map((m) => m.id),
        containsAll(['do', 'generic']),
      );
      final levels = await repo.children('do');
      expect(levels.map((n) => n.name), ['Nivel Primario', 'Nivel Secundario']);
      final path = await repo.path('do.pri.4.mat');
      expect(path.map((n) => n.type), [
        CurriculumNodeType.level,
        CurriculumNodeType.cycle,
        CurriculumNodeType.grade,
        CurriculumNodeType.area,
      ]);
      expect(
        path.map((n) => n.name).join(' › '),
        'Nivel Primario › Segundo ciclo › 4.º de Primaria › Matemática',
      );
      expect(
        await repo.nodesOfType('do', CurriculumNodeType.grade),
        hasLength(12),
      );

      // Every parent exists in the same module.
      final all = await db.select(db.curriculumNodes).get();
      final byId = {for (final n in all) n.id: n};
      for (final n in all.where((n) => n.parentId != null)) {
        expect(byId[n.parentId]?.moduleId, n.moduleId, reason: n.id);
      }

      // Same version again: nothing to do.
      expect((await loader.load()).values.toSet(), {
        CurriculumLoadOutcome.unchanged,
      });
    });

    test('new version: renames apply, removed nodes are retired, '
        'teacher data is untouched', () async {
      var sources = [
        moduleJson(
          nodes: [
            node('tst.g1', 'grade', [
              node('tst.g1.mat', 'area'),
              node('tst.g1.old', 'area'),
            ]),
          ],
        ),
      ];
      final loader = CurriculumLoader(db, source: () async => sources);
      await loader.load();
      final groups = GroupsRepository(db);
      final groupId = await groups.createGroup(name: '1ro A');
      await groups.addStudent(groupId, 'Ana');

      final v2 =
          jsonDecode(
                moduleJson(
                  version: 2,
                  nodes: [
                    node('tst.g1', 'grade', [
                      node('tst.g1.mat', 'area'),
                      node('tst.g1.new', 'area'),
                    ]),
                  ],
                ),
              )
              as Map<String, Object?>;
      ((v2['nodes']! as List).first as Map)['name'] = 'Grado 1 (renombrado)';
      sources = [jsonEncode(v2)];

      expect(await loader.load(), {'tst': CurriculumLoadOutcome.updated});
      final repo = CurriculumRepository(db, Future.value());
      expect((await repo.module('tst'))!.version, 2);
      expect((await repo.node('tst.g1'))!.name, 'Grado 1 (renombrado)');
      expect(
        (await repo.children('tst', parentId: 'tst.g1')).map((n) => n.id),
        ['tst.g1.mat', 'tst.g1.new'],
      );
      final old = await repo.node('tst.g1.old');
      expect(old, isNotNull, reason: 'kept for existing tags');
      expect(old!.retired, isTrue);
      expect(
        (await repo.children('tst', parentId: 'tst.g1', includeRetired: true)),
        hasLength(3),
      );
      expect((await groups.getStudents(groupId)).single.name, 'Ana');

      // An older asset never downgrades the imported module.
      sources = [
        moduleJson(nodes: [node('tst.g1', 'grade')]),
      ];
      expect(await loader.load(), {'tst': CurriculumLoadOutcome.unchanged});
      expect((await repo.module('tst'))!.version, 2);
    });

    test('two files with the same module id fail', () async {
      final loader = CurriculumLoader(
        db,
        source: () async => [moduleJson(), moduleJson()],
      );
      await expectLater(loader.load(), throwsA(isA<FormatException>()));
    });

    test('repository waits for the load', () async {
      final sources = [
        moduleJson(nodes: [node('tst.g1', 'grade')]),
      ];
      final repo = repoFor(CurriculumLoader(db, source: () async => sources));
      expect((await repo.children('tst')).single.id, 'tst.g1');
    });
  });
}
