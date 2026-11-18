import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

/// Backup of everything the teacher created, as one file (task 1.10):
/// a zip with `backup.json` (one list of rows per table). Restoring
/// replaces the data on this device. The curriculum is not included: it
/// comes with the app.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const int formatVersion = 1;
  static const String _entry = 'backup.json';

  /// Parents before children (insert order); deleting goes in reverse.
  static const List<String> tables = [
    'groups',
    'students',
    'question_images',
    'questions',
    'exams',
    'exam_questions',
    'exam_versions',
    'submissions',
    'live_sessions',
    'integrity_events',
    'app_preferences',
  ];

  Future<Uint8List> export() async {
    final data = <String, Object?>{
      'format': formatVersion,
      'schema': _db.schemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    final rows = <String, List<Map<String, Object?>>>{};
    for (final t in tables) {
      rows[t] = [
        for (final r in await _db.customSelect('SELECT * FROM "$t"').get())
          {
            for (final e in r.data.entries)
              e.key: e.value is Uint8List
                  ? {r'$b64': base64Encode(e.value! as Uint8List)}
                  : e.value,
          },
      ];
    }
    data['tables'] = rows;
    final json = utf8.encode(jsonEncode(data));
    final archive = Archive()..addFile(ArchiveFile(_entry, json.length, json));
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// Counts per table inside a backup (to show before restoring). Throws
  /// [FormatException] if the file is not a backup of this app.
  Map<String, int> peek(Uint8List bytes) => {
    for (final e in _read(bytes).entries) e.key: e.value.length,
  };

  /// Replaces this device's data with the backup's.
  Future<void> restore(Uint8List bytes) async {
    final data = _read(bytes);
    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in tables.reversed) {
        await _db.customStatement('DELETE FROM "$t"');
      }
      for (final t in tables) {
        for (final row in data[t] ?? const <Map<String, Object?>>[]) {
          if (row.isEmpty) continue;
          final cols = row.keys.toList();
          await _db.customStatement(
            'INSERT INTO "$t" (${cols.map((c) => '"$c"').join(', ')}) '
            'VALUES (${List.filled(cols.length, '?').join(', ')})',
            [for (final c in cols) _value(row[c])],
          );
        }
      }
    });
    // Refresh every stream that reads these tables.
    _db.notifyUpdates({for (final t in _db.allTables) TableUpdate.onTable(t)});
  }

  static Object? _value(Object? v) =>
      v is Map && v[r'$b64'] is String ? base64Decode(v[r'$b64'] as String) : v;

  Map<String, List<Map<String, Object?>>> _read(Uint8List bytes) {
    final Map<String, Object?> data;
    try {
      final file = ZipDecoder().decodeBytes(bytes).findFile(_entry);
      if (file == null) throw const FormatException('no backup.json');
      data = jsonDecode(utf8.decode(file.content)) as Map<String, Object?>;
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('$e');
    }
    if (data['format'] != formatVersion) {
      throw const FormatException('unknown backup format');
    }
    final schema = data['schema'];
    if (schema is! int || schema > _db.schemaVersion) {
      // Made by a newer app: columns could be missing here.
      throw const FormatException('backup from a newer version');
    }
    final raw = data['tables'];
    if (raw is! Map<String, Object?>) {
      throw const FormatException('no tables');
    }
    return {
      for (final t in tables)
        t: [
          for (final r in (raw[t] as List?) ?? const [])
            (r as Map).cast<String, Object?>(),
        ],
    };
  }
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);
