import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'focus_ring.dart';

/// Grouped list of Configuración (Ajustes.dc.html): small uppercase label
/// and a white card whose rows are separated by `outlineSubtle`.
class AppSettingsGroup extends StatelessWidget {
  const AppSettingsGroup({super.key, this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Semantics(
              header: true,
              child: Text(
                label!.toUpperCase(),
                style: context.type.caption.copyWith(
                  color: c.textMuted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.96,
                ),
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: c.outlineSubtle,
              width: AppSizes.borderThin,
            ),
            boxShadow: AppShadows.card(c),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: AppSizes.borderThin,
                      thickness: AppSizes.borderThin,
                      color: c.outlineSubtle,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One row: optional icon, label, value in `textMuted` and a chevron.
class AppSettingsRow extends StatelessWidget {
  const AppSettingsRow({
    super.key,
    required this.label,
    this.value,
    this.icon,
    this.onTap,
    this.trailing,
  });

  final String label;
  final String? value;
  final AppIconData? icon;
  final VoidCallback? onTap;

  /// Replaces value + chevron (e.g. a switch).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          spacing: 14,
          children: [
            if (icon != null) AppIcon(icon!, size: 20, color: c.text),
            Expanded(
              child: Row(
                children: [
                  // Wraps instead of overflowing with large text.
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(
                        label,
                        style: t.body.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w500,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                  if (trailing == null &&
                      value != null &&
                      value!.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall.copyWith(color: c.textMuted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              AppIcon(
                AppIcons.chevronRight,
                size: AppSizes.iconSmall,
                color: c.textMuted,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Material(
      type: MaterialType.transparency,
      child: AppPressable(onTap: onTap, child: row),
    );
  }
}

/// Switch of the mocks (Versiones.dc.html): 52×32 track, 26 px thumb.
/// On = `primary` track with an `azulClaro` thumb; off = `outline` track with
/// a white thumb.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    final track = !enabled ? c.disabledBg : (value ? c.primary : c.outline);
    final thumb = !enabled ? c.disabledText : (value ? c.azulClaro : c.surface);
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: 52,
          height: AppSizes.minTouch,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.fast,
              width: 52,
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                color: track,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: thumb, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Row with a title, optional detail and an [AppSwitch] (Versiones,
/// 15 px w600 title, 12 px muted detail, 12 px vertical padding).
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.detail,
    this.onTap,
  });

  final String title;
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Tap on the row (not the switch); defaults to toggling.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : (onTap ?? () => onChanged!(!value)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: t.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: t.caption.copyWith(color: c.textMuted),
                      ),
                  ],
                ),
              ),
              AppSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
