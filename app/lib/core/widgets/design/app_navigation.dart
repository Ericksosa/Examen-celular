import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'focus_ring.dart';

/// One navigation destination.
@immutable
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
    AppIconData? selectedIcon,
  }) : selectedIcon = selectedIcon ?? icon;

  final AppIconData icon;
  final AppIconData selectedIcon;
  final String label;
}

/// Mobile bottom bar (DESIGN.md §3): white, 70 px, top border `outlineSubtle`,
/// 5 destinations; the active one in `primary` with an 18×3 bar below.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.outlineSubtle, width: AppSizes.borderThin),
        ),
      ),
      child: SafeArea(
        top: false,
        // Same cap as Material's NavigationBar: five labels must fit in a
        // phone width. The full label is always in the semantics.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.navBar),
            // Equal-height items, each fully tappable, without needing a
            // bounded height from the parent.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _BarItem(
                        item: items[i],
                        selected: i == selectedIndex,
                        onTap: () => onSelected(i),
                        colors: c,
                        type: t,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.colors,
    required this.type,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    final color = selected ? colors.primary : colors.textMuted;
    return AppPressable(
      onTap: onTap,
      selected: selected,
      borderRadius: AppRadii.card,
      semanticLabel: item.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(
              selected ? item.selectedIcon : item.icon,
              color: color,
              size: AppSizes.icon - 2,
              strokeWidth: 1.8,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: type.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: AppSizes.navIndicatorWidth,
              height: AppSizes.navIndicatorHeight,
              decoration: BoxDecoration(
                color: selected ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// PC/tablet side navigation (≥ 840 px): white, active item in a
/// `primaryContainer` pill with `primary` text; [footer] holds Configuración
/// and the save status.
class AppSideNav extends StatelessWidget {
  const AppSideNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    // A Material (not a DecoratedBox) so ink from items and footer tiles
    // stays visible. One scroll view holds everything, so at 200 % text the
    // footer scrolls instead of overflowing; with room to spare it sits at
    // the bottom.
    return SizedBox(
      width: AppSizes.sideNavWidth,
      child: Material(
        color: c.surface,
        shape: Border(
          right: BorderSide(color: c.outlineSubtle, width: AppSizes.borderThin),
        ),
        child: SafeArea(
          right: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.s24).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (header != null) ...[
                          header!,
                          const SizedBox(height: AppSpacing.s20),
                        ],
                        for (var i = 0; i < items.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s4,
                            ),
                            child: _SideItem(
                              item: items[i],
                              selected: i == selectedIndex,
                              onTap: () => onSelected(i),
                              colors: c,
                              type: t,
                            ),
                          ),
                      ],
                    ),
                    ?footer,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row styled like the side navigation items (Configuración at the foot).
class AppSideNavTile extends StatelessWidget {
  const AppSideNavTile({super.key, required this.item, required this.onTap});

  final AppNavItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _SideItem(
    item: item,
    selected: false,
    onTap: onTap,
    colors: context.colors,
    type: context.type,
  );
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.colors,
    required this.type,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.primary : colors.text;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: selected ? colors.primaryContainer : Colors.transparent,
        shape: const StadiumBorder(),
      ),
      child: AppPressable(
        onTap: onTap,
        selected: selected,
        borderRadius: AppRadii.full,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                AppIcon(
                  selected ? item.selectedIcon : item.icon,
                  color: selected ? colors.primary : colors.textMuted,
                  size: AppSizes.iconSmall,
                  strokeWidth: 1.8,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    item.label,
                    style: type.body.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
