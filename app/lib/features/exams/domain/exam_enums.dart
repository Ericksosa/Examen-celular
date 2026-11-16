/// How the exam is taken. Phase 1: printed only (live mode is phase 2).
enum ExamMode { printed }

enum ExamStatus {
  /// Being written.
  draft,

  /// Ready to print / scan.
  ready,

  /// All sheets corrected.
  graded,
}

abstract final class ExamScoring {
  /// Sum of points, rounded to 2 decimals to avoid 0.1 + 0.2 artifacts.
  static double totalPoints(Iterable<double> points) =>
      (points.fold(0.0, (a, b) => a + b) * 100).round() / 100;

  /// Points as the teacher writes them: "2", "1.5".
  static String format(double p) =>
      p == p.truncateToDouble() ? '${p.toInt()}' : '$p';
}
