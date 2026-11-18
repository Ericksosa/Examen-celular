import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../print/domain/answer_sheet_layout.dart';
import '../../print/domain/sheet_qr_payload.dart';
import '../../question_bank/domain/markup.dart';
import '../../question_bank/data/questions_repository.dart';
import '../data/exam_versions_repository.dart';
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';
import '../domain/version_shuffler.dart';

/// Step 3 of an exam (mocks/3 · Versiones A B C D.png): the four versions
/// with the start of their keys, shuffle options and pinned questions.
class ExamVersionsScreen extends ConsumerStatefulWidget {
  const ExamVersionsScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<ExamVersionsScreen> createState() => _ExamVersionsScreenState();
}

class _ExamVersionsScreenState extends ConsumerState<ExamVersionsScreen> {
  /// Version whose tile is highlighted (B in the mock).
  ExamVersion _selected = ExamVersion.b;

  String get examId => widget.examId;
  ExamVersionsRepository get _repo => ref.read(examVersionsRepositoryProvider);

  /// "BCAD…": correct letter of the first four questions.
  static String keyPreview(VersionPlan p, {int length = 4}) {
    final letters = [for (final k in p.answerKey) _letters(k)];
    final head = letters.take(length).join();
    return letters.length > length ? '$head…' : head;
  }

  static String _letters(List<int> key) => key.isEmpty
      ? '–'
      : key.map((i) => AnswerSheetLayout.optionLabels[i]).join();

  static String joinList(AppLocalizations l10n, List<String> items) =>
      items.length == 1
      ? items.single
      : l10n.listAnd(items.sublist(0, items.length - 1).join(', '), items.last);

  /// "Todo listo": the exam is ready; back to the list of exams.
  Future<void> _done() async {
    final l10n = context.l10n;
    final exam = ref.read(examByIdProvider(examId)).value;
    if (exam?.status == ExamStatus.draft) {
      await ref
          .read(examsRepositoryProvider)
          .setStatus(examId, ExamStatus.ready);
    }
    await _repo.sync(examId);
    if (!mounted) return;
    showAppMessage(context, l10n.versionsDoneMessage);
    context.go(AppRoutes.exams);
  }

  Future<void> _goPrint() async {
    final exam = ref.read(examByIdProvider(examId)).value;
    if (exam?.status == ExamStatus.draft) {
      await ref
          .read(examsRepositoryProvider)
          .setStatus(examId, ExamStatus.ready);
    }
    await _repo.sync(examId);
    if (mounted) await context.push(AppRoutes.examPrint(examId));
  }

