import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';

/// Temporary home screen until the first feature screens exist.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.homeWelcome,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.exams),
                icon: const Icon(Icons.assignment_outlined),
                label: Text(l10n.homeOpenExams),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.groups),
                icon: const Icon(Icons.groups_outlined),
                label: Text(l10n.homeOpenGroups),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.questions),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(l10n.homeOpenQuestionBank),
              ),
              const SizedBox(height: 12),
              // Prototype entry points (scanner task).
              FilledButton.tonalIcon(
                onPressed: () => context.push(AppRoutes.answerSheet),
                icon: const Icon(Icons.print_outlined),
                label: Text(l10n.homeOpenAnswerSheet),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.scanner),
                icon: const Icon(Icons.document_scanner_outlined),
                label: Text(l10n.homeOpenScanner),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.designCatalog),
                  icon: const Icon(Icons.palette_rounded),
                  label: Text(l10n.catalogOpen),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
