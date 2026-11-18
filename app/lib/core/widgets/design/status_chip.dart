import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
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
    this.small = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Filter row of lists: 38 px, 13 px bold text (tabs are 40 px, 14 px).
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // 38–40 px visual pill inside a 48 px touch target.
    return AppPressable(
      onTap: onTap,
      selected: selected,
      borderRadius: AppRadii.full,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Center(
          widthFactor: 1,
          child: Container(
            constraints: BoxConstraints(
              minHeight: small ? 38 : AppSizes.pillTab,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: small ? 15 : AppSpacing.s16,
              vertical: AppSpacing.s8,
            ),
            decoration: ShapeDecoration(
              color: selected ? c.text : c.surface,
              shape: StadiumBorder(
                side: selected
                    ? BorderSide.none
                    : BorderSide(color: c.outline, width: AppSizes.border),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.type.label.copyWith(
                fontSize: small ? 13 : 14,
                fontWeight: selected || small
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: selected ? c.background : c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide segment of a two-option switch (Mensual / Anual, Estudiantes /
/// Exámenes): 46 px pill; selected = filled `text`, else 1.5 px `outline`.
class AppSegmentPill extends StatelessWidget {
  const AppSegmentPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 46,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppPressable(
      onTap: onTap,
      selected: selected,
      borderRadius: AppRadii.full,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: selected ? c.text : c.surface,
          shape: StadiumBorder(
            side: selected
                ? BorderSide.none
                : BorderSide(color: c.outline, width: AppSizes.border),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.type.label.copyWith(
            color: selected ? c.background : c.text,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Option pill of a small single choice (Papel: Carta / A4): 48 px;
/// selected = 2 px `primary` border, `primaryContainer` fill, check icon.
class AppChoicePill extends StatelessWidget {
  const AppChoicePill({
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
    final fg = selected ? c.primary : c.text;
    return AppPressable(
      onTap: onTap,
      selected: selected,
      borderRadius: AppRadii.full,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: selected ? c.primaryContainer : c.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? c.primary : c.outline,
              width: selected ? AppSizes.borderStrong : AppSizes.border,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (selected) AppIcon(AppIcons.check, size: 18, color: fg),
            Flexible(
              child: Text(
                label,
                style: context.type.label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filter that opens a list (Banco: Grado ⌄, Área ⌄, Tipo ⌄): outlined pill
/// with a chevron; filled `text` while a value is chosen.
class AppDropdownPill extends StatelessWidget {
  const AppDropdownPill({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = active ? c.background : c.text;
    return AppPressable(
      onTap: onTap,
      selected: active,
      borderRadius: AppRadii.full,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Center(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
            decoration: ShapeDecoration(
              color: active ? c.text : c.surface,
              shape: StadiumBorder(
                side: active
                    ? BorderSide.none
                    : BorderSide(color: c.outline, width: AppSizes.border),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.label.copyWith(fontSize: 14, color: fg),
                  ),
                ),
                AppIcon(AppIcons.chevronDown, size: 18, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet with a list of choices; the current one is checked. Returns
/// a record so that choosing `null` ("Todos") differs from dismissing.
Future<({T? value})?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T?, String)> options,
  required T? selected,
}) => showModalBottomSheet<({T? value})>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheet) {
    final c = sheet.colors;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: sheet.type.section.copyWith(color: c.text),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  for (final (value, label) in options)
                    Semantics(
                      selected: value == selected,
                      child: ListTile(
                        title: Text(
                          label,
                          style: sheet.type.bodyMedium.copyWith(color: c.text),
                        ),
                        trailing: value == selected
                            ? AppIcon(AppIcons.check, color: c.primary)
                            : null,
                        onTap: () => Navigator.of(sheet).pop((value: value)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);
