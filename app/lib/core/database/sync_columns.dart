import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

/// New client-side id (UUID v4) for synced rows.
String newId() => _uuid.v4();

/// Columns shared by every table that syncs with the backend:
/// a client-generated UUID, timestamps for last-write-wins, and a soft-delete
/// marker (rows are never physically deleted, so deletions can sync).
///
/// Queries must filter `deletedAt IS NULL`; deleting sets [deletedAt] and
/// bumps [updatedAt].
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
