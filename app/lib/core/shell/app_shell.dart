import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';
import '../widgets/design_system.dart';

/// Frame of the five main sections (DESIGN.md §3 "Navegación"): bottom bar on
/// phones, fixed side navigation from 840 px. Detail screens that need the
/// full screen (forms, editor, scanner) are pushed above it.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static List<AppNavItem> items(AppLocalizations l10n) => [
    AppNavItem(icon: AppIcons.home, label: l10n.navHome),
    AppNavItem(icon: AppIcons.groups, label: l10n.navGroups),
    AppNavItem(icon: AppIcons.document, label: l10n.navExams),
    AppNavItem(icon: AppIcons.book, label: l10n.navBank),
    AppNavItem(icon: AppIcons.chart, label: l10n.navReports),
  ];

  void _select(int index) =>
      // Tapping the current section again returns to its first screen.
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final navItems = items(l10n);
    final wide = MediaQuery.sizeOf(context).width >= AppSizes.expandedMin;

    if (!wide) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: AppNavigationBar(
          items: navItems,
          selectedIndex: shell.currentIndex,
          onSelected: _select,
        ),
      );
    }

    // On PC the bank has room for its full name.
    final sideItems = [
      for (var i = 0; i < navItems.length; i++)
        i == 3
            ? AppNavItem(icon: navItems[i].icon, label: l10n.questionBankTitle)
            : navItems[i],
    ];
    return Scaffold(
      body: Row(
        children: [
          AppSideNav(
            items: sideItems,
            selectedIndex: shell.currentIndex,
            onSelected: _select,
            header: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                spacing: 10,
                children: [
                  const BrandMark(size: 12, onBlue: false),
                  Flexible(
                    child: Text(
                      l10n.brandWordmark,
                      style: context.type.label.copyWith(
                        fontFamily: AppFonts.display,
                        fontSize: 16,
                        height: 20 / 16,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSideNavTile(
                  item: AppNavItem(
                    icon: AppIcons.settings,
                    label: l10n.navSettings,
                  ),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                  child: Row(
                    spacing: AppSpacing.s8,
                    children: [
                      AppIcon(AppIcons.check, size: 16, color: c.success),
                      Expanded(
                        child: Text(
                          l10n.sideNavSaved,
                          style: context.type.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: shell),
        ],
      ),
    );
  }
}
