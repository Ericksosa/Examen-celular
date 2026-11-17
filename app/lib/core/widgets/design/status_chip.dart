import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'bubble.dart';
import 'focus_ring.dart';
import 'tone.dart';

/// Status chip from DESIGN.md §3: pill with an 8 px bubble in the status
/// color before the text. Mapping: Borrador = neutral; Listo para imprimir /
/// Escaneando = info; Corregido = success; Descartado / Dudoso = warning;
/// nota baja = danger; Nuevo = accent.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final t = tone.resolve(context.colors);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.container,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s8,
          AppSpacing.s4,
          AppSpacing.s12,
          AppSpacing.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusDot(color: t.content),
            const SizedBox(width: AppSpacing.s8 - 2),
            Flexible(
              child: Text(
                label,
                style: context.type.label.copyWith(
                  fontSize: 12,
                  color: t.content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filter or tab pill (38–40 px): active = filled `text` with light text;
/// inactive = `outline` border.
class AppFilterPill extends StatelessWidget {
  const AppFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // 40 px visual pill inside a 48 px touch target.
    return AppPressable(
      onTap: onTap,
      selected: selected,
      borderRadius: AppRadii.full,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Center(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.pillTab),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s8,
            ),
            decoration: ShapeDecoration(
              color: selected ? c.text : c.surface,
              shape: StadiumBorder(
                side: selected
                    ? BorderSide.none
                    : BorderSide(color: c.outline, width: AppSizes.borderThin),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.type.label.copyWith(
                fontSize: 14,
                color: selected ? c.background : c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
