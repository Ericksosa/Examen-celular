import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'focus_ring.dart';

/// Card from DESIGN.md §3: `surface`, 1 px `outlineSubtle` border, radius 16,
/// padding 16, soft shadow. The whole card is tappable when [onTap] is set.
/// [AppCard.brand] is the solid blue variant for brand pieces.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.semanticLabel,
    this.elevated = false,
  }) : brand = false;

  const AppCard.brand({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.s20),
    this.semanticLabel,
  }) : brand = true,
       elevated = false;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final bool brand;

  /// Stronger shadow, for the action card that overlaps the blue header.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadii.card);
    Widget content = Padding(padding: padding, child: child);
    if (brand) {
      content = DefaultTextStyle.merge(
        style: TextStyle(color: c.onBrand),
        child: IconTheme.merge(
          data: IconThemeData(color: c.onBrand),
          child: content,
        ),
      );
    }

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: brand ? c.brand : c.surface,
        borderRadius: radius,
        border: brand
            ? null
            : Border.all(color: c.outlineSubtle, width: AppSizes.borderThin),
        boxShadow: brand
            ? null
            : (elevated ? AppShadows.overlay(c) : AppShadows.card(c)),
      ),
      child: onTap == null
          ? content
          : AppPressable(
              onTap: onTap,
              semanticLabel: semanticLabel,
              child: content,
            ),
    );

    if (onTap == null && semanticLabel != null) {
      return Semantics(container: true, label: semanticLabel, child: decorated);
    }
    return decorated;
  }
}
