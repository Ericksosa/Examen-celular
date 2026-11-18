import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'bubble.dart';
import 'focus_ring.dart';

/// Student answer option (DESIGN.md §3): full width, min height 70,
/// radius 16, letter in a 42 px bubble. Selected = 2 px `primary` border,
/// `primaryContainer` background, filled bubble and a check.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.letter,
    required this.child,
    required this.selected,
    required this.onTap,
  });

  final String letter;

  /// Option content (text or markup).
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? c.primaryContainer : c.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(
            color: selected ? c.primary : c.outline,
            width: selected ? AppSizes.borderStrong : AppSizes.border,
          ),
        ),
        child: AppPressable(
          onTap: onTap,
          selected: selected,
          borderRadius: AppRadii.card,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.answerOptionMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                children: [
                  AnswerBubble(
                    size: AppSizes.bubbleOption,
                    label: letter,
                    state: selected ? BubbleState.filled : BubbleState.empty,
                  ),
                  const SizedBox(width: AppSpacing.s12 + 2),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: t.examOption.copyWith(
                        color: c.text,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      child: child,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppSpacing.s8),
                    AppIcon(AppIcons.check, color: c.primary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
