import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../domain/curriculum_module_spec.dart';
import 'curriculum_loader.dart';

/// Read access to the curriculum tree. Every query waits for the bundled
/// modules to be imported first, so callers never see a half-loaded tree.
class CurriculumRepository {
  CurriculumRepository(this._db, this._ready);

  final AppDatabase _db;
  final Future<void> _ready;

  Future<List<CurriculumModule>> modules() async {
    await _ready;
    return (_db.select(
      _db.curriculumModules,
    )..orderBy([(m) => OrderingTerm.asc(m.name)])).get();
  }

  Future<CurriculumModule?> module(String id) async {
    await _ready;
    return (_db.select(
      _db.curriculumModules,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
  }

  /// Children of [parentId] (roots when null), in curriculum order.
  /// Retired nodes are hidden unless [includeRetired].
  Future<List<CurriculumNode>> children(
    String moduleId, {
    String? parentId,
    bool includeRetired = false,
  }) async {
    await _ready;
    final q = _db.select(_db.curriculumNodes)
      ..where(
        (n) =>
            n.moduleId.equals(moduleId) &
            (parentId == null
                ? n.parentId.isNull()
                : n.parentId.equals(parentId)) &
            (includeRetired ? const Constant(true) : n.retired.equals(false)),
      )
      ..orderBy([(n) => OrderingTerm.asc(n.sortOrder)]);
    return q.get();
  }

  /// Any node by id, retired ones included (for existing tags).
  Future<CurriculumNode?> node(String id) async {
    await _ready;
    return (_db.select(
      _db.curriculumNodes,
    )..where((n) => n.id.equals(id))).getSingleOrNull();
  }

  /// Active nodes of one type in a module, e.g. all grades.
  Future<List<CurriculumNode>> nodesOfType(
    String moduleId,
    CurriculumNodeType type,
  ) async {
    await _ready;
    return (_db.select(_db.curriculumNodes)
          ..where(
            (n) =>
                n.moduleId.equals(moduleId) &
                n.type.equalsValue(type) &
                n.retired.equals(false),
          )
          ..orderBy([(n) => OrderingTerm.asc(n.sortOrder)]))
        .get();
  }

  /// [nodeId] and its ancestors, root first (e.g. Primario › 2do ciclo › 4to).
  Future<List<CurriculumNode>> path(String nodeId) async {
    final result = <CurriculumNode>[];
    String? id = nodeId;
    while (id != null) {
      final n = await node(id);
      if (n == null) break;
      result.insert(0, n);
      id = n.parentId;
    }
    return result;
  }
}

/// Imports the bundled modules once per app run. `main` starts it early so
/// it is usually done before any screen needs the curriculum.
final curriculumLoadProvider = FutureProvider<void>((ref) async {
  await CurriculumLoader(ref.watch(appDatabaseProvider)).load();
});

final curriculumRepositoryProvider = Provider<CurriculumRepository>(
  (ref) => CurriculumRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(curriculumLoadProvider.future),
  ),
);

/// Available curriculum modules, for the country/curriculum picker (used by
/// onboarding and settings in task 1.10).
final curriculumModulesProvider = FutureProvider<List<CurriculumModule>>(
  (ref) => ref.watch(curriculumRepositoryProvider).modules(),
);
