import 'package:drift/drift.dart';

import '../../../core/database/sync_columns.dart';
import '../domain/question_draft.dart';

/// The teacher's question bank.
@DataClassName('Question')
class Questions extends Table with SyncColumns {
  /// Teacher account id; empty while there is no account (set by the sync,
  /// task 1.12).
  TextColumn get authorId => text().withDefault(const Constant(''))();
  TextColumn get type => textEnum<QuestionType>()();

  /// Markup text (see `Markup`).
  TextColumn get stem => text()();

  /// JSON list of `{id, text}` (see `QuestionOption`).
  TextColumn get options => text()();

  /// JSON list of option ids.
  TextColumn get correctOptionIds => text()();
  RealColumn get defaultPoints => real().withDefault(const Constant(1))();

  /// JSON list of curriculum node ids (VISION §9 `curriculum_node_ids`).
  TextColumn get curriculumNodeIds =>
      text().withDefault(const Constant('[]'))();
  TextColumn get imageId => text().nullable().references(QuestionImages, #id)();
  TextColumn get visibility => textEnum<QuestionVisibility>().withDefault(
    Constant(QuestionVisibility.private.name),
  )();
}

/// Question images, stored in the database (not as files) so they work the
/// same on web and sync like any other row. Downscaled before saving.
@DataClassName('QuestionImage')
class QuestionImages extends Table with SyncColumns {
  BlobColumn get bytes => blob()();
  TextColumn get mimeType => text()();
}
