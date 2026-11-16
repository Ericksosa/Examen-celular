import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';

part 'groups_repository.g.dart';

/// Groups and their students in the local database (offline-first).
///
/// Every query hides soft-deleted rows. Every write bumps `updatedAt`, so the
/// sync (task 1.12) can push the change.
class GroupsRepository {
  GroupsRepository(this._db);

  final AppDatabase _db;

  // ---- Groups ----

  Stream<List<SchoolGroup>> watchGroups({required bool archived}) {
    final q = _db.select(_db.groups)
      ..where((g) => g.deletedAt.isNull() & g.archived.equals(archived))
      ..orderBy([(g) => OrderingTerm.asc(g.name)]);
    return q.watch();
  }

  Stream<SchoolGroup?> watchGroup(String id) {
    final q = _db.select(_db.groups)
      ..where((g) => g.id.equals(id) & g.deletedAt.isNull());
    return q.watchSingleOrNull();
  }

  Future<SchoolGroup?> getGroup(String id) {
    final q = _db.select(_db.groups)
      ..where((g) => g.id.equals(id) & g.deletedAt.isNull());
    return q.getSingleOrNull();
  }

  /// Returns the new group's id.
  Future<String> createGroup({
    required String name,
    String grade = '',
    String subjectArea = '',
    String schoolYear = '',
  }) async {
    final row = await _db
        .into(_db.groups)
        .insertReturning(
          GroupsCompanion.insert(
            name: name.trim(),
            grade: Value(grade.trim()),
            subjectArea: Value(subjectArea.trim()),
            schoolYear: Value(schoolYear.trim()),
          ),
        );
    return row.id;
  }

  Future<void> updateGroup(
    String id, {
    required String name,
    required String grade,
    required String subjectArea,
    required String schoolYear,
  }) => _updateGroup(
    id,
    GroupsCompanion(
      name: Value(name.trim()),
      grade: Value(grade.trim()),
      subjectArea: Value(subjectArea.trim()),
      schoolYear: Value(schoolYear.trim()),
    ),
  );

  Future<void> setArchived(String id, {required bool archived}) =>
      _updateGroup(id, GroupsCompanion(archived: Value(archived)));

  /// Soft-deletes the group and its students.
  Future<void> deleteGroup(String id) => _db.transaction(() async {
    final now = DateTime.now();
    await _updateGroup(id, GroupsCompanion(deletedAt: Value(now)), now: now);
    await (_db.update(_db.students)
          ..where((s) => s.groupId.equals(id) & s.deletedAt.isNull()))
        .write(StudentsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  });

  Future<void> _updateGroup(
    String id,
    GroupsCompanion changes, {
    DateTime? now,
  }) async {
    await (_db.update(_db.groups)
          ..where((g) => g.id.equals(id) & g.deletedAt.isNull()))
        .write(changes.copyWith(updatedAt: Value(now ?? DateTime.now())));
  }

  // ---- Students ----

  Stream<List<Student>> watchStudents(String groupId) =>
      _studentsQuery(groupId).watch();

  Future<List<Student>> getStudents(String groupId) =>
      _studentsQuery(groupId).get();

  Stream<int> watchStudentCount(String groupId) {
    final count = _db.students.id.count();
    final q = _db.selectOnly(_db.students)
      ..addColumns([count])
      ..where(
        _db.students.groupId.equals(groupId) & _db.students.deletedAt.isNull(),
      );
    return q.map((r) => r.read(count) ?? 0).watchSingle();
  }

  SimpleSelectStatement<$StudentsTable, Student> _studentsQuery(
    String groupId,
  ) => _db.select(_db.students)
    ..where((s) => s.groupId.equals(groupId) & s.deletedAt.isNull())
    ..orderBy([(s) => OrderingTerm.asc(s.listNumber)]);

  /// Appends a student at the end of the list.
  Future<void> addStudent(String groupId, String name) =>
      addStudents(groupId, [name]);

  /// Appends students at the end of the list, in the given order.
  Future<void> addStudents(String groupId, List<String> names) =>
      _db.transaction(() async {
        final start = (await getStudents(groupId)).length;
        await _db.batch((b) {
          b.insertAll(_db.students, [
            for (final (i, name) in names.indexed)
              StudentsCompanion.insert(
                groupId: groupId,
                name: name.trim(),
                listNumber: start + i + 1,
              ),
          ]);
        });
      });

  Future<void> renameStudent(String id, String name) async {
    await (_db.update(
      _db.students,
    )..where((s) => s.id.equals(id) & s.deletedAt.isNull())).write(
      StudentsCompanion(
        name: Value(name.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Soft-deletes the student and closes the gap in the numbering.
  Future<void> deleteStudent(String id) => _db.transaction(() async {
    final student = await (_db.select(
      _db.students,
    )..where((s) => s.id.equals(id) & s.deletedAt.isNull())).getSingleOrNull();
    if (student == null) return;
    final now = DateTime.now();
    await (_db.update(_db.students)..where((s) => s.id.equals(id))).write(
      StudentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    final rest = await getStudents(student.groupId);
    await _renumber(rest.map((s) => s.id).toList(), rest, now);
  });

  /// Saves a new order: [orderedIds] become list numbers 1..n.
  Future<void> reorderStudents(String groupId, List<String> orderedIds) =>
      _db.transaction(() async {
        final current = await getStudents(groupId);
        await _renumber(orderedIds, current, DateTime.now());
      });

  /// Writes only the rows whose number changed (fewer rows to sync).
  Future<void> _renumber(
    List<String> orderedIds,
    List<Student> current,
    DateTime now,
  ) async {
    final numberById = {for (final s in current) s.id: s.listNumber};
    for (final (i, id) in orderedIds.indexed) {
      final number = i + 1;
      if (numberById[id] == number) continue;
      await (_db.update(_db.students)..where((s) => s.id.equals(id))).write(
        StudentsCompanion(listNumber: Value(number), updatedAt: Value(now)),
      );
    }
  }
}

@Riverpod(keepAlive: true)
GroupsRepository groupsRepository(Ref ref) =>
    GroupsRepository(ref.watch(appDatabaseProvider));

// Stream providers are declared by hand: riverpod_generator cannot resolve
// the row classes drift generates (SchoolGroup, Student) in the same build.

final groupsListProvider = StreamProvider.autoDispose
    .family<List<SchoolGroup>, bool>(
      (ref, archived) =>
          ref.watch(groupsRepositoryProvider).watchGroups(archived: archived),
    );

final groupByIdProvider = StreamProvider.autoDispose
    .family<SchoolGroup?, String>(
      (ref, id) => ref.watch(groupsRepositoryProvider).watchGroup(id),
    );

final groupStudentsProvider = StreamProvider.autoDispose
    .family<List<Student>, String>(
      (ref, groupId) =>
          ref.watch(groupsRepositoryProvider).watchStudents(groupId),
    );

final groupStudentCountProvider = StreamProvider.autoDispose
    .family<int, String>(
      (ref, groupId) =>
          ref.watch(groupsRepositoryProvider).watchStudentCount(groupId),
    );
