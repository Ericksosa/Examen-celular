import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'bubble.dart';

/// Step indicator (DESIGN.md §3 "Pasos"): 30 px numbered bubbles; done =
/// `primary` with a check, current = `azulClaro` with a deep-blue ring,
/// pending = empty. Each step announces "Paso n de total: label, state".
class AppSteps extends StatelessWidget {
  const AppSteps({super.key, required this.labels, required this.current});

  final List<String> labels;

  /// Zero-based index of the current step.
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      final done = i < current;
      final isCurrent = i == current;
      final state = done
          ? l10n.stepStateDone
          : (isCurrent ? l10n.stepStateCurrent : l10n.stepStatePending);
      if (i > 0) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSizes.bubbleStep / 2,
                left: AppSpacing.s4,
                right: AppSpacing.s4,
              ),
              child: Divider(
                height: AppSizes.borderStrong,
                thickness: AppSizes.borderStrong,
                color: done || isCurrent ? c.primary : c.outlineSubtle,
              ),
            ),
          ),
        );
      }
      children.add(
        // Steps share the width with the connectors (2:1), so labels wrap
        // instead of overflowing on narrow phones or with large text.
        Flexible(
          flex: 2,
          child: Semantics(
            label: l10n.stepSemantics(i + 1, labels.length, labels[i], state),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnswerBubble(
                  size: AppSizes.bubbleStep,
                  label: '${i + 1}',
                  icon: done ? Icons.check_rounded : null,
                  state: done
                      ? BubbleState.filled
                      : (isCurrent ? BubbleState.current : BubbleState.empty),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: context.type.caption.copyWith(
                    color: isCurrent ? c.text : c.textMuted,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
