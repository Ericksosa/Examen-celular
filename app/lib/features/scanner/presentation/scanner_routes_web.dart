import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';

List<RouteBase> buildScannerRoutes() => [
  for (final path in [AppRoutes.scanner, AppRoutes.scanReview])
    GoRoute(path: path, builder: (context, state) => const _Unsupported()),
];

class _Unsupported extends StatelessWidget {
  const _Unsupported();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scannerTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.scannerUnsupported, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
