import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final questions = ref.watch(questionListProvider(_filter));
    final inExam = {
      for (final i
          in ref.watch(examItemsProvider(widget.examId)).value ?? const [])
        i.question.id,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.examPickerTitle)),
      bottomNavigationBar: _selected.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _saving ? null : _add,
                  child: Text(l10n.examPickerAdd(_selected.length)),
                ),
              ),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.questionBankSearch,
              ),
              onChanged: (v) =>
                  setState(() => _filter = _filter.copyWith(search: v)),
            ),
          ),
          Expanded(
            child: questions.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => list.isEmpty
                  ? Center(child: Text(l10n.questionBankNoResults))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final q = list[i];
                        final already = inExam.contains(q.id);
                        return CheckboxListTile(
                          value: already || _selected.contains(q.id),
                          title: MarkupText(q.stem, maxLines: 2),
                          subtitle: already
                              ? Text(l10n.examPickerAlreadyAdded)
                              : null,
                          onChanged: already
                              ? null
                              : (v) => setState(() {
                                  v == true
                                      ? _selected.add(q.id)
                                      : _selected.remove(q.id);
                                }),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
