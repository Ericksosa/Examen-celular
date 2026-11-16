import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/groups/data/groups_tables.dart';
import 'sync_columns.dart';

part 'app_database.g.dart';

/// Local SQLite database (offline-first). Tables are added per feature.
///
/// On web, drift loads `sqlite3.wasm` and `drift_worker.js` from the app's own
/// `web/` folder (no CDN), so the student web build works without internet.
@DriftDatabase(tables: [Groups, Students])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1 had no tables (scaffold only).
      if (from < 2) {
        await m.createTable(groups);
        await m.createTable(students);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    name: 'examen_app',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
