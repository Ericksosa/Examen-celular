import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../groups/domain/list_numbering.dart';
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/question_draft.dart';
import '../../question_bank/presentation/markup_text.dart';
import '../../question_bank/presentation/question_editor_screen.dart'
    show optionLetter;
import '../../grading/data/submissions_repository.dart';
import '../../grading/presentation/restart_exam.dart';
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';

enum _ExamAction { live, results, editInfo, markDraft, restart, delete }

/// Step 2 of an exam (docs/design/pantallas/Editor.dc.html): its questions.
/// Add (new or from the bank), reorder, points, remove, preview.
class ExamEditorScreen extends ConsumerStatefulWidget {
  const ExamEditorScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<ExamEditorScreen> createState() => _ExamEditorScreenState();
}

class _ExamEditorScreenState extends ConsumerState<ExamEditorScreen> {
  List<ExamQuestionItem>? _pending;
  List<ExamQuestionItem>? _lastItems;

  String get examId => widget.examId;

  @override
  Widget build(BuildContext context) {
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
    final items = ref.watch(examItemsProvider(examId));
    final loaded = items.value;
    if (!identical(loaded, _lastItems)) {
      _lastItems = loaded;
      _pending = null;
    }
    final list = _pending ?? loaded ?? const <ExamQuestionItem>[];
    final total = ExamScoring.totalPoints([
      for (final i in list) i.examQuestion.points,
    ]);

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.examStepQuestions,
        subtitle: exam?.title,
        actions: [if (exam != null) _menu(context, exam)],
      ),
      bottomNavigationBar: AppFooterBar(
        flex: const [10, 16],
        children: [
          AppButton.outline(
            label: l10n.examPreview,
            onPressed: () => context.push(AppRoutes.examPreview(examId)),
          ),
          AppButton(
            label: l10n.next,
            onPressed: list.isEmpty || exam == null ? null : _next,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            AppSpacing.gutter,
            (constraints.maxWidth - AppSizes.mediumContentMax) / 2 +
                AppSpacing.gutter,
          );
          EdgeInsets pad(double top, double bottom) =>
              EdgeInsets.fromLTRB(side, top, side, bottom);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: pad(AppSpacing.s4, AppSpacing.s16),
                sliver: SliverList.list(
                  children: [
                    AppSteps(
                      current: 1,
                      semanticLabel: l10n.examStepsLabel,
                      labels: [
                        l10n.examStepDetails,
                        l10n.examStepQuestions,
                        l10n.examStepVersions,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.examQuestionCount(list.length),
                              style: t.section.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          l10n.examPointsShort(ExamScoring.format(total)),
                          style: t.numberOf(16).copyWith(color: c.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (items.isLoading && loaded == null)
                const SliverToBoxAdapter(child: AppLoadingView())
              else if (items.hasError && loaded == null)
                SliverToBoxAdapter(
                  child: LoadErrorView(
                    items.error!,
                    onRetry: () => ref.invalidate(examItemsProvider(examId)),
                  ),
                )
              else if (list.isEmpty)
                SliverPadding(
                  padding: pad(0, AppSpacing.s16),
                  sliver: SliverToBoxAdapter(
                    child: AppCard(
                      child: Text(
                        l10n.examQuestionsEmpty,
                        style: t.body.copyWith(color: c.textMuted),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: pad(0, 0),
                  sliver: SliverReorderableList(
                    itemCount: list.length,
                    onReorderItem: (a, b) => _onReorder(list, a, b),
                    itemBuilder: (context, i) => _QuestionCard(
                      key: ValueKey(list[i].examQuestion.id),
                      index: i,
                      item: list[i],
                    ),
                  ),
                ),
              SliverPadding(
                padding: pad(0, AppSpacing.s32),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.dashed,
                          label: l10n.examAddNew,
                          icon: AppIcons.plus,
                          onPressed: _createQuestion,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.dashed,
                          label: l10n.examAddBank,
                          icon: AppIcons.book,
                          onPressed: _addFromBank,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _menu(BuildContext context, Exam exam) {
    final l10n = context.l10n;
    final graded =
        ref.watch(gradedExamIdsProvider).value?.contains(exam.id) ?? false;
    return PopupMenuButton<_ExamAction>(
      tooltip: l10n.moreOptions,
      icon: const AppIcon(AppIcons.more),
      onSelected: (a) => _onAction(context, exam, a),
      itemBuilder: (_) => [
        PopupMenuItem(value: _ExamAction.live, child: Text(l10n.liveTakeLive)),
        PopupMenuItem(
          value: _ExamAction.results,
          child: Text(l10n.examSeeResults),
        ),
        PopupMenuItem(
          value: _ExamAction.editInfo,
          child: Text(l10n.examEditInfo),
        ),
        if (exam.status != ExamStatus.draft)
          PopupMenuItem(
            value: _ExamAction.markDraft,
            child: Text(l10n.examMarkDraft),
          ),
        // Already given: give it again from scratch (new questions too).
        if (graded)
          PopupMenuItem(
            value: _ExamAction.restart,
            child: Text(l10n.examRestart),
          ),
        PopupMenuItem(value: _ExamAction.delete, child: Text(l10n.examDelete)),
      ],
    );
  }

  Future<void> _onReorder(
    List<ExamQuestionItem> current,
    int oldIndex,
    int newIndex,
  ) {
    final reordered = ListNumbering.reorder(current, oldIndex, newIndex);
    setState(() => _pending = reordered);
    return ref.read(examsRepositoryProvider).reorder(examId, [
      for (final i in reordered) i.examQuestion.id,
    ]);
  }

  /// Step 3: Versiones (it marks the exam ready on "Ir a imprimir").
  Future<void> _next() => context.push(AppRoutes.examVersions(examId));

  Future<void> _addFromBank() async {
    final added = await context.push<int>(AppRoutes.examAddQuestions(examId));
    if (added == null || added == 0 || !mounted) return;
    showAppMessage(context, context.l10n.examQuestionsAdded(added));
  }

  Future<void> _createQuestion() async {
    final repo = ref.read(examsRepositoryProvider);
    final id = await context.push<String>(AppRoutes.questionNew);
    if (id != null) await repo.addQuestions(examId, [id]);
  }

  Future<void> _onAction(
    BuildContext context,
    Exam exam,
    _ExamAction action,
  ) async {
    final repo = ref.read(examsRepositoryProvider);
    switch (action) {
      case _ExamAction.live:
        await context.push(AppRoutes.examLive(exam.id));
      case _ExamAction.results:
        await context.push(AppRoutes.examResults(exam.id));
      case _ExamAction.editInfo:
        await context.push(AppRoutes.examEdit(exam.id));
      case _ExamAction.markDraft:
        await repo.setStatus(exam.id, ExamStatus.draft);
      case _ExamAction.restart:
        await restartExam(
          context,
          ref,
          examId: exam.id,
          title: exam.title,
          sheets: ref.read(scannedCountsProvider).value?[exam.id] ?? 0,
        );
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

/// One question (mocks/2 · Preguntas.png): number, statement, options as
/// chips (the correct ones in green with a filled bubble) and "type · pts".
/// Tap opens points / edit / remove; long press drags it.
class _QuestionCard extends ConsumerWidget {
  const _QuestionCard({super.key, required this.index, required this.item});

  final int index;
  final ExamQuestionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final q = item.question;
    final draft = QuestionsRepository.toDraft(q);
    final isTf = draft.type == QuestionType.trueFalse;
    final options = isTf
        ? [
            (l10n.questionTrue, TrueFalseIds.trueId, 'V'),
            (l10n.questionFalse, TrueFalseIds.falseId, 'F'),
          ]
        : [
            for (final (i, o) in draft.options.indexed)
              (o.text, o.id, optionLetter(i)),
          ];
    final type = isTf
        ? l10n.questionTypeTrueFalse
        : l10n.questionTypeMultipleChoice;

    return ReorderableDelayedDragStartListener(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          hint: l10n.examQuestionTapHint,
          child: AppCard(
            onTap: () => _openActions(context, ref),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: t.numberOf(22).copyWith(color: c.primary, height: 1),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      MarkupText(
                        q.stem,
                        maxLines: 3,
                        style: t.body.copyWith(
                          fontSize: 15,
                          height: 22 / 15,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final (text, id, letter) in options)
                            _OptionChip(
                              letter: letter,
                              text: text,
                              correct: draft.correctOptionIds.contains(id),
                            ),
                        ],
                      ),
                      Text(
                        l10n.examQuestionMeta(
                          type,
                          ExamScoring.format(item.examQuestion.points),
                        ),
                        style: t.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openActions(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final repo = ref.read(examsRepositoryProvider);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: [
                Text(
                  l10n.examQuestionOptionsTitle(index + 1),
                  style: sheet.type.section.copyWith(color: sheet.colors.text),
                ),
                Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.examQuestionPoints,
                        style: sheet.type.bodyMedium.copyWith(
                          color: sheet.colors.text,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 88,
                      child: _PointsField(
                        key: ValueKey('points_${item.examQuestion.id}'),
                        points: item.examQuestion.points,
                        label: l10n.examQuestionPoints,
                        onCommit: (p) =>
                            repo.setPoints(item.examQuestion.id, p),
                      ),
                    ),
                    Text(
                      l10n.pointsUnit,
                      style: sheet.type.bodySmall.copyWith(
                        color: sheet.colors.textMuted,
                      ),
                    ),
                  ],
                ),
                AppButton.outline(
                  label: l10n.examEditQuestion,
                  icon: AppIcons.edit,
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    context.push(AppRoutes.question(item.question.id));
                  },
                ),
                AppButton.destructive(
                  label: l10n.examRemoveQuestion,
                  icon: AppIcons.trash,
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    repo.removeItem(item.examQuestion.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Option of a question as a chip: letter bubble + text; the correct one in
/// `successContainer` with a filled `primary` bubble.
class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.letter,
    required this.text,
    required this.correct,
  });

  final String letter;
  final String text;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: correct ? c.successContainer : c.surfaceVariant,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Container(
              width: AppSizes.bubbleSmall,
              height: AppSizes.bubbleSmall,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: correct ? c.primary : c.surface,
                border: Border.all(
                  color: correct ? c.primary : c.outline,
                  width: correct ? AppSizes.borderStrong : AppSizes.border,
                ),
              ),
              child: Text(
                letter,
                style: t.caption.copyWith(
                  fontSize: 9,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: correct ? c.onPrimary : c.text,
                ),
              ),
            ),
            Flexible(
              child: MarkupText(
                text,
                maxLines: 1,
                style: t.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: correct ? FontWeight.w700 : FontWeight.w500,
                  color: correct ? c.success : c.text,
                ),
              ),
            ),
          ],
        ),
      ),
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
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    textField: true,
    child: TextField(
      controller: _controller,
      focusNode: _focus,
      textAlign: TextAlign.center,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: context.type.label.copyWith(color: context.colors.text),
      decoration: const InputDecoration(
        isDense: true,
        constraints: BoxConstraints(minHeight: AppSizes.minTouch),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
      ),
      onSubmitted: (_) => _commit(),
    ),
  );
}
