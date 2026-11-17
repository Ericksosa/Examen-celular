import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'bubble.dart';

/// 8 px pill progress bar: `surfaceVariant` track, `primary` fill, with a
/// semantic value.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    required this.semanticLabel,
    required this.semanticValue,
  });

  /// 0–1.
  final double value;
  final String semanticLabel;

  /// Read value, e.g. "12 de 20".
  final String semanticValue;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.full),
        child: SizedBox(
          height: AppSizes.progressBar,
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            backgroundColor: c.surfaceVariant,
            color: c.primary,
            minHeight: AppSizes.progressBar,
          ),
        ),
      ),
    );
  }
}

/// Student progress: one bubble per question. Answered = `primary`, current
/// = `azulClaro` with a ring, pending = empty.
class BubbleProgress extends StatelessWidget {
  const BubbleProgress({
    super.key,
    required this.total,
    required this.answered,
    required this.current,
    required this.semanticLabel,
    required this.semanticValue,
    this.size = AppSizes.bubbleSmall,
  });

  final int total;

  /// Zero-based indexes of answered questions.
  final Set<int> answered;

  /// Zero-based index of the current question.
  final int current;
  final String semanticLabel;
  final String semanticValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.s4,
        runSpacing: AppSpacing.s4,
        children: [
          for (var i = 0; i < total; i++)
            AnswerBubble(
              size: size,
              label: '${i + 1}',
              state: i == current
                  ? BubbleState.current
                  : (answered.contains(i)
                        ? BubbleState.filled
                        : BubbleState.empty),
            ),
        ],
      ),
    );
  }
}

/// How a bubble reads on the scan review screen.
enum ReviewMark {
  /// Not marked.
  none,

  /// Marked by the student (filled `text`).
  marked,

  /// Correct per the key (dashed `success` border).
  key,
}

/// Scan review row: question number + 36–40 px bubbles. A doubtful row gets
/// a `warningContainer` background and a 2 px `warning` outline.
class ReviewBubbleRow extends StatelessWidget {
  const ReviewBubbleRow({
    super.key,
    required this.number,
    required this.letters,
    required this.marks,
    required this.semanticLabel,
    this.doubtful = false,
  }) : assert(letters.length == marks.length);

  final String number;
  final List<String> letters;
  final List<ReviewMark> marks;
  final bool doubtful;

  /// Full description, e.g. "Pregunta 3: marcó B y C. Dudosa".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: doubtful ? c.warningContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.banner),
          border: doubtful
              ? Border.all(color: c.warning, width: AppSizes.borderStrong)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s4,
          ),
          child: Row(
            children: [
              SizedBox(
                width: AppSpacing.s32,
                child: Text(
                  number,
                  style: context.type.label.copyWith(
                    color: doubtful ? c.onWarningContainer : c.text,
                  ),
                ),
              ),
              for (var i = 0; i < letters.length; i++) ...[
                const SizedBox(width: AppSpacing.s8),
                AnswerBubble(
                  size: AppSizes.bubbleReview,
                  label: letters[i],
                  state: switch (marks[i]) {
                    ReviewMark.none => BubbleState.empty,
                    ReviewMark.marked => BubbleState.ink,
                    ReviewMark.key => BubbleState.key,
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
