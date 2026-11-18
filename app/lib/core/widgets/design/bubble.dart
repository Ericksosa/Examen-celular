import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';

/// Visual state of an answer-sheet bubble (DESIGN.md §3 "Burbuja").
enum BubbleState {
  /// Empty: 1.5 px `outline` border.
  empty,

  /// Filled with `primary` (selected / answered / done).
  filled,

  /// Ink: filled with `text` (a mark read from the sheet).
  ink,

  /// Answer key: dashed `success` border.
  key,

  /// Current: `azulClaro` with a deep-blue ring (steps, student progress).
  current,
}

/// Answer-sheet bubble, 22–50 px, optionally with a letter, list number or
/// group code ("3B"). Decorative unless [semanticLabel] is given.
class AnswerBubble extends StatelessWidget {
  const AnswerBubble({
    super.key,
    this.label,
    this.state = BubbleState.empty,
    this.size = AppSizes.bubbleStep,
    this.icon,
    this.semanticLabel,
  });

  final String? label;
  final BubbleState state;
  final double size;

  /// Shown instead of [label] (e.g. a check on a done step).
  final AppIconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color fill, Color fg, Color? border) = switch (state) {
      BubbleState.empty => (c.surface, c.text, c.outline),
      BubbleState.filled => (c.primary, c.onPrimary, null),
      BubbleState.ink => (c.text, c.surface, null),
      BubbleState.key => (c.surface, c.text, null),
      BubbleState.current => (c.azulClaro, c.azulProfundo, c.azulProfundo),
    };
    final borderWidth = state == BubbleState.current
        ? AppSizes.borderStrong
        : AppSizes.border;

    Widget? content;
    if (icon != null) {
      content = AppIcon(icon!, size: size * 0.55, color: fg);
    } else if (label != null) {
      content = Padding(
        padding: EdgeInsets.all(size * 0.14),
        // Letters stay inside the circle at any text scale: they shrink to fit
        // instead of being clipped. The full value is in the semantics.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label!,
            style: context.type.label.copyWith(
              fontSize: math.max(11, size * 0.4),
              height: 1,
              color: fg,
            ),
          ),
        ),
      );
    }

    Widget bubble = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BubblePainter(
          fill: fill,
          border: state == BubbleState.key ? c.success : border,
          borderWidth: state == BubbleState.key
              ? AppSizes.borderStrong
              : borderWidth,
          dashed: state == BubbleState.key,
        ),
        child: Center(child: content),
      ),
    );

    if (semanticLabel != null) {
      bubble = Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: bubble,
      );
    } else {
      bubble = ExcludeSemantics(child: bubble);
    }
    return bubble;
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.fill,
    required this.border,
    required this.borderWidth,
    required this.dashed,
  });

  final Color fill;
  final Color? border;
  final double borderWidth;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = fill);
    if (border == null) return;
    final stroke = Paint()
      ..color = border!
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    final r = radius - borderWidth / 2;
    if (!dashed) {
      canvas.drawCircle(center, r, stroke);
      return;
    }
    final circumference = 2 * math.pi * r;
    final dashes = math.max(8, (circumference / 6).floor());
    final sweep = 2 * math.pi / dashes;
    final rect = Rect.fromCircle(center: center, radius: r);
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, stroke);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill ||
      old.border != border ||
      old.borderWidth != borderWidth ||
      old.dashed != dashed;
}

/// 8 px status dot used inside chips.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.statusDot,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Brand mark: four bubbles, the third one filled.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 20, this.onBlue = true});

  final double size;

  /// On the blue header (light strokes) or on a light surface.
  final bool onBlue;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stroke = onBlue ? c.onBrandMuted : c.textMuted;
    final fill = onBlue ? c.azulClaro : c.primaryContainer;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) SizedBox(width: size / 4),
            SizedBox.square(
              dimension: size,
              child: CustomPaint(
                painter: _BubblePainter(
                  fill: i == 2 ? fill : Colors.transparent,
                  border: i == 2 ? null : stroke,
                  borderWidth: AppSizes.borderStrong,
                  dashed: false,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Round checkbox: a 26 px bubble, checked = `primary` + white check.
/// The whole row (bubble + label) is the touch target (≥ 48).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        child: InkWell(
          onTap: enabled ? () => onChanged!(!value) : null,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Row(
              children: [
                AnswerBubble(
                  size: AppSizes.bubbleCheckbox,
                  state: value ? BubbleState.filled : BubbleState.empty,
                  icon: value ? AppIcons.check : null,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    label,
                    style: context.type.body.copyWith(
                      color: enabled ? c.text : c.disabledText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
