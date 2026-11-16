import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../subscription/domain/entitlements.dart';
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';

class ExamsListScreen extends ConsumerWidget {
  const ExamsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final exams = ref.watch(examListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.examsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => startNewExam(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.examNew),
      ),
      body: exams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.examsEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final s = list[i];
                  return ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.assignment_outlined),
                    ),
                    title: Text(s.exam.title),
                    subtitle: Text(
                      '${s.groupName}\n'
                      '${l10n.examSummary(s.questionCount, ExamScoring.format(s.totalPoints))}',
                    ),
                    isThreeLine: true,
                    trailing: ExamStatusChip(s.exam.status),
                    onTap: () => context.push(AppRoutes.exam(s.exam.id)),
                  );
                },
              ),
      ),
    );
  }
}

/// Opens the new-exam form, or explains the free-plan limit.
Future<void> startNewExam(BuildContext context, WidgetRef ref) async {
  final entitlements = ref.read(entitlementsProvider);
  final active = await ref.read(examsRepositoryProvider).countActiveExams();
  if (!context.mounted) return;
  if (entitlements.canCreateExam(activeExams: active)) {
    await context.push(AppRoutes.examNew);
    return;
  }
  // TODO(fase-1): open the paywall instead (task 1.14).
  final l10n = context.l10n;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.examLimitTitle),
      content: Text(l10n.examLimitBody(entitlements.maxActiveExams!)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.ok),
        ),
      ],
    ),
  );
}

class ExamStatusChip extends StatelessWidget {
  const ExamStatusChip(this.status, {super.key});

  final ExamStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (status) {
      ExamStatus.draft => (
        l10n.examStatusDraft,
        scheme.surfaceContainerHighest,
      ),
      ExamStatus.ready => (l10n.examStatusReady, scheme.primaryContainer),
      ExamStatus.graded => (l10n.examStatusGraded, scheme.tertiaryContainer),
    };
    return Chip(
      label: Text(label),
      backgroundColor: color,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
