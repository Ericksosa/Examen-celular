import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../../core/database/app_database.dart';
import '../domain/curriculum_module_spec.dart';

/// Reads the JSON text of every bundled curriculum module.
typedef CurriculumSource = Future<List<String>> Function();

/// Every `assets/curriculum/*.json` in the bundle. New countries are added
/// by dropping a file there (and listing the folder in pubspec): no code.
Future<List<String>> bundledCurriculumModules() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final paths =
      manifest
          .listAssets()
          .where(
            (p) => p.startsWith('assets/curriculum/') && p.endsWith('.json'),
          )
          .toList()
        ..sort();
  return [for (final p in paths) await rootBundle.loadString(p)];
}

/// What happened to one module during [CurriculumLoader.load].
enum CurriculumLoadOutcome { imported, updated, unchanged }

/// Imports curriculum modules into the database on first launch and when an
/// asset's version grows. Offline: everything comes from the app bundle.
class CurriculumLoader {
  CurriculumLoader(this._db, {CurriculumSource? source})
    : _source = source ?? bundledCurriculumModules;

  final AppDatabase _db;
  final CurriculumSource _source;

  Future<Map<String, CurriculumLoadOutcome>> load() async {
    final specs = [
      for (final text in await _source()) CurriculumModuleSpec.parse(text),
    ];
    final ids = <String>{};
    for (final spec in specs) {
      if (!ids.add(spec.id)) {
        throw FormatException('two curriculum files use id "${spec.id}"');
      }
    }
    return {for (final spec in specs) spec.id: await _import(spec)};
  }

  Future<CurriculumLoadOutcome> _import(CurriculumModuleSpec spec) =>
      _db.transaction(() async {
        final current = await (_db.select(
          _db.curriculumModules,
        )..where((m) => m.id.equals(spec.id))).getSingleOrNull();
        // Same or newer version already imported (e.g. after a downgrade).
        if (current != null && current.version >= spec.version) {
          return CurriculumLoadOutcome.unchanged;
        }

        await _db
            .into(_db.curriculumModules)
            .insertOnConflictUpdate(
              CurriculumModulesCompanion.insert(
                id: spec.id,
                country: Value(spec.country),
                name: spec.name,
                language: spec.language,
                version: spec.version,
              ),
            );

        // Nodes no longer in the asset are retired, never deleted: questions
        // tagged with them keep a valid reference.
        await (_db.update(_db.curriculumNodes)
              ..where((n) => n.moduleId.equals(spec.id)))
            .write(const CurriculumNodesCompanion(retired: Value(true)));

        await _db.batch((b) {
          for (final n in spec.nodes) {
            b.insert(
              _db.curriculumNodes,
              CurriculumNodesCompanion.insert(
                id: n.id,
                moduleId: spec.id,
                parentId: Value(n.parentId),
                type: n.type,
                code: Value(n.code),
                name: n.name,
                sortOrder: n.sortOrder,
                retired: const Value(false),
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
        });
        return current == null
            ? CurriculumLoadOutcome.imported
            : CurriculumLoadOutcome.updated;
      });
}
