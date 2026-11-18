import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/async_state.dart';
import '../../features/exams/data/exams_repository.dart';
import '../../features/exams/domain/exam_enums.dart';
import '../../features/exams/presentation/exams_list_screen.dart'
    show ExamStatusChip, startNewExam;
import '../../features/groups/data/groups_repository.dart';
import '../l10n/l10n.dart';
import '../router/app_router.dart';
import '../widgets/design_system.dart';
import '../../features/grading/data/submissions_repository.dart';

/// Inicio on PC (mocks/Inicio (PC) · navegación lateral.png): greeting with
/// the two main actions, three number cards and the recent exams as a
/// table. The side navigation comes from the shell.
class DesktopHome extends ConsumerWidget {
  const DesktopHome({super.key, required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final examsAsync = ref.watch(examListProvider);
    final groupsAsync = ref.watch(groupsListProvider(false));
    for (final (value, retry) in [
      (examsAsync, () => ref.invalidate(examListProvider)),
      (groupsAsync, () => ref.invalidate(groupsListProvider(false))),
    ]) {
      if (value.hasError && !value.hasValue) {
        return Scaffold(body: LoadErrorView(value.error!, onRetry: retry));
      }
    }
    if (!examsAsync.hasValue || !groupsAsync.hasValue) {
      return const Scaffold(body: AppLoadingView());
    }
    final exams = examsAsync.requireValue;
    final groups = groupsAsync.requireValue;
    final ready = [
      for (final s in exams)
        if (s.exam.status == ExamStatus.ready) s,
    ];
    final scanned = ref.watch(scannedCountsProvider).value ?? const {};
    final sheets = ready.fold(
      0,
      (sum, s) =>
          sum + (s.studentCount - (scanned[s.exam.id] ?? 0)).clamp(0, 1 << 30),
    );
    // Doubtful marks are resolved in Revisión before a sheet is saved.
    const marks = 0;
    final studentTotal = [
      for (final g in groups)
        ref.watch(groupStudentCountProvider(g.id)).value ?? 0,
    ].fold(0, (a, b) => a + b);

    Widget card(String value, String label, {bool corners = false}) {
      Widget body = Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              value,
              style: t.numberOf(44).copyWith(color: c.text, height: 1),
            ),
            Text(label, style: t.bodySmall.copyWith(color: c.textMuted)),
          ],
        ),
      );
      if (corners) {
        body = ScanCorners(
          length: 14,
          inset: 8,
          color: ScanCornerColor.primary,
          child: body,
        );
      }
      return Expanded(
        child: MergeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: c.outlineSubtle,
                width: AppSizes.borderThin,
              ),
            ),
            child: body,
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1060),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28,
              children: [
                Wrap(
                  spacing: AppSpacing.s16,
                  runSpacing: AppSpacing.s16,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        greeting,
                        style: t.hero.copyWith(
                          fontSize: 44,
                          height: 46 / 44,
                          color: c.text,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 10,
                      children: [
                        AppButton.outline(
                          label: l10n.homeScan,
                          icon: AppIcons.scan,
                          onPressed: () => context.push(AppRoutes.scanner),
                        ),
                        AppButton(
                          label: l10n.examNew,
                          icon: AppIcons.plus,
                          onPressed: () => startNewExam(context, ref),
                        ),
                      ],
                    ),
                  ],
                ),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s16,
                    children: [
                      card(
                        '$sheets',
                        ready.isEmpty
                            ? l10n.homeStatSheetsToScan(sheets)
                            : l10n.homeStatSheetsGroup(
                                l10n.homeStatSheetsToScan(sheets),
                                ready.first.groupName,
                              ),
                        corners: true,
                      ),
                      card('$marks', l10n.homeStatMarksWaiting(marks)),
                      card(
                        '$studentTotal',
                        l10n.homeStatStudents(studentTotal, groups.length),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s12,
                  children: [
                    AppSectionHeader(
                      title: l10n.homeRecentExams,
                      actionLabel: exams.isEmpty ? null : l10n.homeSeeAll,
                      onAction: () => context.go(AppRoutes.exams),
                    ),
                    if (exams.isEmpty)
                      AppCard(
                        child: Text(
                          l10n.homeWelcome,
                          style: t.body.copyWith(color: c.textMuted),
                        ),
                      )
                    else
                      _RecentTable(exams: exams.take(6).toList()),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentTable extends ConsumerWidget {
  const _RecentTable({required this.exams});

  final List<ExamSummary> exams;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final head = t.caption.copyWith(
      color: c.textMuted,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.72,
    );
    const flex = [5, 2, 3, 3];

    Widget cells(List<Widget> children) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++)
            Expanded(
              flex: flex[i],
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: children[i],
              ),
            ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.outlineSubtle, width: AppSizes.borderThin),
        boxShadow: AppShadows.card(c),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Column(
          children: [
            cells([
              for (final h in [
                l10n.homeColExam,
                l10n.homeColGroup,
                l10n.homeColStatus,
                l10n.homeColDetail,
              ])
                Semantics(
                  header: true,
                  child: Text(h.toUpperCase(), style: head),
                ),
            ]),
            for (final s in exams)
              Material(
                color: c.surface,
                shape: Border(
                  top: BorderSide(
                    color: c.outlineSubtle,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: AppPressable(
                  borderRadius: 0,
                  onTap: () => openExam(context, ref, s.exam.id),
                  child: cells([
                    Text(
                      s.exam.title,
                      style: t.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    Text(
                      s.groupName,
                      style: t.bodySmall.copyWith(color: c.text),
                    ),
                    ExamStatusChip(s.exam.status, long: true),
                    Text(
                      l10n.examQuestionCount(s.questionCount),
                      style: t.bodySmall.copyWith(color: c.textMuted),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
