import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../groups/data/groups_repository.dart';
import '../../groups/domain/list_numbering.dart';
import '../../groups/presentation/group_detail_screen.dart' show confirmDialog;
import '../../question_bank/presentation/markup_text.dart';
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';
import 'exams_list_screen.dart' show ExamStatusChip;

enum _ExamAction { editInfo, markReady, markDraft, delete }

/// Questions of an exam: add (from the bank or new), reorder, points,
/// remove, preview.
class ExamEditorScreen extends ConsumerWidget {
  const ExamEditorScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final exam = ref.watch(examByIdProvider(examId)).value;
    final items = ref.watch(examItemsProvider(examId));
    final group = exam == null
        ? null
        : ref.watch(groupByIdProvider(exam.groupId)).value;
    final list = items.value ?? const <ExamQuestionItem>[];
    final total = ExamScoring.totalPoints([
      for (final i in list) i.examQuestion.points,
    ]);

    return Scaffold(
      appBar: AppBar(
        title: Text(exam?.title ?? ''),
        actions: [
          IconButton(
            tooltip: l10n.examPreview,
            icon: const Icon(Icons.visibility_outlined),
            onPressed: () => context.push(AppRoutes.examPreview(examId)),
          ),
          if (exam != null)
            PopupMenuButton<_ExamAction>(
              onSelected: (a) => _onAction(context, ref, exam, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _ExamAction.editInfo,
                  child: Text(l10n.examEditInfo),
                ),
                if (exam.status == ExamStatus.draft)
                  PopupMenuItem(
                    value: _ExamAction.markReady,
                    child: Text(l10n.examMarkReady),
                  )
                else
                  PopupMenuItem(
                    value: _ExamAction.markDraft,
                    child: Text(l10n.examMarkDraft),
                  ),
                PopupMenuItem(
                  value: _ExamAction.delete,
                  child: Text(l10n.examDelete),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            title: Text(group?.name ?? ''),
            subtitle: Text(l10n.examTotalPoints(ExamScoring.format(total))),
            trailing: exam == null ? null : ExamStatusChip(exam.status),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _addFromBank(context),
                  icon: const Icon(Icons.library_add_outlined),
                  label: Text(l10n.examAddFromBank),
                ),
                OutlinedButton.icon(
                  onPressed: () => _createQuestion(context, ref),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.examCreateQuestion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.examReorderHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Expanded(
            child: items.isLoading && list.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.examQuestionsEmpty,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  )
                : _ItemList(examId: examId, items: list),
          ),
        ],
      ),
    );
  }

  Future<void> _addFromBank(BuildContext context) async {
    final added = await context.push<int>(AppRoutes.examAddQuestions(examId));
    if (added == null || added == 0 || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.examQuestionsAdded(added))),
    );
  }

  Future<void> _createQuestion(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(examsRepositoryProvider);
    final id = await context.push<String>(AppRoutes.questionNew);
    if (id != null) await repo.addQuestions(examId, [id]);
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    Exam exam,
    _ExamAction action,
  ) async {
    final repo = ref.read(examsRepositoryProvider);
    switch (action) {
      case _ExamAction.editInfo:
        await context.push(AppRoutes.examEdit(exam.id));
      case _ExamAction.markReady:
        await repo.setStatus(exam.id, ExamStatus.ready);
      case _ExamAction.markDraft:
        await repo.setStatus(exam.id, ExamStatus.draft);
      case _ExamAction.delete:
        final l10n = context.l10n;
        final ok = await confirmDialog(
          context,
          message: l10n.examDeleteConfirm(exam.title),
          confirm: l10n.delete,
        );
        if (!ok) return;
        await repo.deleteExam(exam.id);
        if (context.mounted) context.pop();
    }
  }
}

class _ItemList extends ConsumerStatefulWidget {
  const _ItemList({required this.examId, required this.items});

  final String examId;
  final List<ExamQuestionItem> items;

  @override
  ConsumerState<_ItemList> createState() => _ItemListState();
}

class _ItemListState extends ConsumerState<_ItemList> {
  List<ExamQuestionItem>? _pending;

  @override
  void didUpdateWidget(covariant _ItemList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    final reordered = ListNumbering.reorder(
      _pending ?? widget.items,
      oldIndex,
      newIndex,
    );
    setState(() => _pending = reordered);
    await ref.read(examsRepositoryProvider).reorder(widget.examId, [
      for (final i in reordered) i.examQuestion.id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _pending ?? widget.items;
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: list.length,
      onReorderItem: _onReorder,
      itemBuilder: (context, i) {
        final item = list[i];
        return ListTile(
          key: ValueKey(item.examQuestion.id),
          leading: CircleAvatar(child: Text('${i + 1}')),
          title: MarkupText(item.question.stem, maxLines: 2),
          onTap: () => context.push(AppRoutes.question(item.question.id)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 72,
                child: _PointsField(
                  key: ValueKey('points_${item.examQuestion.id}'),
                  points: item.examQuestion.points,
                  label: l10n.examQuestionPoints,
                  onCommit: (p) => ref
                      .read(examsRepositoryProvider)
                      .setPoints(item.examQuestion.id, p),
                ),
              ),
              IconButton(
                tooltip: l10n.examRemoveQuestion,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => ref
                    .read(examsRepositoryProvider)
                    .removeItem(item.examQuestion.id),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Points of one question; saved when the field loses focus or on enter.
class _PointsField extends StatefulWidget {
  const _PointsField({
    super.key,
    required this.points,
    required this.label,
    required this.onCommit,
  });

  final double points;
  final String label;
  final ValueChanged<double> onCommit;

  @override
  State<_PointsField> createState() => _PointsFieldState();
}

class _PointsFieldState extends State<_PointsField> {
  late final _controller = TextEditingController(
    text: ExamScoring.format(widget.points),
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(covariant _PointsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.points != widget.points) {
      _controller.text = ExamScoring.format(widget.points);
    }
  }

  void _commit() {
    final p = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (p == null || p <= 0 || p > 1000) {
      _controller.text = ExamScoring.format(widget.points);
      return;
    }
    if (p != widget.points) widget.onCommit(p);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    textAlign: TextAlign.center,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: widget.label, isDense: true),
    onSubmitted: (_) => _commit(),
  );
}
