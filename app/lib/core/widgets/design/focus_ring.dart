import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Visible keyboard focus (DESIGN.md §6): 3 px `primary` ring with a 2 px gap
/// around [child]. Shown only in keyboard (traditional) highlight mode.
class AppFocusRing extends StatefulWidget {
  const AppFocusRing({
    super.key,
    required this.child,
    this.borderRadius = AppRadii.full,
  });

  final Widget child;

  /// Radius of the child; the ring adds the gap to it.
  final double borderRadius;

  @override
  State<AppFocusRing> createState() => _AppFocusRingState();
}

class _AppFocusRingState extends State<AppFocusRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    const outset = AppSizes.focusGap + AppSizes.focusRing;
    final showRing =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) => setState(() => _focused = f),
      child: Stack(
        // Passthrough keeps the child's constraints (a plain Stack would
        // loosen them and shrink-wrap stretched or expanded children).
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (showRing)
            Positioned(
              left: -outset,
              top: -outset,
              right: -outset,
              bottom: -outset,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.colors.primary,
                      width: AppSizes.focusRing,
                    ),
                    borderRadius: BorderRadius.circular(
                      widget.borderRadius + outset,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tappable surface with ink, focus ring and button semantics.
class AppPressable extends StatelessWidget {
  const AppPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = AppRadii.card,
    this.selected,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool? selected;

  /// Overrides the label read from the child's text.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: AppFocusRing(
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            focusColor: Colors.transparent,
            child: child,
          ),
        ),
      ),
    );
  }
}
