import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/async_state.dart';
import '../../features/ads/presentation/ad_slot.dart';
import '../../features/exams/data/exams_repository.dart';
import '../../features/exams/domain/exam_enums.dart';
import '../../features/exams/presentation/exams_list_screen.dart'
    show ExamStatusChip, startNewExam;
import '../../features/groups/domain/group_code.dart';
import '../l10n/l10n.dart';
import '../router/app_router.dart';
import '../widgets/design_system.dart';
import 'desktop_home.dart';
import '../../features/grading/data/submissions_repository.dart';

/// Inicio (mocks/Inicio (móvil).png): blue header with the brand, the
/// greeting, the save status and two numbers; the exam being scanned in a
/// card over its edge; recent exams; the ad space above the navigation.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.now});

  /// Injected in tests for the greeting.
  final DateTime Function()? now;

  static String greeting(AppLocalizations l10n, DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 12) return l10n.homeGreetingMorning;
    if (h >= 12 && h < 19) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final examsAsync = ref.watch(examListProvider);
    final exams = examsAsync.value;
    final ready = [
      for (final s in exams ?? const <ExamSummary>[])
        if (s.exam.status == ExamStatus.ready) s,
    ];
    // Nothing is scanned yet (scans are stored in task 1.8): every student
    // of a ready exam is a sheet to scan.
    final scanned = ref.watch(scannedCountsProvider).value ?? const {};
    final sheetsToScan = ready.fold(
      0,
      (sum, s) =>
          sum + (s.studentCount - (scanned[s.exam.id] ?? 0)).clamp(0, 1 << 30),
    );
    // Doubtful marks are resolved in Revisión before a sheet is saved, so
    // none is ever left pending with the current flow.
    const marksToReview = 0;
    final current = ready.isEmpty ? null : ready.first;
    final hello = greeting(l10n, (now ?? DateTime.now)());
    if (MediaQuery.sizeOf(context).width >= AppSizes.expandedMin) {
      return DesktopHome(greeting: hello);
    }

    return Scaffold(
      bottomNavigationBar: const AdSlot(),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s16),
        children: [
          BlueHeader(
            eyebrow: Row(
              children: [
                const BrandMark(size: 12),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.brandWordmark,
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),
            actions: [
              AppCircleIconButton(
                icon: AppIcons.settings,
                tooltip: l10n.navSettings,
                onBrand: true,
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ],
            title: hello,
            subtitle: l10n.homeSavedStatus,
            subtitleIcon: AppIcons.check,
            tiles: true,
            stats: [
              HeaderStat(
                value: '$sheetsToScan',
                label: l10n.homeStatSheetsToScan(sheetsToScan),
                highlight: true,
              ),
              HeaderStat(
                value: '$marksToReview',
                label: l10n.homeStatMarksToReview(marksToReview),
              ),
            ],
            overlapCard: _ActionCard(current: current),
          ),
          const SizedBox(height: 18),
          AppContent(
            child: AppSectionHeader(
              title: l10n.homeRecent,
              actionLabel: (exams?.isNotEmpty ?? false)
                  ? l10n.homeSeeAll
                  : null,
              onAction: () => context.go(AppRoutes.exams),
            ),
          ),
          if (exams == null && examsAsync.hasError)
            LoadErrorView(
              examsAsync.error!,
              onRetry: () => ref.invalidate(examListProvider),
            )
          else if (exams == null)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.s24),
              child: AppLoadingView(),
            )
          else if (exams.isEmpty)
            AppContent(
              child: AppCard(
                child: Text(
                  l10n.homeWelcome,
                  style: context.type.body.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
            )
          else
            for (final s in exams.take(3))
              AppContent(
                child: AppListCard(
                  dense: true,
                  leading: CodeBubble(groupShortCode(s.groupName), size: 44),
                  title: s.exam.title,
                  subtitle:
                      '${s.groupSubject.isEmpty ? s.groupName : s.groupSubject}'
                      ' · ${l10n.examQuestionCount(s.questionCount)}',
                  trailing: ExamStatusChip(s.exam.status),
                  onTap: () => openExam(context, ref, s.exam.id),
                ),
              ),
        ],
      ),
    );
  }
}

/// White card over the header: the exam being scanned (scan corners, title,
/// progress) or, without one, a short prompt. Then "Seguir escaneando" /
/// "Nuevo".
class _ActionCard extends ConsumerWidget {
  const _ActionCard({required this.current});

  final ExamSummary? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final s = current;
    final total = s?.studentCount ?? 0;
    final done = s == null
        ? 0
        : (ref.watch(scannedCountsProvider).value?[s.exam.id] ?? 0).clamp(
            0,
            total,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.outlineSubtle, width: AppSizes.borderThin),
        boxShadow: AppShadows.overlay(c),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 48,
                  child: ScanCorners(
                    length: 12,
                    inset: 0,
                    color: ScanCornerColor.primary,
                    child: Center(
                      child: AppIcon(
                        AppIcons.scan,
                        size: AppSizes.icon,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s?.exam.title ?? l10n.homeQuickTitle,
                        style: t.section.copyWith(
                          fontSize: 18,
                          height: 24 / 18,
                          color: c.text,
                        ),
                      ),
                      Text(
                        s == null
                            ? l10n.homeQuickBody
                            : l10n.homeSheetsProgress(s.groupName, done, total),
                        style: t.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (s != null)
              AppProgressBar(
                value: total == 0 ? 0 : done / total,
                semanticLabel: l10n.homeSheetsProgressLabel,
                semanticValue: '$done / $total',
              ),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: AppButton(
                    label: s == null ? l10n.homeScan : l10n.homeContinueScan,
                    icon: AppIcons.scan,
                    compact: true,
                    onPressed: () => context.push(AppRoutes.scanner),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: AppButton.outline(
                    label: l10n.homeNew,
                    icon: AppIcons.plus,
                    compact: true,
                    onPressed: () => startNewExam(context, ref),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
