import 'package:drift/drift.dart';

import '../../../core/database/sync_columns.dart';
import '../../exams/data/exam_tables.dart';
import '../../groups/data/groups_tables.dart';

enum LiveSessionStatus { open, ended }

/// One live exam in Modo Aula (docs/protocolo-modo-aula.md).
@DataClassName('LiveSession')
class LiveSessions extends Table with SyncColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get status => textEnum<LiveSessionStatus>().withDefault(
    Constant(LiveSessionStatus.open.name),
  )();

  /// Total time; "+5 min" adds to it.
  IntColumn get durationSeconds => integer()();

  /// Students may go back to earlier questions.
  BoolColumn get allowBack => boolean().withDefault(const Constant(false))();
  DateTimeColumn get startedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get endedAt => dateTime().nullable()();
}

/// Something the semaphore saw (left the tab, lost signal…).
@DataClassName('IntegrityEvent')
class IntegrityEvents extends Table with SyncColumns {
  TextColumn get sessionId => text().references(LiveSessions, #id)();
  TextColumn get studentId => text().nullable().references(Students, #id)();

  /// `blur`, `hidden`, `fullscreen_exit`, `visible`, `split_screen`, `no_signal`,
  /// `reentry_allowed`, `kicked`.
  TextColumn get kind => text()();
  DateTimeColumn get at => dateTime().clientDefault(DateTime.now)();
}
