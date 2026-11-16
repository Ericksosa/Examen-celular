import 'dart:math' as math;

/// How a single bubble was read.
enum BubbleState { empty, filled, ambiguous }

/// How a question was read.
enum QuestionState {
  /// Exactly one bubble clearly filled, nothing else suspicious.
  answered,

  /// No bubble filled.
  blank,

  /// Two or more bubbles clearly filled.
  multiple,

  /// Something in the grey zone (half-erased, faint or stray mark), or the
  /// darkest two bubbles are too close to call. Needs teacher review.
  uncertain,
}

class QuestionReading {
  const QuestionReading({
    required this.state,
    required this.selected,
    required this.fills,
    required this.bubbles,
    required this.confidence,
  });

  final QuestionState state;

  /// Chosen option for [QuestionState.answered]; for
  /// [QuestionState.uncertain] the best guess to pre-select in the review
  /// screen; null otherwise.
  final int? selected;

  /// Darkness of each option, 0 (paper) to 1 (solid ink).
  final List<double> fills;
  final List<BubbleState> bubbles;

  /// 0–1. How clearly the reading is separated from the decision thresholds.
  final double confidence;

  /// Whether the review screen should highlight this question.
  bool get isDoubtful =>
      state == QuestionState.multiple || state == QuestionState.uncertain;
}

/// Thresholds used for one sheet.
class FillThresholds {
  const FillThresholds({required this.empty, required this.filled});

  /// At or below: the bubble is empty.
  final double empty;

  /// Above: the bubble is filled. In between: ambiguous.
  final double filled;

  BubbleState stateOf(double fill) => fill > filled
      ? BubbleState.filled
      : fill <= empty
      ? BubbleState.empty
      : BubbleState.ambiguous;
}

/// Turns raw bubble darkness into answers.
///
/// Thresholds are calibrated per sheet from all of its bubbles (two-means), so
/// the same code works for pencil and pen, and for light or dark photocopies.
/// Fixed bounds keep a sheet with no marks (or all marked) from producing
/// absurd thresholds.
class BubbleClassifier {
  const BubbleClassifier();

  /// Fallback thresholds when the sheet has no clear empty/filled split.
  static const FillThresholds fallback = FillThresholds(
    empty: 0.25,
    filled: 0.5,
  );

  /// Minimum gap between the empty and filled clusters to trust calibration.
  static const double minClusterGap = 0.3;

  /// [fills] has one list per question, one darkness value per option.
  List<QuestionReading> classify(List<List<double>> fills) {
    final t = calibrate([for (final q in fills) ...q]);
    return [for (final q in fills) classifyQuestion(q, t)];
  }

  FillThresholds calibrate(List<double> all) {
    if (all.isEmpty) return fallback;
    final (lo, hi) = _twoMeans(all);
    if (hi - lo < minClusterGap) return fallback;
    final empty = (lo + 0.35 * (hi - lo)).clamp(0.15, 0.40);
    final filled = (lo + 0.65 * (hi - lo)).clamp(empty + 0.1, 0.65);
    return FillThresholds(empty: empty, filled: filled);
  }

  QuestionReading classifyQuestion(List<double> fills, FillThresholds t) {
    final states = [for (final f in fills) t.stateOf(f)];
    final filledCount = states.where((s) => s == BubbleState.filled).length;
    final ambiguousCount = states
        .where((s) => s == BubbleState.ambiguous)
        .length;

    final order = List.generate(fills.length, (i) => i)
      ..sort((a, b) => fills[b].compareTo(fills[a]));
    final top = order.first;
    final second = order.length > 1 ? fills[order[1]] : 0.0;
    final span = math.max(t.filled - t.empty, 1e-6);

    QuestionState state;
    int? selected;
    double confidence;
    if (filledCount >= 2) {
      state = QuestionState.multiple;
      confidence = ((second - t.filled) / span).clamp(0.0, 1.0);
    } else if (filledCount == 1 && ambiguousCount == 0) {
      state = QuestionState.answered;
      selected = top;
      final above = (fills[top] - t.filled) / span;
      final below = (t.empty - second) / span;
      confidence = math.min(1.0, math.min(above, below) + 0.5).clamp(0.0, 1.0);
    } else if (filledCount == 1 || ambiguousCount > 0) {
      state = QuestionState.uncertain;
      selected = top;
      confidence = 0;
    } else {
      state = QuestionState.blank;
      confidence = ((t.empty - fills[top]) / span + 0.5).clamp(0.0, 1.0);
    }

    return QuestionReading(
      state: state,
      selected: selected,
      fills: List.unmodifiable(fills),
      bubbles: List.unmodifiable(states),
      confidence: confidence,
    );
  }

  /// One-dimensional two-means; returns the (low, high) cluster centres.
  static (double, double) _twoMeans(List<double> values) {
    var lo = values.reduce(math.min);
    var hi = values.reduce(math.max);
    if (hi - lo < 1e-9) return (lo, hi);
    for (var i = 0; i < 20; i++) {
      final mid = (lo + hi) / 2;
      var sumLo = 0.0, nLo = 0, sumHi = 0.0, nHi = 0;
      for (final v in values) {
        if (v <= mid) {
          sumLo += v;
          nLo++;
        } else {
          sumHi += v;
          nHi++;
        }
      }
      final newLo = nLo == 0 ? lo : sumLo / nLo;
      final newHi = nHi == 0 ? hi : sumHi / nHi;
      if ((newLo - lo).abs() < 1e-6 && (newHi - hi).abs() < 1e-6) break;
      lo = newLo;
      hi = newHi;
    }
    return (lo, hi);
  }
}
