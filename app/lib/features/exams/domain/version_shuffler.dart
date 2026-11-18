import '../../print/domain/sheet_qr_payload.dart' show ExamVersion;

/// One question of the exam as the shuffler sees it.
class ShuffleQuestion {
  const ShuffleQuestion({
    required this.id,
    required this.optionIds,
    required this.correctOptionIds,
    this.pinned = false,
    this.optionsCanMove = true,
  });

  /// exam_question id.
  final String id;
  final List<String> optionIds;
  final Set<String> correctOptionIds;

  /// Keeps its position in every version.
  final bool pinned;

  /// False for true/false (Verdadero always goes first).
  final bool optionsCanMove;
}

/// Shuffle settings of an exam.
class ShuffleSettings {
  const ShuffleSettings({
    this.shuffleQuestions = true,
    this.shuffleOptions = true,
  });

  final bool shuffleQuestions;
  final bool shuffleOptions;

  /// With nothing to shuffle every version would be the same: print one.
  int get versionCount => shuffleQuestions || shuffleOptions ? 4 : 1;
}

/// One version of the exam: order of the questions, order of each
/// question's options and the answer key.
class VersionPlan {
  const VersionPlan({
    required this.version,
    required this.seed,
    required this.questionOrder,
    required this.optionOrders,
    required this.answerKey,
  });

  final ExamVersion version;
  final int seed;

  /// Question ids in this version's order.
  final List<String> questionOrder;

  /// Question id -> option ids in this version's order.
  final Map<String, List<String>> optionOrders;

  /// Per position: indexes of the correct options (0 = A).
  final List<List<int>> answerKey;
}

/// Builds exam versions. Deterministic: the same seed and the same questions
/// give the same version on any device (its own PRNG, not `dart:math`,
/// whose sequence is not guaranteed across platforms).
///
/// Version A keeps the teacher's order; B, C and D are shuffled.
abstract final class VersionShuffler {
  static VersionPlan build({
    required ExamVersion version,
    required int seed,
    required List<ShuffleQuestion> questions,
    required ShuffleSettings settings,
  }) {
    final original = version == ExamVersion.a;
    final rng = SeededRandom(seed);

    // Questions: shuffle the free positions only; pinned ones stay.
    final order = [for (final q in questions) q];
    if (!original && settings.shuffleQuestions) {
      final free = [
        for (final (i, q) in questions.indexed)
          if (!q.pinned) i,
      ];
      final moved = [for (final i in free) questions[i]];
      rng.shuffle(moved);
      for (final (k, i) in free.indexed) {
        order[i] = moved[k];
      }
    }

    // Options: one shuffle per question, in the original question order so
    // a question's options do not depend on where it landed.
    final optionOrders = <String, List<String>>{};
    for (final q in questions) {
      final options = [...q.optionIds];
      if (!original && settings.shuffleOptions && q.optionsCanMove) {
        rng.shuffle(options);
      }
      optionOrders[q.id] = options;
    }

    return VersionPlan(
      version: version,
      seed: seed,
      questionOrder: [for (final q in order) q.id],
      optionOrders: optionOrders,
      answerKey: [
        for (final q in order)
          [
            for (final (j, o) in optionOrders[q.id]!.indexed)
              if (q.correctOptionIds.contains(o)) j,
          ],
      ],
    );
  }

  /// The versions to print, A first.
  static List<VersionPlan> buildAll({
    required Map<ExamVersion, int> seeds,
    required List<ShuffleQuestion> questions,
    required ShuffleSettings settings,
  }) => [
    for (final v in ExamVersion.values.take(settings.versionCount))
      build(
        version: v,
        seed: seeds[v]!,
        questions: questions,
        settings: settings,
      ),
  ];

  /// Version given to the student at [listIndex] (0-based position in the
  /// list): alternated A, B, C, D, A…
  static ExamVersion versionFor(int listIndex, int versionCount) =>
      ExamVersion.values[listIndex % versionCount];
}

/// Small deterministic PRNG (xorshift32). Uses only shifts, xor and masks,
/// so it gives the same numbers on the Dart VM and on the web.
class SeededRandom {
  SeededRandom(int seed) : _state = _mix(seed);

  int _state;

  static int _mix(int seed) {
    // Spread nearby seeds apart; never 0 (xorshift would stay at 0).
    var x = (seed ^ 0x9E3779B9) & 0xFFFFFFFF;
    x = (x ^ (x >> 16)) & 0xFFFFFFFF;
    return x == 0 ? 0x6D2B79F5 : x;
  }

  int _next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state;
  }

  /// Uniform in `0..max-1` (rejection sampling, no modulo bias).
  int nextInt(int max) {
    assert(max > 0);
    final limit = 0x100000000 - (0x100000000 % max);
    while (true) {
      final r = _next();
      if (r < limit) return r % max;
    }
  }

  /// Fisher–Yates.
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
