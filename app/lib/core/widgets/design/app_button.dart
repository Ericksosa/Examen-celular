import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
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
  });

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
  }) : variant = AppButtonVariant.outline;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.light({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
  }) : variant = AppButtonVariant.light;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.student = false,
    this.expand = false,
  }) : variant = AppButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;

  /// Student mode: taller (56).
  final bool student;

  /// Fill the available width.
  final bool expand;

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
    };
    final isText = variant == AppButtonVariant.text;
    final height = isText
        ? AppSizes.minTouch
        : (student ? AppSizes.buttonStudent : AppSizes.button);

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(AppSizes.minTouch, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: isText ? AppSpacing.s12 : AppSpacing.s20,
          vertical: AppSpacing.s8,
        ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: WidgetStatePropertyAll(context.type.label),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? (isText ? Colors.transparent : c.disabledBg)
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
              Icon(icon, size: AppSizes.iconInline),
              const SizedBox(width: AppSpacing.s8),
              Flexible(child: text),
            ],
          );

    Widget button = TextButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
    if (expand) button = SizedBox(width: double.infinity, child: button);
    return AppFocusRing(child: button);
  }
}
