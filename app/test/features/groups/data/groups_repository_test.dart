import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/features/groups/data/groups_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late GroupsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = GroupsRepository(db);
  });
  tearDown(() => db.close());

  Future<List<(int, String)>> roster(String groupId) async => [
    for (final s in await repo.getStudents(groupId)) (s.listNumber, s.name),
  ];

  test('schema v2 with groups and students', () {
    expect(db.schemaVersion, 2);
  });

  test('create group: client UUID and timestamps', () async {
    final id = await repo.createGroup(name: ' 4to B ', grade: '4to');
    final g = await repo.getGroup(id);
    expect(
      id,
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[0-9a-f]{4}-')),
    );
    expect(g!.name, '4to B');
    expect(g.deletedAt, isNull);
    expect(g.archived, isFalse);
  });

  test('archived groups move to the archived list', () async {
    final a = await repo.createGroup(name: 'A');
    await repo.createGroup(name: 'B');
    await repo.setArchived(a, archived: true);

    final active = await repo.watchGroups(archived: false).first;
    final archived = await repo.watchGroups(archived: true).first;
    expect(active.map((g) => g.name), ['B']);
    expect(archived.map((g) => g.name), ['A']);
  });

  test('update bumps updatedAt', () async {
    final id = await repo.createGroup(name: 'A');
    final before = (await repo.getGroup(id))!.updatedAt;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.updateGroup(
      id,
      name: 'A2',
      grade: '5to',
      subjectArea: 'Matemática',
      schoolYear: '2026-2027',
    );
    final after = (await repo.getGroup(id))!;
    expect(after.name, 'A2');
    expect(after.subjectArea, 'Matemática');
    expect(after.updatedAt.isAfter(before), isTrue);
  });

  test('deleting a group soft-deletes it and its students', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, ['Ana', 'Luis']);
    await repo.deleteGroup(id);

    expect(await repo.getGroup(id), isNull);
    expect(await repo.getStudents(id), isEmpty);
    final raw = await db.select(db.students).get();
    expect(raw, hasLength(2), reason: 'rows kept for sync');
    expect(raw.every((s) => s.deletedAt != null), isTrue);
  });

  test('students are appended with consecutive list numbers', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, ['Ana', 'Luis']);
    await repo.addStudent(id, 'Íñigo Núñez');
    expect(await roster(id), [(1, 'Ana'), (2, 'Luis'), (3, 'Íñigo Núñez')]);
  });

  test('deleting a student closes the gap', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, ['Ana', 'Beto', 'Carla', 'Dani']);
    final beto = (await repo.getStudents(id))[1];
    await repo.deleteStudent(beto.id);
    expect(await roster(id), [(1, 'Ana'), (2, 'Carla'), (3, 'Dani')]);

    await repo.addStudent(id, 'Eva');
    expect((await roster(id)).last, (4, 'Eva'));
  });

  test('reorder renumbers 1..n', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, ['Ana', 'Beto', 'Carla']);
    final s = await repo.getStudents(id);
    await repo.reorderStudents(id, [s[2].id, s[0].id, s[1].id]);
    expect(await roster(id), [(1, 'Carla'), (2, 'Ana'), (3, 'Beto')]);
  });

  test('rename student', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudent(id, 'Ana');
    final s = (await repo.getStudents(id)).single;
    await repo.renameStudent(s.id, '  Ana María ');
    expect((await repo.getStudents(id)).single.name, 'Ana María');
  });

  test('student count stream ignores deleted', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, ['Ana', 'Beto']);
    await repo.deleteStudent((await repo.getStudents(id)).first.id);
    expect(await repo.watchStudentCount(id).first, 1);
  });

  test('40 students in one batch', () async {
    final id = await repo.createGroup(name: 'A');
    await repo.addStudents(id, [for (var i = 1; i <= 40; i++) 'Estudiante $i']);
    final r = await roster(id);
    expect(r, hasLength(40));
    expect(r.last, (40, 'Estudiante 40'));
  });
}
