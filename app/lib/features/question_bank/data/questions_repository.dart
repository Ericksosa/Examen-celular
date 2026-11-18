import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../curriculum/data/curriculum_repository.dart';
import '../domain/question_draft.dart';

/// Filters for the question list. All optional; combined with AND.
class QuestionFilter {
  const QuestionFilter({this.search = '', this.type, this.curriculumNodeIds});

  /// Text contained in the question (case-insensitive).
  final String search;
  final QuestionType? type;

  /// Matches questions tagged with any of these nodes. Callers pass a node
  /// and all its descendants (see [QuestionsRepository.subtreeIds]) so that
  /// filtering by a grade also finds questions tagged with its areas.
  final Set<String>? curriculumNodeIds;

  QuestionFilter copyWith({
    String? search,
    QuestionType? Function()? type,
    Set<String>? Function()? curriculumNodeIds,
  }) => QuestionFilter(
    search: search ?? this.search,
    type: type != null ? type() : this.type,
    curriculumNodeIds: curriculumNodeIds != null
        ? curriculumNodeIds()
        : this.curriculumNodeIds,
  );

  @override
  bool operator ==(Object other) =>
      other is QuestionFilter &&
      other.search == search &&
      other.type == type &&
      _sameSet(other.curriculumNodeIds, curriculumNodeIds);

  @override
  int get hashCode => Object.hash(
    search,
    type,
    curriculumNodeIds == null
        ? null
        : Object.hashAllUnordered(curriculumNodeIds!),
  );

  static bool _sameSet(Set<String>? a, Set<String>? b) => a == null
      ? b == null
      : b != null && a.length == b.length && a.containsAll(b);
}

