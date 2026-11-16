import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../groups/data/groups_repository.dart';
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/question_draft.dart';
import '../../question_bank/presentation/markup_text.dart';
import '../../question_bank/presentation/question_editor_screen.dart'
    show optionLetter;
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';

/// The exam as students will read it (the printable PDF comes in task 1.6).
class ExamPreviewScreen extends ConsumerWidget {
  const ExamPreviewScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final exam = ref.watch(examByIdProvider(examId)).value;
    final items = ref.watch(examItemsProvider(examId)).value ?? const [];
    final group = exam == null
        ? null
        : ref.watch(groupByIdProvider(exam.groupId)).value;
    final total = ExamScoring.totalPoints([
      for (final i in items) i.examQuestion.points,
    ]);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.examPreview)),
      body: exam == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(exam.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      '${group?.name ?? ''} · ${l10n.examTotalPoints(ExamScoring.format(total))}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.examPreviewNameLine),
                    if (exam.instructions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(exam.instructions, style: theme.textTheme.bodyLarge),
                    ],
                    const Divider(height: 32),
                    for (final (i, item) in items.indexed)
                      _PreviewQuestion(number: i + 1, item: item),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PreviewQuestion extends ConsumerWidget {
  const _PreviewQuestion({required this.number, required this.item});

  final int number;
  final ExamQuestionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final q = item.question;
    final draft = QuestionsRepository.toDraft(q);
    final image = q.imageId == null
        ? null
        : ref.watch(questionImageProvider(q.imageId!)).value;
    final options = draft.type == QuestionType.trueFalse
        ? [l10n.questionTrue, l10n.questionFalse]
        : [for (final o in draft.options) o.text];
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$number. ', style: Theme.of(context).textTheme.titleMedium),
              Expanded(
                child: MarkupText(
                  q.stem,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                l10n.examPreviewPoints(
                  ExamScoring.format(item.examQuestion.points),
                ),
              ),
            ],
          ),
          if (image != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: Image.memory(image.bytes, fit: BoxFit.contain),
              ),
            ),
          const SizedBox(height: 4),
          for (final (i, text) in options.indexed)
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${optionLetter(i)}) '),
                  Expanded(child: MarkupText(text)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
