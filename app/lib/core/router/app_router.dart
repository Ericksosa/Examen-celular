import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/account_screen.dart';
import '../../features/exams/presentation/exam_editor_screen.dart';
import '../../features/exams/presentation/exam_form_screen.dart';
import '../../features/exams/presentation/exam_preview_screen.dart';
import '../../features/exams/presentation/exam_versions_screen.dart';
import '../../features/exams/presentation/exam_question_picker_screen.dart';
import '../../features/exams/presentation/exams_list_screen.dart';
import '../../features/grading/presentation/exam_results_screen.dart';
import '../../features/groups/presentation/group_detail_screen.dart';
import '../../features/live_session/presentation/live_panel_screen.dart';
import '../../features/groups/presentation/group_form_screen.dart';
import '../../features/groups/presentation/groups_list_screen.dart';
import '../../features/groups/presentation/student_import_screen.dart';
import '../../features/print/presentation/answer_sheet_preview_screen.dart';
import '../../features/print/presentation/print_screen.dart';
import '../../features/question_bank/presentation/question_bank_screen.dart';
import '../../features/question_bank/presentation/question_editor_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/scanner/presentation/scanner_routes.dart';
import '../../features/settings/presentation/onboarding_screen.dart';
import '../../features/student/presentation/student_mode_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/subscription/presentation/plans_screen.dart';
import '../design_catalog/design_catalog_screen.dart';
import '../home/home_screen.dart';
import '../preferences/preferences_repository.dart';
import '../shell/app_shell.dart';
import '../widgets/not_found_screen.dart';

part 'app_router.g.dart';

/// Route paths. Features register their routes here as they are built.
abstract final class AppRoutes {
  static const String home = '/';
  static const String welcome = '/welcome';

  /// Student mode (Modo Aula): outside the teacher's shell, no onboarding.
  static const String student = '/student';
  static const String answerSheet = '/print/answer-sheet';
  static const String scanner = '/scanner';
  static const String scanReview = '/scanner/review';
  static const String groups = '/groups';
  static const String groupsArchived = '/groups/archived';
  static const String groupNew = '/groups/new';
  static String group(String id) => '/groups/$id';
  static String groupEdit(String id) => '/groups/$id/edit';
  static String groupImport(String id) => '/groups/$id/import';
  static const String questions = '/questions';
  static const String questionNew = '/questions/new';
  static String question(String id) => '/questions/$id';
  static const String exams = '/exams';
  static const String examNew = '/exams/new';
  static String exam(String id) => '/exams/$id';
  static String examEdit(String id) => '/exams/$id/edit';
  static String examPreview(String id) => '/exams/$id/preview';
  static String examAddQuestions(String id) => '/exams/$id/add-questions';
  static String examPrint(String id) => '/exams/$id/print';
  static String examVersions(String id) => '/exams/$id/versions';
  static String examResults(String id) => '/exams/$id/results';
  static String examLive(String id) => '/exams/$id/live';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String plans = '/settings/plans';
  static const String account = '/settings/account';

  /// Debug builds only.
  static const String designCatalog = '/debug/catalog';
}

/// Root navigator: screens pushed here cover the navigation bar (forms,
/// editors, scanner), as in the reference screens.
final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  GoRoute full(String path, GoRouterWidgetBuilder builder) =>
      GoRoute(path: path, parentNavigatorKey: _rootKey, builder: builder);

  // Onboarding gate: null while the preferences load (no redirect), then
  // whether the first-launch flow is done. Re-runs the redirect on change.
  final onboarded = ValueNotifier<bool?>(
    ref.read(preferencesProvider).value?.onboardingDone,
  );
  ref.listen(preferencesProvider, (_, next) {
    final done = next.value?.onboardingDone;
    if (done != null) onboarded.value = done;
  });
  ref.onDispose(onboarded.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.home,
    refreshListenable: onboarded,
    redirect: (context, state) {
      final done = onboarded.value;
      if (done == null) return null;
      final atWelcome = state.matchedLocation == AppRoutes.welcome;
      if (state.matchedLocation == AppRoutes.student) return null;
      if (!done && !atWelcome) return AppRoutes.welcome;
      if (done && atWelcome) return AppRoutes.home;
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.groups,
                builder: (context, state) => const GroupsListScreen(),
                routes: [
                  // Static segments before ':id' so they are not read as an id.
                  GoRoute(
                    path: 'archived',
                    builder: (context, state) =>
                        const GroupsListScreen(archived: true),
                  ),
                  full('new', (context, state) => const GroupFormScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        GroupDetailScreen(groupId: state.pathParameters['id']!),
                    routes: [
                      full(
                        'edit',
                        (context, state) => GroupFormScreen(
                          groupId: state.pathParameters['id'],
                        ),
                      ),
                      full(
                        'import',
                        (context, state) => StudentImportScreen(
                          groupId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.exams,
                builder: (context, state) => const ExamsListScreen(),
                routes: [
                  full('new', (context, state) => const ExamFormScreen()),
                  full(
                    ':id',
                    (context, state) =>
                        ExamEditorScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/edit',
                    (context, state) =>
                        ExamFormScreen(examId: state.pathParameters['id']),
                  ),
                  full(
                    ':id/preview',
                    (context, state) =>
                        ExamPreviewScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/versions',
                    (context, state) =>
                        ExamVersionsScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/live',
                    (context, state) =>
                        LivePanelScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/results',
                    (context, state) =>
                        ExamResultsScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/print',
                    (context, state) =>
                        PrintScreen(examId: state.pathParameters['id']!),
                  ),
                  full(
                    ':id/add-questions',
                    (context, state) => ExamQuestionPickerScreen(
                      examId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.questions,
                builder: (context, state) => const QuestionBankScreen(),
                routes: [
                  full('new', (context, state) => const QuestionEditorScreen()),
                  full(
                    ':id',
                    (context, state) => QuestionEditorScreen(
                      questionId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'plans',
            builder: (context, state) =>
                PlansScreen(reason: state.extra as String?),
          ),
          GoRoute(
            path: 'account',
            builder: (context, state) => const AccountScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.student,
        // The redirect sends an onboarded teacher on to Inicio.
        builder: (context, state) => StudentModeScreen(
          onExit: () => GoRouter.of(context).go(AppRoutes.welcome),
        ),
      ),
      GoRoute(
        path: AppRoutes.answerSheet,
        builder: (context, state) => const AnswerSheetPreviewScreen(),
      ),
      ...buildScannerRoutes(),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.designCatalog,
          builder: (context, state) => const DesignCatalogScreen(),
        ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
}
