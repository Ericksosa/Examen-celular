import '../../../core/database/app_database.dart';

/// A question of the exam, in the teacher's order.
class ResultQuestion {
  const ResultQuestion({
    required this.id,
    required this.stem,
    this.correct = const {},
    this.voided = false,
    this.tags = const [],
  });

  /// exam_question id.
  final String id;

  /// Markup text.
  final String stem;

  /// Correct options in the teacher's order (0 = A).
  final Set<int> correct;

  /// Voided: counts for nobody.
  final bool voided;

  /// Names of its curriculum tags (competencies, areas…).
  final List<String> tags;
}

/// Share of correct answers among the questions with one tag.
class TagStat {
  const TagStat({
    required this.name,
    required this.correctShare,
    required this.questions,
  });

  final String name;
  final double correctShare;
  final int questions;
}

/// One corrected sheet, graded with the current key.
class GradedSheet {
  const GradedSheet({
    required this.submissionId,
    required this.studentId,
    required this.studentName,
    required this.listNumber,
    required this.version,
    required this.score,
    required this.maxScore,
    required this.grade,
    required this.chosen,
    required this.correct,
    this.doubtful = 0,
  });

  final String submissionId;
  final String? studentId;
  final String? studentName;
  final int? listNumber;
  final String version;
  final double score;
  final double maxScore;
  final double grade;

  /// exam_question id -> chosen option in the teacher's order (null = blank).
  final Map<String, int?> chosen;

  /// exam_question id -> answered correctly.
  final Map<String, bool> correct;
  final int doubtful;
}

/// Per question: share of correct answers and the wrong option most chosen.
class QuestionStat {
  const QuestionStat({
    required this.number,
    required this.question,
    required this.correctShare,
    required this.answered,
    this.commonWrongOption,
  });

  /// 1-based, in the teacher's order.
  final int number;
  final ResultQuestion question;

  /// 0..1.
  final double correctShare;
  final int answered;

  /// Option index (teacher's order) most chosen by those who failed.
  final int? commonWrongOption;
}

/// Everything Resultados shows (task 1.8 / 1.9). Pure computation.
class ExamResults {
  const ExamResults({
    required this.exam,
    required this.groupName,
    required this.groupSubject,
    required this.studentCount,
    required this.passMark,
    required this.sheets,
    required this.questions,
    required this.histogram,
  });

  final Exam exam;
  final String groupName;
  final String groupSubject;
  final int studentCount;

  /// Passing grade on the exam scale.
  final double passMark;
  final List<GradedSheet> sheets;

  /// In the teacher's order.
  final List<QuestionStat> questions;

  /// Sheets per grade band: <60 %, 60–69 %, 70–79 %, 80–89 %, ≥90 %.
  final List<int> histogram;

  /// Lower bounds of the bands as a share of the scale.
  static const List<double> bands = [0, 0.6, 0.7, 0.8, 0.9];

  double get scale => exam.gradeScale;

  double? get average => sheets.isEmpty
      ? null
      : ((sheets.fold(0.0, (a, s) => a + s.grade) / sheets.length) * 10)
                .round() /
            10;

  int get passed => sheets.where((s) => s.grade >= passMark).length;

  double? get highest => sheets.isEmpty
      ? null
      : sheets.map((s) => s.grade).reduce((a, b) => a > b ? a : b);

  double? get lowest => sheets.isEmpty
      ? null
      : sheets.map((s) => s.grade).reduce((a, b) => a < b ? a : b);

  /// Per curriculum tag, worst first (questions without tags are left out).
  List<TagStat> get byTag {
    final right = <String, int>{};
    final total = <String, int>{};
    final count = <String, int>{};
    for (final q in questions) {
      if (q.question.voided) continue;
      for (final tag in q.question.tags) {
        count.update(tag, (n) => n + 1, ifAbsent: () => 1);
        for (final s in sheets) {
          final ok = s.correct[q.question.id];
          if (ok == null) continue;
          total.update(tag, (n) => n + 1, ifAbsent: () => 1);
          if (ok) right.update(tag, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    return [
      for (final t in total.keys)
        TagStat(
          name: t,
          correctShare: (right[t] ?? 0) / total[t]!,
          questions: count[t]!,
        ),
    ]..sort((a, b) => a.correctShare.compareTo(b.correctShare));
  }

  /// Lowest share of correct answers (ties: the first one).
  QuestionStat? get hardest {
    QuestionStat? worst;
    for (final q in questions) {
      if (q.answered == 0 || q.question.voided) continue;
      if (worst == null || q.correctShare < worst.correctShare) worst = q;
    }
    return worst;
  }

  /// Questions to review: under 70 % correct, worst first.
  List<QuestionStat> get toReinforce => [
    for (final q in questions)
      if (q.answered > 0 && !q.question.voided && q.correctShare < 0.7) q,
  ]..sort((a, b) => a.correctShare.compareTo(b.correctShare));

  /// The two neighbouring bands with the most sheets (the "majority").
  (int, int)? get majority {
    if (sheets.isEmpty) return null;
    var best = 0;
    for (var i = 1; i < histogram.length - 1; i++) {
      if (histogram[i] + histogram[i + 1] >
          histogram[best] + histogram[best + 1]) {
        best = i;
      }
    }
    // An empty band at either end does not belong to the majority.
    if (histogram[best] == 0) return (best + 1, best + 1);
    if (histogram[best + 1] == 0) return (best, best);
    return (best, best + 1);
  }

  /// Band of a grade.
  int bandOf(double grade) {
    final share = scale == 0 ? 0 : grade / scale;
    for (var i = bands.length - 1; i >= 0; i--) {
      if (share >= bands[i] - 1e-9) return i;
    }
    return 0;
  }

  static ExamResults compute({
    required Exam exam,
    required String groupName,
    required String groupSubject,
    required int studentCount,
    required double passMark,
    required List<ResultQuestion> questions,
    required List<String> originalOrder,
    required List<GradedSheet> sheets,
  }) {
    final stats = <QuestionStat>[];
    for (final (i, q) in questions.indexed) {
      var right = 0;
      var answered = 0;
      final wrong = <int, int>{};
      for (final s in sheets) {
        if (!s.correct.containsKey(q.id)) continue;
        answered++;
        if (s.correct[q.id]!) {
          right++;
        } else if (s.chosen[q.id] != null) {
          wrong.update(s.chosen[q.id]!, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      int? common;
      for (final e in wrong.entries) {
        if (common == null || e.value > wrong[common]!) common = e.key;
      }
      stats.add(
        QuestionStat(
          number: i + 1,
          question: q,
          correctShare: answered == 0 ? 0 : right / answered,
          answered: answered,
          commonWrongOption: common,
        ),
      );
    }
    final results = ExamResults(
      exam: exam,
      groupName: groupName,
      groupSubject: groupSubject,
      studentCount: studentCount,
      passMark: passMark,
      sheets: sheets,
      questions: stats,
      histogram: List.filled(bands.length, 0),
    );
    for (final s in sheets) {
      results.histogram[results.bandOf(s.grade)]++;
    }
    return results;
  }
}
