import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../print/domain/sheet_qr_payload.dart'
    show ExamVersion, ExamVersionCode;
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/question_draft.dart';
import '../domain/version_shuffler.dart';
import 'exams_repository.dart';

/// Exam versions A–D (task 1.5). The plans are rebuilt from each version's
/// seed whenever the exam is looked at, and stored in `exam_versions` so the
/// key used to grade a printed sheet is the one that was printed.
class ExamVersionsRepository {
  ExamVersionsRepository(this._db, {math.Random? random})
    : _random = random ?? math.Random.secure();

  final AppDatabase _db;
  final math.Random _random;

  ExamsRepository get _exams => ExamsRepository(_db);

  /// Plans of the exam, recomputed when the exam, its questions or their
  /// content change.
  Stream<List<VersionPlan>> watch(String examId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.exams, _db.examQuestions, _db.questions},
      )
      .watch()
      .asyncMap((_) => sync(examId));

  /// Rebuilds the plans from the current questions and stores them.
  /// Seeds are kept, so a version only changes if the exam changed.
  Future<List<VersionPlan>> sync(String examId) => _db.transaction(() async {
    final exam = await _exams.getExam(examId);
    if (exam == null) return const [];
    final items = await _exams.getItems(examId);
    final rows = await (_db.select(
      _db.examVersions,
    )..where((v) => v.examId.equals(examId))).get();
    final byLetter = <String, ExamVersionRow>{};
    for (final r in rows) {
      // Prefer the live row when a letter has more than one.
      final old = byLetter[r.letter];
      if (old == null || (old.deletedAt != null && r.deletedAt == null)) {
        byLetter[r.letter] = r;
      }
    }

    final settings = ShuffleSettings(
      shuffleQuestions: exam.shuffleQuestions,
      shuffleOptions: exam.shuffleOptions,
    );
    final seeds = {
      for (final v in ExamVersion.values)
        v: byLetter[v.code]?.seed ?? _random.nextInt(0x7FFFFFFF),
    };
    final plans = VersionShuffler.buildAll(
      seeds: seeds,
      questions: toShuffleQuestions(items),
      settings: settings,
    );

    final now = DateTime.now();
    for (final v in ExamVersion.values) {
      final plan = plans.where((p) => p.version == v).firstOrNull;
      final row = byLetter[v.code];
      if (plan == null) {
        // Not printed now; the row keeps its seed for later.
        if (row != null && row.deletedAt == null) {
          await (_db.update(
            _db.examVersions,
          )..where((r) => r.id.equals(row.id))).write(
            ExamVersionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
        }
        continue;
      }
      final data = ExamVersionsCompanion(
        examId: Value(examId),
        letter: Value(v.code),
        seed: Value(plan.seed),
        questionOrder: Value(jsonEncode(plan.questionOrder)),
        optionOrders: Value(jsonEncode(plan.optionOrders)),
        answerKey: Value(jsonEncode(plan.answerKey)),
      );
      if (row == null) {
        await _db.into(_db.examVersions).insert(data);
      } else if (row.deletedAt != null ||
          row.questionOrder != data.questionOrder.value ||
          row.optionOrders != data.optionOrders.value ||
          row.answerKey != data.answerKey.value) {
        await (_db.update(
          _db.examVersions,
        )..where((r) => r.id.equals(row.id))).write(
          data.copyWith(deletedAt: const Value(null), updatedAt: Value(now)),
        );
      }
    }
    return plans;
  });

  /// Stored versions (what was printed last), A first.
  Future<List<VersionPlan>> getStored(String examId) async {
    final rows =
        await (_db.select(_db.examVersions)
              ..where((v) => v.examId.equals(examId) & v.deletedAt.isNull())
              ..orderBy([(v) => OrderingTerm.asc(v.letter)]))
            .get();
    return [
      for (final r in rows)
        VersionPlan(
          version: ExamVersionCode.fromCode(r.letter)!,
          seed: r.seed,
          questionOrder: (jsonDecode(r.questionOrder) as List).cast<String>(),
          optionOrders: {
            for (final e
                in (jsonDecode(r.optionOrders) as Map<String, dynamic>).entries)
              e.key: (e.value as List).cast<String>(),
          },
          answerKey: [
            for (final k in jsonDecode(r.answerKey) as List)
              (k as List).cast<int>(),
          ],
        ),
    ];
  }

  Future<void> setShuffle(
    String examId, {
    bool? questions,
    bool? options,
  }) async {
    await (_db.update(
      _db.exams,
    )..where((e) => e.id.equals(examId) & e.deletedAt.isNull())).write(
      ExamsCompanion(
        shuffleQuestions: questions == null
            ? const Value.absent()
            : Value(questions),
        shuffleOptions: options == null ? const Value.absent() : Value(options),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Pins exactly [examQuestionIds] (exam_question ids) of the exam.
  Future<void> setPinned(String examId, Set<String> examQuestionIds) =>
      _db.transaction(() async {
        final now = DateTime.now();
        for (final i in await _exams.getItems(examId)) {
          final pin = examQuestionIds.contains(i.examQuestion.id);
          if (pin == i.examQuestion.pinned) continue;
          await (_db.update(
            _db.examQuestions,
          )..where((q) => q.id.equals(i.examQuestion.id))).write(
            ExamQuestionsCompanion(pinned: Value(pin), updatedAt: Value(now)),
          );
        }
      });

  static List<ShuffleQuestion> toShuffleQuestions(
    List<ExamQuestionItem> items,
  ) => [
    for (final i in items)
      () {
        final d = QuestionsRepository.toDraft(i.question);
        return ShuffleQuestion(
          id: i.examQuestion.id,
          optionIds: [for (final o in d.options) o.id],
          correctOptionIds: d.correctOptionIds,
          pinned: i.examQuestion.pinned,
          optionsCanMove: d.type != QuestionType.trueFalse,
        );
      }(),
  ];
}

final examVersionsRepositoryProvider = Provider<ExamVersionsRepository>(
  (ref) => ExamVersionsRepository(ref.watch(appDatabaseProvider)),
);

final examVersionsProvider = StreamProvider.autoDispose
    .family<List<VersionPlan>, String>(
      (ref, examId) => ref.watch(examVersionsRepositoryProvider).watch(examId),
    );
