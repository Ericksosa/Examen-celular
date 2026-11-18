/// Result of grading one sheet.
class GradeResult {
  const GradeResult({
    required this.score,
    required this.maxScore,
    required this.grade,
    required this.correct,
  });

  final double score;
  final double maxScore;

  /// Score converted to the exam scale (0..scale), 2 decimals.
  final double grade;

  /// Per position: true/false, or null when the question is voided.
  final List<bool?> correct;
}

/// Pure grading (task 1.8): compares the answers with the key of the
/// sheet's version.
abstract final class Grader {
  /// [key]: correct option indexes per position (any of them counts).
  /// [points]: points per position. [answers]: chosen option or null
  /// (blank or more than one mark). [voided] positions count for nobody.
  static GradeResult grade({
    required List<List<int>> key,
    required List<double> points,
    required List<int?> answers,
    required double scale,
    Set<int> voided = const {},
  }) {
    assert(key.length == points.length);
    var score = 0.0;
    var max = 0.0;
    final correct = <bool?>[];
    for (var i = 0; i < key.length; i++) {
      if (voided.contains(i)) {
        correct.add(null);
        continue;
      }
      max += points[i];
      final a = i < answers.length ? answers[i] : null;
      final ok = a != null && key[i].contains(a);
      if (ok) score += points[i];
      correct.add(ok);
    }
    return GradeResult(
      score: _round(score),
      maxScore: _round(max),
      grade: max == 0 ? 0 : _round(score / max * scale),
      correct: correct,
    );
  }

  /// Passing grade on [examScale] for a pass mark set on [prefScale]
  /// (70 on 0–100 is 14 on 0–20).
  static double passMarkFor({
    required double passMark,
    required double prefScale,
    required double examScale,
  }) => prefScale == 0 ? 0 : _round(passMark / prefScale * examScale);

  static double _round(double v) => (v * 100).round() / 100;
}
