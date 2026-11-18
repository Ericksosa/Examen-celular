import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'bubble.dart';

/// Step indicator (DESIGN.md §3 "Pasos", ExamenDetalle.dc.html): steps in a
/// row, each a 30 px numbered bubble with its label beside it. Done =
/// `primary` with a check, current = `azulClaro` with a deep-blue ring,
/// pending = empty. Each step announces "Paso n de total: label, state".
class AppSteps extends StatelessWidget {
  const AppSteps({
    super.key,
    required this.labels,
    required this.current,
    this.semanticLabel,
  });

  final List<String> labels;

  /// Zero-based index of the current step.
  final int current;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Row(
        spacing: 6,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final done = i < current;
                  final isCurrent = i == current;
                  final state = done
                      ? l10n.stepStateDone
                      : (isCurrent
                            ? l10n.stepStateCurrent
                            : l10n.stepStatePending);
                  return Semantics(
                    container: true,
                    label: l10n.stepSemantics(
                      i + 1,
                      labels.length,
                      labels[i],
                      state,
                    ),
                    excludeSemantics: true,
                    child: Row(
                      spacing: AppSpacing.s8,
                      children: [
                        AnswerBubble(
                          size: AppSizes.bubbleStep,
                          label: '${i + 1}',
                          icon: done ? AppIcons.check : null,
                          state: done
                              ? BubbleState.filled
                              : (isCurrent
                                    ? BubbleState.current
                                    : BubbleState.empty),
                        ),
                        Flexible(
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.bodySmall.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isCurrent || done ? c.text : c.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact step indicator (Importar): "Paso 2 de 3 · …" in `primary` and a
/// row of small bubbles, filled up to the current step.
class AppDotSteps extends StatelessWidget {
  const AppDotSteps({
    super.key,
    required this.caption,
    required this.current,
    required this.total,
  });

  final String caption;

  /// Zero-based.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      label: caption,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(
            caption,
            style: context.type.label.copyWith(fontSize: 14, color: c.primary),
          ),
          Row(
            spacing: 6,
            children: [
              for (var i = 0; i < total; i++)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= current ? c.primary : Colors.transparent,
                    border: i <= current
                        ? null
                        : Border.all(color: c.outline, width: AppSizes.border),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
