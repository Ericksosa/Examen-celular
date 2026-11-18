import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/presentation/markup_text.dart';
import '../data/exams_repository.dart';

/// Multi-select from the question bank. Pops with how many were added.
class ExamQuestionPickerScreen extends ConsumerStatefulWidget {
  const ExamQuestionPickerScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<ExamQuestionPickerScreen> createState() =>
      _ExamQuestionPickerScreenState();
}

class _ExamQuestionPickerScreenState
    extends ConsumerState<ExamQuestionPickerScreen> {
  QuestionFilter _filter = const QuestionFilter();

  /// In selection order, so questions are appended in the order picked.
  final List<String> _selected = [];
  bool _saving = false;

  Future<void> _add() async {
    setState(() => _saving = true);
    final added = await ref
        .read(examsRepositoryProvider)
        .addQuestions(widget.examId, _selected);
    if (mounted) context.pop(added);
  }

  void _toggle(String id) => setState(
    () => _selected.contains(id) ? _selected.remove(id) : _selected.add(id),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final questions = ref.watch(questionListProvider(_filter));
    final inExam = {
      for (final i
          in ref.watch(examItemsProvider(widget.examId)).value ?? const [])
        i.question.id,
    };
    return Scaffold(
      appBar: AppTopBar(title: l10n.examPickerTitle),
      bottomNavigationBar: AppFooterBar(
        children: [
          AppButton.outline(label: l10n.cancel, onPressed: () => context.pop()),
          AppButton(
            label: _selected.isEmpty
                ? l10n.examAddBank
                : l10n.examPickerAdd(_selected.length),
            onPressed: _selected.isEmpty || _saving ? null : _add,
          ),
        ],
      ),
      body: Column(
        children: [
          AppContent(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: AppSearchField(
                hint: l10n.questionBankSearch,
                onChanged: (v) =>
                    setState(() => _filter = _filter.copyWith(search: v)),
              ),
            ),
          ),
          Expanded(
            child: questions.when(
              loading: () => const AppLoadingView(),
              error: (e, _) => LoadErrorView(
                e,
                onRetry: () => ref.invalidate(questionListProvider(_filter)),
              ),
              data: (list) => list.isEmpty
                  ? AppEmptyState(
                      icon: AppIcons.search,
                      message: l10n.questionBankNoResults,
                    )
                  : AppListBody(
                      children: [
                        for (final q in list)
                          Builder(
                            builder: (context) {
                              final already = inExam.contains(q.id);
                              final checked =
                                  already || _selected.contains(q.id);
                              return Semantics(
                                checked: checked,
                                child: AppListCard(
                                  title: q.stem,
                                  titleWidget: MarkupText(
                                    q.stem,
                                    maxLines: 2,
                                    style: t.bodyMedium.copyWith(
                                      color: already ? c.textMuted : c.text,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: already
                                      ? l10n.examPickerAlreadyAdded
                                      : null,
                                  leading: AnswerBubble(
                                    size: AppSizes.bubbleCheckbox,
                                    state: checked
                                        ? BubbleState.filled
                                        : BubbleState.empty,
                                    icon: checked ? AppIcons.check : null,
                                  ),
                                  onTap: already ? null : () => _toggle(q.id),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
