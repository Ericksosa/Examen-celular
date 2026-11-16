import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../domain/sheet_read_result.dart';
import 'scan_review_screen.dart';
import 'scanner_screen.dart';

List<RouteBase> buildScannerRoutes() => [
  GoRoute(
    path: AppRoutes.scanner,
    builder: (context, state) => const ScannerScreen(),
  ),
  GoRoute(
    path: AppRoutes.scanReview,
    // The result travels in memory; without it (deep link, reload) there is
    // nothing to review.
    redirect: (context, state) =>
        state.extra is SheetReadResult ? null : AppRoutes.scanner,
    builder: (context, state) =>
        ScanReviewScreen(result: state.extra! as SheetReadResult),
  ),
];