  Future<void> _pickPinned(List<ExamQuestionItem> items) async {
    final current = {
      for (final i in items)
        if (i.examQuestion.pinned) i.examQuestion.id,
    };
    final initial = current.isNotEmpty
        ? current
        : {for (final i in items.take(2)) i.examQuestion.id};
    final picked = await showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _PinSheet(items: items, initial: initial),
    );
    if (picked != null) await _repo.setPinned(examId, picked);
  }

  void _showKeys(List<VersionPlan> plans) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _KeysSheet(plans: plans),
  );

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
    final items = ref.watch(examItemsProvider(examId)).value ?? const [];
    final plans = ref.watch(examVersionsProvider(examId)).value ?? const [];
    final selected = plans.length > 1 ? _selected : ExamVersion.a;
    final pinned = [
      for (final (i, item) in items.indexed)
        if (item.examQuestion.pinned) '${i + 1}',
    ];
    final pinTitle = switch (pinned.length) {
      0 => l10n.versionsPinNone,
      1 => l10n.versionsPinOne(pinned.single),
      _ => l10n.versionsPinSome(joinList(l10n, pinned)),
    };

    return Scaffold(
      appBar: AppTopBar(title: l10n.examStepVersions, subtitle: exam?.title),
      bottomNavigationBar: AppFooterBar(
        flex: const [10, 14],
        // Finish without printing now (print or give it live later).
        top: AppButton.text(
          label: l10n.versionsDone,
          icon: AppIcons.checkCircle,
          onPressed: exam == null || items.isEmpty ? null : _done,
        ),
        children: [
          AppButton.outline(
            label: l10n.versionsSeeKeys,
            onPressed: plans.isEmpty ? null : () => _showKeys(plans),
          ),
          AppButton(
            label: l10n.versionsGoPrint,
            icon: AppIcons.print,
            onPressed: exam == null || items.isEmpty ? null : _goPrint,
          ),
        ],
      ),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          AppSteps(
            current: 2,
            semanticLabel: l10n.examStepsLabel,
            labels: [
              l10n.examStepDetails,
              l10n.examStepQuestions,
              l10n.examStepVersions,
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              l10n.versionsCount(plans.isEmpty ? 4 : plans.length),
              style: t.section.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (plans.isEmpty)
            const AppLoadingView()
          else
            Row(
              spacing: AppSpacing.s8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in plans)
                  Expanded(
                    child: _VersionTile(
                      plan: p,
                      keyText: keyPreview(p),
                      selected: p.version == selected,
                      onTap: () => setState(() => _selected = p.version),
                    ),
                  ),
                // Keep the tile width when only A is printed.
                for (var i = plans.length; i < 4; i++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: c.outlineSubtle,
                width: AppSizes.borderThin,
              ),
              boxShadow: AppShadows.card(c),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  AppSwitchRow(
                    title: l10n.versionsShuffleQuestions,
                    value: exam?.shuffleQuestions ?? true,
                    onChanged: exam == null
                        ? null
                        : (v) => _repo.setShuffle(examId, questions: v),
                  ),
                  Divider(height: 1, thickness: 1, color: c.outlineSubtle),
                  AppSwitchRow(
                    title: l10n.versionsShuffleOptions,
                    value: exam?.shuffleOptions ?? true,
                    onChanged: exam == null
                        ? null
                        : (v) => _repo.setShuffle(examId, options: v),
                  ),
                  Divider(height: 1, thickness: 1, color: c.outlineSubtle),
                  AppSwitchRow(
                    title: pinTitle,
                    detail: l10n.versionsPinDetail,
                    value: pinned.isNotEmpty,
                    onTap: items.isEmpty ? null : () => _pickPinned(items),
                    onChanged: items.isEmpty
                        ? null
                        : (v) => v
                              ? _pickPinned(items)
                              : _repo.setPinned(examId, const {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            plans.length == 1
                ? l10n.versionsNoteSingle
                : l10n.versionsNote(selected.code),
            style: t.caption.copyWith(color: c.textMuted, height: 17 / 12),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}

/// Letter in a bubble and the start of the key; the selected one is
/// deep blue (Versiones.dc.html: radius 20, padding 14×6, 46 px bubble).
class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.plan,
    required this.keyText,
    required this.selected,
    required this.onTap,
  });

  final VersionPlan plan;
  final String keyText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final letter = plan.version.code;
    final radius = BorderRadius.circular(AppRadii.toast);
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.versionTileSemantics(
        letter,
        _ExamVersionsScreenState.keyPreview(plan, length: 99),
      ),
      excludeSemantics: true,
      child: Material(
        color: selected ? c.azulProfundo : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? c.azulProfundo : c.outlineSubtle,
            width: AppSizes.borderThin,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
            child: Column(
              spacing: AppSpacing.s8,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? c.azulClaro : c.primaryContainer,
                  ),
                  child: Text(
                    letter,
                    style: t.number.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      height: 1,
                      color: selected ? c.azulProfundo : c.primary,
                    ),
                  ),
                ),
                Text(
                  keyText,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: t.caption.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.88,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: selected ? c.onBrandMuted : c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Answer keys of every version side by side: one row per position.
class _KeysSheet extends StatelessWidget {
  const _KeysSheet({required this.plans});

  final List<VersionPlan> plans;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final head = t.caption.copyWith(
      color: c.textMuted,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.96,
    );
    final rows = plans.first.answerKey.length;
    Widget cell(String text, TextStyle style) => Expanded(
      child: Text(text, textAlign: TextAlign.center, style: style),
    );
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.versionsKeysTitle,
                  style: t.section.copyWith(color: c.text),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  cell(l10n.versionsKeysQuestion.toUpperCase(), head),
                  for (final p in plans) cell(p.version.code, head),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: rows,
                itemBuilder: (context, i) => DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: c.outlineSubtle,
                        width: AppSizes.borderThin,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        cell(
                          '${i + 1}',
                          t.numberOf(15).copyWith(color: c.textMuted),
                        ),
                        for (final p in plans)
                          cell(
                            _ExamVersionsScreenState._letters(p.answerKey[i]),
                            t.numberOf(16).copyWith(color: c.text),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Choose the questions that keep their place in every version.
class _PinSheet extends StatefulWidget {
  const _PinSheet({required this.items, required this.initial});

  final List<ExamQuestionItem> items;
  final Set<String> initial;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  late final Set<String> _picked = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.versionsPinPickerTitle,
                  style: t.section.copyWith(color: c.text),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.versionsPinDetail,
                style: t.bodySmall.copyWith(color: c.textMuted),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (i, item) in widget.items.indexed)
                    CheckboxListTile(
                      value: _picked.contains(item.examQuestion.id),
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (v) => setState(
                        () => v == true
                            ? _picked.add(item.examQuestion.id)
                            : _picked.remove(item.examQuestion.id),
                      ),
                      title: Text(
                        '${i + 1}. ${Markup.plain(QuestionsRepository.toDraft(item.question).stem)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium.copyWith(color: c.text),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: AppButton(
                label: l10n.save,
                onPressed: () => Navigator.of(context).pop(_picked),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
