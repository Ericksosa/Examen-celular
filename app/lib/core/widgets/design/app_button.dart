import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'focus_ring.dart';

enum AppButtonVariant {
  /// Pill in `primary`. One per screen.
  primary,

  /// `azulClaro` pill with deep-blue text. Only on blue or dark backgrounds.
  light,

  /// 1.5 px `text` border on `surface`.
  outline,

  /// No background, `primary` text.
  text,

  /// `danger` pill. Always ask for confirmation before acting.
  destructive,

  /// Transparent pill with a 2 px dashed `primary` border: "add" slots
  /// (new question, from the bank).
  dashed,
}

/// Pill button from DESIGN.md §3. Always has text; the icon is optional and
/// goes on the left. Disabled when [onPressed] is null (no opacity: it uses
/// `disabledBg`/`disabledText` so it stays readable).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.student = false,
    this.expand = false,
    this.compact = false,
    this.height,
  });

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
    this.compact = false,
    this.height,
  }) : variant = AppButtonVariant.outline;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
    this.compact = false,
    this.height,
  }) : variant = AppButtonVariant.text;

  const AppButton.light({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
    this.compact = false,
    this.height,
  }) : variant = AppButtonVariant.light;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
    this.compact = false,
    this.height,
  }) : variant = AppButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final AppButtonVariant variant;

  /// Student mode: taller (56).
  final bool student;

  /// Fill the available width.
  final bool expand;

  /// Smaller pill (44 high, 14 px text) for header actions ("Importar").
  final bool compact;

  /// Overrides the pill height (e.g. 48 for the row of actions of a list).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg, BorderSide? side) = switch (variant) {
      AppButtonVariant.primary => (c.primary, c.onPrimary, null),
      AppButtonVariant.light => (c.azulClaro, c.azulProfundo, null),
      AppButtonVariant.outline => (
        c.surface,
        c.text,
        BorderSide(color: c.text, width: AppSizes.border),
      ),
      AppButtonVariant.text => (Colors.transparent, c.primary, null),
      AppButtonVariant.destructive => (c.danger, c.onDanger, null),
      AppButtonVariant.dashed => (Colors.transparent, c.primary, null),
    };
    final isText = variant == AppButtonVariant.text;
    final isDashed = variant == AppButtonVariant.dashed;
    final height = this.height != null
        ? this.height!
        : isText
        ? AppSizes.minTouch
        : compact
        ? 44.0
        : (student ? AppSizes.buttonStudent : AppSizes.button);

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(AppSizes.minTouch, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: isText
              ? AppSpacing.s12
              : compact
              ? 14
              : AppSpacing.s20,
          vertical: AppSpacing.s8,
        ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: WidgetStatePropertyAll(
        compact
            ? context.type.label.copyWith(fontSize: 14)
            : context.type.label,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? (isText || isDashed ? Colors.transparent : c.disabledBg)
            : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? c.disabledText : fg,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.pressed)
            ? fg.withValues(alpha: 0.12)
            : s.contains(WidgetState.hovered)
            ? fg.withValues(alpha: 0.08)
            : null,
      ),
      side: side == null
          ? null
          : WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled)
                  ? side.copyWith(color: c.disabledBg)
                  : side,
            ),
    );

    final text = Text(label, textAlign: TextAlign.center);
    final child = icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(icon!, size: AppSizes.iconInline),
              SizedBox(width: compact ? 6 : AppSpacing.s8),
              Flexible(child: text),
            ],
          );

    Widget button = TextButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
    if (isDashed) {
      button = CustomPaint(
        foregroundPainter: _DashedPillPainter(
          onPressed == null ? c.disabledText : c.primary,
        ),
        child: button,
      );
    }
    if (expand) button = SizedBox(width: double.infinity, child: button);
    return AppFocusRing(child: button);
  }
}

class _DashedPillPainter extends CustomPainter {
  _DashedPillPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const w = AppSizes.borderStrong;
    final rect = (Offset.zero & size).deflate(w / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(rect.height)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}
