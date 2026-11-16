import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../groups/presentation/group_detail_screen.dart' show confirmDialog;
import '../data/questions_repository.dart';
import '../domain/question_draft.dart';
import 'curriculum_picker.dart';
import 'markup_text.dart';

enum _QuestionAction { edit, duplicate, delete }

/// The question bank: search, filter by type and curriculum, edit,
/// duplicate, delete.
class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  QuestionFilter _filter = const QuestionFilter();

  /// The curriculum node picked for filtering (its subtree is in [_filter]).
  String? _curriculumNodeId;

  Future<void> _pickCurriculum() async {
    final nodeId = await showCurriculumPicker(context);
    if (nodeId == null) return;
    final ids = await ref.read(questionsRepositoryProvider).subtreeIds(nodeId);
    setState(() {
      _curriculumNodeId = nodeId;
      _filter = _filter.copyWith(curriculumNodeIds: () => ids);
    });
  }

  void _clearCurriculum() => setState(() {
    _curriculumNodeId = null;
    _filter = _filter.copyWith(curriculumNodeIds: () => null);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final questions = ref.watch(questionListProvider(_filter));
    final isFiltered =
        _filter.search.trim().isNotEmpty ||
        _filter.type != null ||
        _filter.curriculumNodeIds != null;
    final tagLabel = _curriculumNodeId == null
        ? null
        : ref.watch(curriculumTagLabelProvider(_curriculumNodeId!)).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.questionBankTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.questionNew),
        icon: const Icon(Icons.add),
        label: Text(l10n.questionNew),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.questionBankSearch,
              ),
              onChanged: (v) =>
                  setState(() => _filter = _filter.copyWith(search: v)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (final (type, label) in [
                  (null, l10n.questionBankFilterAllTypes),
                  (
                    QuestionType.multipleChoice,
                    l10n.questionTypeMultipleChoice,
                  ),
                  (QuestionType.trueFalse, l10n.questionTypeTrueFalse),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filter.type == type,
                      onSelected: (_) => setState(
                        () => _filter = _filter.copyWith(type: () => type),
                      ),
                    ),
                  ),
                if (_curriculumNodeId == null)
                  ActionChip(
                    avatar: const Icon(Icons.account_tree_outlined),
                    label: Text(l10n.questionBankFilterCurriculum),
                    onPressed: _pickCurriculum,
                  )
                else
                  InputChip(
                    label: Text(tagLabel ?? '…'),
                    selected: true,
                    onPressed: _pickCurriculum,
                    onDeleted: _clearCurriculum,
                    deleteButtonTooltipMessage: l10n.questionBankClearFilter,
                  ),
              ],
            ),
          ),
          Expanded(
            child: questions.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          isFiltered
                              ? l10n.questionBankNoResults
                              : l10n.questionBankEmpty,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) => _QuestionTile(list[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTile extends ConsumerWidget {
  const _QuestionTile(this.question);

  final Question question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final q = question;
    final points = q.defaultPoints == q.defaultPoints.truncateToDouble()
        ? '${q.defaultPoints.toInt()}'
        : '${q.defaultPoints}';
    final type = q.type == QuestionType.multipleChoice
        ? l10n.questionTypeMultipleChoice
        : l10n.questionTypeTrueFalse;
    return ListTile(
      leading: Icon(
        q.type == QuestionType.multipleChoice
            ? Icons.radio_button_checked
            : Icons.rule,
      ),
      title: MarkupText(q.stem, maxLines: 2),
      subtitle: Text([type, l10n.questionPointsShort(points)].join(' · ')),
      onTap: () => context.push(AppRoutes.question(q.id)),
      trailing: PopupMenuButton<_QuestionAction>(
        onSelected: (a) => _onAction(context, ref, a),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _QuestionAction.edit,
            child: Text(l10n.questionEdit),
          ),
          PopupMenuItem(
            value: _QuestionAction.duplicate,
            child: Text(l10n.questionDuplicate),
          ),
          PopupMenuItem(
            value: _QuestionAction.delete,
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    _QuestionAction action,
  ) async {
    final l10n = context.l10n;
    final repo = ref.read(questionsRepositoryProvider);
    switch (action) {
      case _QuestionAction.edit:
        await context.push(AppRoutes.question(question.id));
      case _QuestionAction.duplicate:
        final messenger = ScaffoldMessenger.of(context);
        await repo.duplicate(question.id);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.questionDuplicated)),
        );
      case _QuestionAction.delete:
        final ok = await confirmDialog(
          context,
          message: l10n.questionDeleteConfirm,
          confirm: l10n.delete,
        );
        if (ok) await repo.delete(question.id);
    }
  }
}
