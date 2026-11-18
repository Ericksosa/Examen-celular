import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../groups/data/groups_repository.dart';
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/question_draft.dart';
import '../../question_bank/presentation/markup_text.dart';
import '../../question_bank/presentation/question_editor_screen.dart'
    show optionLetter;
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';

/// The exam as students will read it on paper (the printable PDF comes in
/// task 1.6): a white sheet with the scan corners, as in the print preview.
class ExamPreviewScreen extends ConsumerWidget {
  const ExamPreviewScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final examAsync = ref.watch(examByIdProvider(examId));
    final gate = asyncGate(
      context,
      examAsync,
      onRetry: () => ref.invalidate(examByIdProvider(examId)),
    );
    if (gate != null) return gate;
    final exam = examAsync.value;
    final items = ref.watch(examItemsProvider(examId)).value ?? const [];
    final group = exam == null
        ? null
        : ref.watch(groupByIdProvider(exam.groupId)).value;
    final total = ExamScoring.totalPoints([
      for (final i in items) i.examQuestion.points,
    ]);

    return Scaffold(
      appBar: AppTopBar(title: l10n.examPreview, subtitle: exam?.title),
      body: exam == null
          ? const AppLoadingView()
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              children: [
                AppContent(
                  maxWidth: 760,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadii.banner),
                      border: Border.all(color: c.outlineSubtle),
                      boxShadow: AppShadows.card(c),
                    ),
                    child: ScanCorners(
                      length: 18,
                      inset: AppSpacing.s12,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.s32),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(color: c.text),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(exam.title, style: t.appBarTitle),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                '${group?.name ?? ''} · ${l10n.examTotalPoints(ExamScoring.format(total))}',
                                style: t.bodySmall.copyWith(color: c.textMuted),
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              Text(l10n.examPreviewNameLine, style: t.body),
                              if (exam.instructions.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.s16),
                                Text(exam.instructions, style: t.body),
                              ],
                              const Divider(height: AppSpacing.s32),
                              for (final (i, item) in items.indexed)
                                _PreviewQuestion(number: i + 1, item: item),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
    final t = context.type;
    final q = item.question;
    final draft = QuestionsRepository.toDraft(q);
    final image = q.imageId == null
        ? null
        : ref.watch(questionImageProvider(q.imageId!)).value;
    final options = draft.type == QuestionType.trueFalse
        ? [l10n.questionTrue, l10n.questionFalse]
        : [for (final o in draft.options) o.text];
    final stemStyle = t.bodyMedium.copyWith(fontWeight: FontWeight.w600);
    final points = Text(
      l10n.examPreviewPoints(ExamScoring.format(item.examQuestion.points)),
      style: t.bodySmall.copyWith(color: context.colors.textMuted),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$number. ', style: stemStyle),
              Expanded(child: MarkupText(q.stem, style: stemStyle)),
              if (!largeText(context)) ...[
                const SizedBox(width: AppSpacing.s8),
                points,
              ],
            ],
          ),
          // Large system text: the points go under the stem (PLAN 1.15).
          if (largeText(context)) points,
          if (image != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: Image.memory(image.bytes, fit: BoxFit.contain),
              ),
            ),
          const SizedBox(height: AppSpacing.s4),
          for (final (i, text) in options.indexed)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.s24,
                top: AppSpacing.s4,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${optionLetter(i)}) ', style: t.body),
                  Expanded(child: MarkupText(text, style: t.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