/// Question bank storage (offline-first; soft delete; every write bumps
/// `updatedAt` for the sync).
class QuestionsRepository {
  QuestionsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Question>> watchQuestions(QuestionFilter filter) {
    final q = _db.select(_db.questions)
      ..where((t) {
        Expression<bool> e = t.deletedAt.isNull();
        if (filter.type != null) e = e & t.type.equalsValue(filter.type);
        final search = filter.search.trim().toLowerCase();
        if (search.isNotEmpty) {
          // Stems are markup; markers rarely sit inside a searched word.
          e =
              e &
              t.stem.lower().like('%${_escapeLike(search)}%', escapeChar: r'\');
        }
        final nodes = filter.curriculumNodeIds;
        if (nodes != null) {
          if (nodes.isEmpty) return const Constant(false);
          e = e & _taggedWithAny(nodes);
        }
        return e;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return q.watch();
  }

  /// `EXISTS (SELECT 1 FROM json_each(curriculum_node_ids) WHERE value IN …)`
  ///
  /// CustomExpression takes no bound variables, so ids are inlined as SQL
  /// string literals with quotes escaped (ids come from curriculum assets).
  Expression<bool> _taggedWithAny(Set<String> nodeIds) {
    final list = [
      for (final id in nodeIds) "'${id.replaceAll("'", "''")}'",
    ].join(', ');
    return CustomExpression<bool>(
      'EXISTS (SELECT 1 FROM json_each(questions.curriculum_node_ids) '
      'WHERE json_each.value IN ($list))',
      precedence: Precedence.primary,
    );
  }

  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  Future<Question?> getQuestion(String id) => (_db.select(
    _db.questions,
  )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();

  /// Saves a new question; returns its id. The draft must be valid.
  Future<String> create(QuestionDraft draft) async {
    _checkValid(draft);
    final row = await _db
        .into(_db.questions)
        .insertReturning(
          QuestionsCompanion.insert(
            type: draft.type,
            stem: draft.stem.trim(),
            options: QuestionDraft.encodeOptions(_cleanOptions(draft)),
            correctOptionIds: QuestionDraft.encodeIds(_cleanCorrect(draft)),
            defaultPoints: Value(draft.defaultPoints),
            curriculumNodeIds: Value(
              QuestionDraft.encodeIds(draft.curriculumNodeIds),
            ),
            imageId: Value(draft.imageId),
          ),
        );
    return row.id;
  }

  /// Overwrites a question. Exams that use it see the change (task 1.4).
  Future<void> update(String id, QuestionDraft draft) async {
    _checkValid(draft);
    await (_db.update(
      _db.questions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      QuestionsCompanion(
        type: Value(draft.type),
        stem: Value(draft.stem.trim()),
        options: Value(QuestionDraft.encodeOptions(_cleanOptions(draft))),
        correctOptionIds: Value(QuestionDraft.encodeIds(_cleanCorrect(draft))),
        defaultPoints: Value(draft.defaultPoints),
        curriculumNodeIds: Value(
          QuestionDraft.encodeIds(draft.curriculumNodeIds),
        ),
        imageId: Value(draft.imageId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Copies a question (same options, key, tags and image); returns the new id.
  Future<String?> duplicate(String id) async {
    final q = await getQuestion(id);
    if (q == null) return null;
    return create(toDraft(q));
  }

  Future<void> delete(String id) async {
    final now = DateTime.now();
    await (_db.update(
      _db.questions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      QuestionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  static QuestionDraft toDraft(Question q) => QuestionDraft(
    type: q.type,
    stem: q.stem,
    options: QuestionDraft.decodeOptions(q.options),
    correctOptionIds: QuestionDraft.decodeIds(q.correctOptionIds).toSet(),
    defaultPoints: q.defaultPoints,
    curriculumNodeIds: QuestionDraft.decodeIds(q.curriculumNodeIds),
    imageId: q.imageId,
  );

  // ---- Images ----

  Future<String> saveImage(Uint8List bytes, String mimeType) async {
    final row = await _db
        .into(_db.questionImages)
        .insertReturning(
          QuestionImagesCompanion.insert(bytes: bytes, mimeType: mimeType),
        );
    return row.id;
  }

  Future<QuestionImage?> getImage(String id) => (_db.select(
    _db.questionImages,
  )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();

  /// How many active exams use each question (questions in no exam are
  /// absent from the map).
  Stream<Map<String, int>> watchUsageCounts() => _db
      .customSelect(
        'SELECT eq.question_id AS qid, COUNT(DISTINCT eq.exam_id) AS n '
        'FROM exam_questions eq '
        'JOIN exams e ON e.id = eq.exam_id AND e.deleted_at IS NULL '
        'WHERE eq.deleted_at IS NULL '
        'GROUP BY eq.question_id',
        readsFrom: {_db.examQuestions, _db.exams},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('qid'): r.read<int>('n'),
        },
      );

  // ---- Curriculum filter helper ----

  /// [nodeId] and all its descendants, to filter by any curriculum level.
  Future<Set<String>> subtreeIds(String nodeId) async {
    final rows = await _db
        .customSelect(
          'WITH RECURSIVE sub(id) AS ('
          ' SELECT ?1'
          ' UNION SELECT n.id FROM curriculum_nodes n JOIN sub ON n.parent_id = sub.id'
          ') SELECT id FROM sub',
          variables: [Variable<String>(nodeId)],
          readsFrom: {_db.curriculumNodes},
        )
        .get();
    return {for (final r in rows) r.read<String>('id')};
  }

  static void _checkValid(QuestionDraft d) {
    final errors = d.validate();
    if (errors.isNotEmpty) {
      throw ArgumentError('invalid question: ${errors.map((e) => e.name)}');
    }
  }

  static List<QuestionOption> _cleanOptions(QuestionDraft d) => [
    for (final o in d.options) o.copyWith(text: o.text.trim()),
  ];

  static Set<String> _cleanCorrect(QuestionDraft d) {
    final ids = {for (final o in d.options) o.id};
    return d.correctOptionIds.where(ids.contains).toSet();
  }
}

final questionsRepositoryProvider = Provider<QuestionsRepository>(
  (ref) => QuestionsRepository(ref.watch(appDatabaseProvider)),
);

final questionListProvider = StreamProvider.autoDispose
    .family<List<Question>, QuestionFilter>(
      (ref, filter) =>
          ref.watch(questionsRepositoryProvider).watchQuestions(filter),
    );

final questionImageProvider = FutureProvider.autoDispose
    .family<QuestionImage?, String>(
      (ref, id) => ref.watch(questionsRepositoryProvider).getImage(id),
    );

/// Display labels of curriculum tags ("4.º de Primaria › Matemática").
final curriculumTagLabelProvider = FutureProvider.autoDispose
    .family<String, String>((ref, nodeId) async {
      final path = await ref.watch(curriculumRepositoryProvider).path(nodeId);
      // Skip level/cycle: grade and below are what teachers recognize.
      final shown = path.length > 2 ? path.sublist(path.length - 2) : path;
      return shown.map((n) => n.name).join(' › ');
    });

/// Exams using each question.
final questionUsageProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(questionsRepositoryProvider).watchUsageCounts(),
);

/// Short tag of a question in lists: its grade and area ("3.º · Matemática").
final curriculumTagShortProvider = FutureProvider.autoDispose
    .family<String, String>((ref, nodeId) async {
      final path = await ref.watch(curriculumRepositoryProvider).path(nodeId);
      final shown = path.length > 2 ? path.sublist(path.length - 2) : path;
      return shown.map((n) => n.name).join(' · ');
    });
