import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/exams/presentation/exam_editor_screen.dart';
import '../../features/exams/presentation/exam_form_screen.dart';
import '../../features/exams/presentation/exam_preview_screen.dart';
import '../../features/exams/presentation/exam_question_picker_screen.dart';
import '../../features/exams/presentation/exams_list_screen.dart';
import '../../features/groups/presentation/group_detail_screen.dart';
import '../../features/groups/presentation/group_form_screen.dart';
import '../../features/groups/presentation/groups_list_screen.dart';
import '../../features/groups/presentation/student_import_screen.dart';
import '../../features/question_bank/presentation/question_bank_screen.dart';
import '../../features/question_bank/presentation/question_editor_screen.dart';
import '../../features/print/presentation/answer_sheet_preview_screen.dart';
import '../../features/scanner/presentation/scanner_routes.dart';
import '../design_catalog/design_catalog_screen.dart';
import '../widgets/home_placeholder_screen.dart';
import '../widgets/not_found_screen.dart';

part 'app_router.g.dart';

/// Route paths. Features register their routes here as they are built.
abstract final class AppRoutes {
  static const String home = '/';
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

  /// Debug builds only.
  static const String designCatalog = '/debug/catalog';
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
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.designCatalog,
          builder: (context, state) => const DesignCatalogScreen(),
        ),
      GoRoute(
        path: AppRoutes.groups,
        builder: (context, state) => const GroupsListScreen(),
        routes: [
          // Static segments before ':id' so they are not read as an id.
          GoRoute(
            path: 'archived',
            builder: (context, state) => const GroupsListScreen(archived: true),
          ),
          GoRoute(
            path: 'new',
            builder: (context, state) => const GroupFormScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                GroupDetailScreen(groupId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    GroupFormScreen(groupId: state.pathParameters['id']),
              ),
              GoRoute(
                path: 'import',
                builder: (context, state) =>
                    StudentImportScreen(groupId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.questions,
        builder: (context, state) => const QuestionBankScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const QuestionEditorScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                QuestionEditorScreen(questionId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.exams,
        builder: (context, state) => const ExamsListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const ExamFormScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                ExamEditorScreen(examId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    ExamFormScreen(examId: state.pathParameters['id']),
              ),
              GoRoute(
                path: 'preview',
                builder: (context, state) =>
                    ExamPreviewScreen(examId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'add-questions',
                builder: (context, state) => ExamQuestionPickerScreen(
                  examId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
}
