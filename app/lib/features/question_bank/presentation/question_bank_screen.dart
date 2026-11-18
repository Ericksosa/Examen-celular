import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../curriculum/data/curriculum_repository.dart';
import '../../curriculum/domain/curriculum_module_spec.dart';
import '../data/questions_repository.dart';
import '../domain/question_draft.dart';
import 'markup_text.dart';

enum _QuestionAction { edit, duplicate, delete }

/// Grades and areas offered by the bank filters: those of the first country
/// module, else of the first module (the teacher's choice comes with
/// onboarding, task 1.10).
final _bankCurriculumProvider =
    FutureProvider.autoDispose<
      ({List<CurriculumNode> grades, List<CurriculumNode> areas})
    >((ref) async {
      final repo = ref.watch(curriculumRepositoryProvider);
      final modules = await repo.modules();
      if (modules.isEmpty) {
        return (grades: <CurriculumNode>[], areas: <CurriculumNode>[]);
      }
      final country = modules.where((m) => m.country.isNotEmpty);
      final module = (country.isNotEmpty ? country.first : modules.first).id;
      return (
        grades: await repo.nodesOfType(module, CurriculumNodeType.grade),
        areas: await repo.nodesOfType(module, CurriculumNodeType.area),
      );
    });

/// The question bank (mocks/Banco de preguntas.png): count, search, grade /
/// area / type filters, the competency notice and the questions.
class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  QuestionFilter _filter = const QuestionFilter();
  CurriculumNode? _grade;

  /// Area name: areas repeat under every grade, so the filter is by name.
  String? _area;

  Future<void> _applyCurriculum() async {
    final repo = ref.read(questionsRepositoryProvider);
    final data = await ref.read(_bankCurriculumProvider.future);
    Set<String>? ids;
    if (_area != null) {
      final areas = data.areas.where(
        (a) => a.name == _area && (_grade == null || a.parentId == _grade!.id),
      );
      ids = {for (final a in areas) ...await repo.subtreeIds(a.id)};
    } else if (_grade != null) {
      ids = await repo.subtreeIds(_grade!.id);
    }
    if (!mounted) return;
    setState(() => _filter = _filter.copyWith(curriculumNodeIds: () => ids));
  }

  Future<void> _pickGrade() async {
    final l10n = context.l10n;
    final data = await ref.read(_bankCurriculumProvider.future);
    if (!mounted) return;
    final picked = await showChoiceSheet<CurriculumNode>(
      context,
      title: l10n.bankFilterGrade,
      selected: _grade,
      options: [
        (null, l10n.bankAllGrades),
        for (final g in data.grades) (g, g.name),
      ],
    );
    if (picked == null) return;
    _grade = picked.value;
    await _applyCurriculum();
  }

  Future<void> _pickArea() async {
    final l10n = context.l10n;
    final data = await ref.read(_bankCurriculumProvider.future);
    if (!mounted) return;
    final names = <String>{
      for (final a in data.areas)
        if (_grade == null || a.parentId == _grade!.id) a.name,
    };
    final picked = await showChoiceSheet<String>(
      context,
      title: l10n.bankFilterArea,
      selected: _area,
      options: [(null, l10n.bankAllAreas), for (final n in names) (n, n)],
    );
    if (picked == null) return;
    _area = picked.value;
    await _applyCurriculum();
  }

  Future<void> _pickType() async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet<QuestionType>(
      context,
      title: l10n.bankFilterType,
      selected: _filter.type,
      options: [
        (null, l10n.questionBankFilterAllTypes),
        (QuestionType.multipleChoice, l10n.questionTypeMultipleChoice),
        (QuestionType.trueFalse, l10n.questionTypeTrueFalse),
      ],
    );
    if (picked == null) return;
    setState(() => _filter = _filter.copyWith(type: () => picked.value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final questions = ref.watch(questionListProvider(_filter));
    final usage = ref.watch(questionUsageProvider).value ?? const {};
    final total =
        ref.watch(questionListProvider(const QuestionFilter())).value?.length ??
        0;
    final isFiltered =
        _filter.search.trim().isNotEmpty ||
        _filter.type != null ||
        _filter.curriculumNodeIds != null;
    final type = _filter.type;

    return Scaffold(
      bottomNavigationBar: AppFloatingAction(
        label: l10n.questionNew,
        onPressed: () => context.push(AppRoutes.questionNew),
      ),
      body: SafeArea(
        bottom: false,
        child: AppListBody(
          children: [
            AppPageHeader(
              title: l10n.navBank,
              subtitle: total == 0
                  ? null
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$total',
                            style: TextStyle(
                              color: c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(text: ' ${l10n.bankCount(total)}'),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AppSearchField(
                hint: l10n.questionBankSearch,
                onChanged: (v) =>
                    setState(() => _filter = _filter.copyWith(search: v)),
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: AppSpacing.s8,
              children: [
                AppDropdownPill(
                  label: _grade?.name ?? l10n.bankFilterGrade,
                  active: _grade != null,
                  onTap: _pickGrade,
                ),
                AppDropdownPill(
                  label: _area ?? l10n.bankFilterArea,
                  active: _area != null,
                  onTap: _pickArea,
                ),
                AppDropdownPill(
                  label: switch (type) {
                    null => l10n.bankFilterType,
                    QuestionType.multipleChoice =>
                      l10n.questionTypeMultipleChoice,
                    QuestionType.trueFalse => l10n.questionTypeTrueFalse,
                  },
                  active: type != null,
                  onTap: _pickType,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppBanner(message: l10n.bankCompetencyNotice),
            const SizedBox(height: AppSpacing.s12),
            ...questions.when(
              loading: () => [const AppLoadingView()],
              error: (e, _) => [
                LoadErrorView(
                  e,
                  onRetry: () => ref.invalidate(questionListProvider(_filter)),
                ),
              ],
              data: (list) => list.isEmpty
                  ? [
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s32),
                        child: AppEmptyState(
                          icon: isFiltered ? AppIcons.search : AppIcons.book,
                          message: isFiltered
                              ? l10n.questionBankNoResults
                              : l10n.questionBankEmpty,
                        ),
                      ),
                    ]
                  : [
                      for (final q in list)
                        _QuestionCard(q, usage: usage[q.id] ?? 0, type: t),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends ConsumerWidget {
  const _QuestionCard(this.question, {required this.usage, required this.type});

  final Question question;
  final int usage;
  final AppTypography type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = type;
    final q = question;
    final kind = q.type == QuestionType.multipleChoice
        ? l10n.questionTypeMultipleChoice
        : l10n.questionTypeTrueFalse;
    final nodes = QuestionDraft.decodeIds(q.curriculumNodeIds);
    final tag = nodes.isEmpty
        ? null
        : ref.watch(curriculumTagShortProvider(nodes.first)).value;
    final meta = [?tag, l10n.bankUsage(usage)].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        hint: l10n.bankQuestionHint,
        onLongPress: () => _openActions(context, ref),
        child: GestureDetector(
          onLongPress: () => _openActions(context, ref),
          child: AppCard(
            onTap: () => context.push(AppRoutes.question(q.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                MarkupText(
                  q.stem,
                  maxLines: 2,
                  style: t.bodyMedium.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(label: kind, tone: AppTone.neutral),
                    Text(
                      meta,
                      style: t.bodySmall.copyWith(
                        fontSize: 13,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openActions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet<_QuestionAction>(
      context,
      title: l10n.moreOptions,
      selected: null,
      options: [
        (_QuestionAction.edit, l10n.questionEdit),
        (_QuestionAction.duplicate, l10n.questionDuplicate),
        (_QuestionAction.delete, l10n.delete),
      ],
    );
    final action = picked?.value;
    if (action == null || !context.mounted) return;
    final repo = ref.read(questionsRepositoryProvider);
    switch (action) {
      case _QuestionAction.edit:
        await context.push(AppRoutes.question(question.id));
      case _QuestionAction.duplicate:
        await repo.duplicate(question.id);
        if (context.mounted) showAppMessage(context, l10n.questionDuplicated);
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
