import 'exam_results.dart';

/// Two sheets with many identical wrong answers.
class SimilarPair {
  const SimilarPair({
    required this.a,
    required this.b,
    required this.sameWrong,
    required this.share,
  });

  final GradedSheet a;
  final GradedSheet b;

  /// Questions both got wrong choosing the same option.
  final int sameWrong;

  /// [sameWrong] over the smaller number of wrong answers of the two.
  final double share;
}

/// What the semaphore saw for one student in Modo Aula.
class LiveTrace {
  const LiveTrace({this.counts = const {}, this.approvedAt, this.submittedAt});

  /// Event kind (`hidden`, `blur`, `fullscreen_exit`…) -> how many times.
  final Map<String, int> counts;
  final DateTime? approvedAt;
  final DateTime? submittedAt;

  Duration? get duration => approvedAt == null || submittedAt == null
      ? null
      : submittedAt!.difference(approvedAt!);

  /// Left the app or shared the screen with another one (split screen).
  int get leftApp => (counts['hidden'] ?? 0) + (counts['split_screen'] ?? 0);
  int get leftMoment =>
      (counts['blur'] ?? 0) + (counts['fullscreen_exit'] ?? 0);
}

/// Integrity "signals" of an exam (PLAN 2.10). They are hints for the
/// teacher to look at, never proof: the wording in the UI says so.
abstract final class IntegritySignals {
  /// Pairs with at least [minSame] identical wrong answers that are at
  /// least [minShare] of the smaller number of wrong answers.
  static List<SimilarPair> similarPairs(
    ExamResults r, {
    int minSame = 3,
    double minShare = 0.6,
  }) {
    final out = <SimilarPair>[];
    final ids = [
      for (final q in r.questions)
        if (!q.question.voided) q.question.id,
    ];
    final sheets = r.sheets;
    for (var i = 0; i < sheets.length; i++) {
      for (var j = i + 1; j < sheets.length; j++) {
        final a = sheets[i], b = sheets[j];
        var same = 0, wrongA = 0, wrongB = 0;
        for (final id in ids) {
          final ca = a.chosen[id], cb = b.chosen[id];
          final wa = ca != null && !(a.correct[id] ?? false);
          final wb = cb != null && !(b.correct[id] ?? false);
          if (wa) wrongA++;
          if (wb) wrongB++;
          if (wa && wb && ca == cb) same++;
        }
        final smaller = wrongA < wrongB ? wrongA : wrongB;
        if (same >= minSame && smaller > 0 && same / smaller >= minShare) {
          out.add(
            SimilarPair(a: a, b: b, sameWrong: same, share: same / smaller),
          );
        }
      }
    }
    return out..sort((x, y) => y.sameWrong.compareTo(x.sameWrong));
  }

  /// Students who submitted in less than [fraction] of the median time.
  static Set<String> tooFast(
    Map<String, LiveTrace> traces, {
    double fraction = 0.3,
  }) {
    final times = [
      for (final t in traces.values)
        if (t.duration case final d?) d.inSeconds,
    ]..sort();
    if (times.length < 4) return const {};
    final median = times[times.length ~/ 2];
    return {
      for (final e in traces.entries)
        if (e.value.duration case final d? when d.inSeconds < median * fraction)
          e.key,
    };
  }
}
