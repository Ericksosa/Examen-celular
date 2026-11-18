import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';
import 'design_system.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.appTitle, showBack: false),
      body: AppEmptyState(
        icon: AppIcons.search,
        message: l10n.pageNotFound,
        action: AppButton(
          label: l10n.goHome,
          icon: AppIcons.home,
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
    );
  }
}
