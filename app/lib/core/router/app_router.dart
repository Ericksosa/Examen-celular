import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/print/presentation/answer_sheet_preview_screen.dart';
import '../../features/scanner/presentation/scanner_routes.dart';
import '../widgets/home_placeholder_screen.dart';
import '../widgets/not_found_screen.dart';

part 'app_router.g.dart';

/// Route paths. Features register their routes here as they are built.
abstract final class AppRoutes {
  static const String home = '/';
  static const String answerSheet = '/print/answer-sheet';
  static const String scanner = '/scanner';
  static const String scanReview = '/scanner/review';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.answerSheet,
        builder: (context, state) => const AnswerSheetPreviewScreen(),
      ),
      ...buildScannerRoutes(),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
}
