import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../subscription/domain/entitlements.dart';
import '../data/exams_repository.dart';
import '../domain/exam_enums.dart';
import '../../grading/data/submissions_repository.dart';

enum _Filter { all, drafts, ready, toGrade, graded }

/// Exams (mocks/Lista de exámenes.png): search, status filters, the
/// free-plan banner, one card per exam and "Nuevo examen".
class ExamsListScreen extends ConsumerStatefulWidget {
  const ExamsListScreen({super.key});

  @override
  ConsumerState<ExamsListScreen> createState() => _ExamsListScreenState();
}

class _ExamsListScreenState extends ConsumerState<ExamsListScreen> {
  _Filter _filter = _Filter.all;
  bool _searching = false;
  String _search = '';

  static bool _passes(_Filter f, ExamSummary s) => switch (f) {
    _Filter.all => true,
    _Filter.drafts => s.exam.status == ExamStatus.draft,
    _Filter.ready => s.exam.status == ExamStatus.ready,
    // TODO(fase-1): only exams with sheets left to scan (task 1.7); until
    // scans are stored, every ready exam is waiting to be graded.
    _Filter.toGrade => s.exam.status == ExamStatus.ready,
    _Filter.graded => s.exam.status == ExamStatus.graded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exams = ref.watch(examListProvider);
    final entitlements = ref.watch(entitlementsProvider);

    return Scaffold(
      bottomNavigationBar: AppFloatingAction(
        label: l10n.examNew,
        onPressed: () => startNewExam(context, ref),
      ),
      body: SafeArea(
        bottom: false,
        child: exams.when(
          loading: () => const AppLoadingView(),
          error: (e, _) =>
              LoadErrorView(e, onRetry: () => ref.invalidate(examListProvider)),
          data: (list) {
            final active = list
                .where((s) => s.exam.status != ExamStatus.graded)
                .length;
            final q = _search.trim().toLowerCase();
            final shown = [
              for (final s in list)
                if (_passes(_filter, s) &&
                    (q.isEmpty || s.exam.title.toLowerCase().contains(q)))
                  s,
            ];
            final max = entitlements.maxActiveExams;
            return AppListBody(
              children: [
                AppPageHeader(
                  title: l10n.examsTitle,
                  trailing: list.isEmpty
                      ? null
                      : AppCircleIconButton(
                          icon: _searching ? AppIcons.close : AppIcons.search,
                          tooltip: l10n.examsSearch,
                          bordered: true,
                          onPressed: () => setState(() {
                            _searching = !_searching;
                            if (!_searching) _search = '';
                          }),
                        ),
                ),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s48),
                    child: AppEmptyState(
                      icon: AppIcons.document,
                      message: l10n.examsEmpty,
                    ),
                  )
                else ...[
                  if (_searching)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      child: AppSearchField(
                        hint: l10n.examsSearch,
                        onChanged: (v) => setState(() => _search = v),
                      ),
                    ),
                  Semantics(
                    label: l10n.examsFilterLabel,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: AppSpacing.s8,
                        children: [
                          for (final (f, label) in [
                            (_Filter.all, l10n.examsFilterAll),
                            (_Filter.drafts, l10n.examsFilterDrafts),
                            (_Filter.ready, l10n.examsFilterReady),
                            (_Filter.toGrade, l10n.examsFilterToGrade),
                            (_Filter.graded, l10n.examsFilterGraded),
                          ])
                            AppFilterPill(
                              label: label,
                              small: true,
                              selected: _filter == f,
                              onTap: () => setState(() => _filter = f),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (max != null) ...[
                    const SizedBox(height: AppSpacing.s4),
                    _PlanBanner(active: active, max: max),
                  ],
                  const SizedBox(height: AppSpacing.s12),
                  if (shown.isEmpty)
                    AppEmptyState(
                      icon: AppIcons.search,
                      message: q.isEmpty
                          ? l10n.examsFilterEmpty
                          : l10n.examsNoResults,
                    ),
                  for (final s in shown) ExamCard(summary: s),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Dark brand banner: "Plan gratis: 3 de 3 exámenes activos · Ver planes".
class _PlanBanner extends StatelessWidget {
  const _PlanBanner({required this.active, required this.max});

  final int active;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final style = t.bodySmall.copyWith(color: c.onBrand);
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.azulProfundo,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          // Large system text: "Ver planes" goes under the text.
          child: Flex(
            direction: largeText(context) ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: largeText(context)
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            spacing: largeText(context) ? 0 : 10,
            children: [
              if (!largeText(context)) const BrandMark(size: 9),
              Flexible(
                // Vertical (large text): no flex inside the scrolling list.
                flex: largeText(context) ? 0 : 1,
                fit: largeText(context) ? FlexFit.loose : FlexFit.tight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text.rich(
                    TextSpan(
                      style: style,
                      children: [
                        TextSpan(text: l10n.examsPlanPrefix),
                        TextSpan(
                          text: l10n.examsPlanCount(active, max),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: l10n.examsPlanSuffix),
                      ],
                    ),
                  ),
                ),
              ),
              AppTextLink(
                label: l10n.examsSeePlans,
                color: c.azulClaro,
                underline: true,
                onPressed: () => context.push(AppRoutes.plans),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One exam in a list: title, status chip, subject · group and, while
/// sheets are being scanned, the progress.
class ExamCard extends ConsumerWidget {
  const ExamCard({super.key, required this.summary});

  final ExamSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.type;
    final s = summary;
    final group = [
      s.groupSubject,
      s.groupName,
    ].where((x) => x.trim().isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => openExam(context, ref, s.exam.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            // Large system text: the chip goes under the title (PLAN 1.15).
            Flex(
              direction: largeText(context) ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                Flexible(
                  flex: largeText(context) ? 0 : 1,
                  fit: largeText(context) ? FlexFit.loose : FlexFit.tight,
                  child: Text(
                    s.exam.title,
                    style: t.section.copyWith(
                      fontSize: 18,
                      height: 22 / 18,
                      color: c.text,
                    ),
                  ),
                ),
                ExamStatusChip(s.exam.status, long: true),
              ],
            ),
            Text(
              group,
              style: t.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: c.textMuted,
              ),
            ),
          ],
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
  // Free-plan limit: the paywall explains it.
  await context.push(
    AppRoutes.plans,
    extra: context.l10n.plansReasonExams(entitlements.maxActiveExams!),
  );
}

/// Exam status as a chip with its bubble (DESIGN.md §3 "Chip de estado").
/// [long] = "Listo para imprimir" instead of "Listo".
class ExamStatusChip extends StatelessWidget {
  const ExamStatusChip(this.status, {super.key, this.long = false});

  final ExamStatus status;
  final bool long;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (status) {
      ExamStatus.draft => (l10n.examStatusDraft, AppTone.neutral),
      ExamStatus.ready => (
        long ? l10n.examStatusReadyLong : l10n.examStatusReady,
        AppTone.info,
      ),
      ExamStatus.graded => (l10n.examStatusGraded, AppTone.success),
    };
    return StatusChip(label: label, tone: tone);
  }
}
