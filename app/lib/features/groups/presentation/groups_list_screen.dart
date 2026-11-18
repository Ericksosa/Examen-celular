import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../data/groups_repository.dart';
import '../domain/group_code.dart';

/// Title of a group in lists and headers: its subject ("Matemática") when
/// set, else its name ("3.º B"). The bubble always shows the name's code.
String groupTitle(SchoolGroup g) =>
    g.subjectArea.trim().isEmpty ? g.name : g.subjectArea;

/// The teacher's groups (mocks/Grupos.png): school year, "Importar", search,
/// one card per group, the archived ones folded at the end and "Nuevo
/// grupo". With [archived] it lists only the archived groups.
class GroupsListScreen extends ConsumerStatefulWidget {
  const GroupsListScreen({super.key, this.archived = false});

  final bool archived;

  @override
  ConsumerState<GroupsListScreen> createState() => _GroupsListScreenState();
}

class _GroupsListScreenState extends ConsumerState<GroupsListScreen> {
  String _search = '';
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final archived = widget.archived;
    final groups = ref.watch(groupsListProvider(archived));
    final archivedGroups = archived
        ? const <SchoolGroup>[]
        : ref.watch(groupsListProvider(true)).value ?? const <SchoolGroup>[];
    final exams = ref.watch(examListProvider).value ?? const <ExamSummary>[];

    return Scaffold(
      appBar: archived ? AppTopBar(title: l10n.groupsArchivedTitle) : null,
      bottomNavigationBar: archived
          ? null
          : AppFloatingAction(
              label: l10n.groupNew,
              onPressed: () => context.push(AppRoutes.groupNew),
            ),
      body: SafeArea(
        bottom: false,
        child: groups.when(
          loading: () => const AppLoadingView(),
          error: (e, _) => LoadErrorView(
            e,
            onRetry: () => ref.invalidate(groupsListProvider(archived)),
          ),
          data: (list) {
            final sorted = _byRecentWork(list, exams);
            final q = _search.trim().toLowerCase();
            final shown = q.isEmpty
                ? sorted
                : [
                    for (final g in sorted)
                      if (_matches(g, q)) g,
                  ];
            // The group whose exam was touched last is the one in progress.
            final current = exams.isEmpty ? null : exams.first.exam.groupId;
            final year = _schoolYear(list);
            return AppListBody(
              children: [
                if (!archived)
                  AppPageHeader(
                    title: l10n.groupsTitle,
                    subtitle: year != null
                        ? Text(l10n.groupsSchoolYear(year))
                        : (list.isEmpty
                              ? null
                              : Text(l10n.groupsCount(list.length))),
                    trailing: list.isEmpty
                        ? null
                        : AppButton.outline(
                            label: l10n.groupsImport,
                            icon: AppIcons.upload,
                            compact: true,
                            onPressed: () => _import(context, list),
                          ),
                  )
                else
                  const SizedBox(height: AppSpacing.s8),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s48),
                    child: AppEmptyState(
                      icon: AppIcons.groups,
                      message: archived
                          ? l10n.groupsArchivedEmpty
                          : l10n.groupsEmpty,
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: AppSearchField(
                      hint: l10n.groupsSearch,
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  if (shown.isEmpty)
                    AppEmptyState(
                      icon: AppIcons.search,
                      message: l10n.groupsNoResults,
                    ),
                  for (final g in shown)
                    _GroupCard(
                      group: g,
                      exams: [
                        for (final s in exams)
                          if (s.exam.groupId == g.id) s,
                      ],
                      highlight: g.id == current,
                    ),
                ],
                if (archivedGroups.isNotEmpty) ...[
                  _ArchivedToggle(
                    count: archivedGroups.length,
                    open: _showArchived,
                    onTap: () => setState(() => _showArchived = !_showArchived),
                  ),
                  if (_showArchived)
                    for (final g in archivedGroups)
                      _GroupCard(
                        group: g,
                        exams: [
                          for (final s in exams)
                            if (s.exam.groupId == g.id) s,
                        ],
                      ),
                ],
                SizedBox(height: archived ? 0 : AppSpacing.s8),
                if (archived && list.isNotEmpty)
                  Text(
                    l10n.groupArchivedBanner,
                    style: context.type.caption.copyWith(color: c.textMuted),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Groups with the most recently touched exam first; the rest keep their
  /// alphabetical order.
  static List<SchoolGroup> _byRecentWork(
    List<SchoolGroup> groups,
    List<ExamSummary> exams,
  ) {
    final rank = <String, int>{};
    for (var i = 0; i < exams.length; i++) {
      rank.putIfAbsent(exams[i].exam.groupId, () => i);
    }
    final indexed = [for (var i = 0; i < groups.length; i++) (i, groups[i])];
    indexed.sort((a, b) {
      final ra = rank[a.$2.id] ?? (1 << 30) + a.$1;
      final rb = rank[b.$2.id] ?? (1 << 30) + b.$1;
      return ra.compareTo(rb);
    });
    return [for (final (_, g) in indexed) g];
  }

  /// The school year most groups share, if any.
  static String? _schoolYear(List<SchoolGroup> groups) {
    final counts = <String, int>{};
    for (final g in groups) {
      final y = g.schoolYear.trim();
      if (y.isNotEmpty) counts[y] = (counts[y] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    return (counts.entries.toList()..sort((a, b) => b.value - a.value))
        .first
        .key;
  }

  static bool _matches(SchoolGroup g, String q) =>
      [g.name, g.grade, g.subjectArea].any((s) => s.toLowerCase().contains(q));

  Future<void> _import(BuildContext context, List<SchoolGroup> groups) async {
    final l10n = context.l10n;
    final id = groups.length == 1
        ? groups.first.id
        : await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l10n.groupsImportPick,
                      style: context.type.section.copyWith(
                        color: context.colors.text,
                      ),
                    ),
                  ),
                  for (final g in groups)
                    AppListCard(
                      leading: CodeBubble(groupShortCode(g.name), size: 44),
                      title: groupTitle(g),
                      subtitle: g.name,
                      onTap: () => Navigator.of(context).pop(g.id),
                    ),
                ],
              ),
            ),
          );
    if (id != null && context.mounted) {
      await context.push(AppRoutes.groupImport(id));
    }
  }
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({
    required this.group,
    required this.exams,
    this.highlight = false,
  });

  final SchoolGroup group;
  final List<ExamSummary> exams;
  final bool highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = ref.watch(groupStudentCountProvider(group.id)).value ?? 0;
    return AppListCard(
      leading: CodeBubble(groupShortCode(group.name), highlight: highlight),
      title: groupTitle(group),
      subtitle: [
        l10n.groupStudentCount(count),
        ?_examsSummary(l10n, exams),
      ].join(' · '),
      trailing: const AppChevron(),
      onTap: () => context.push(AppRoutes.group(group.id)),
    );
  }

  /// "3 exámenes", or "1 borrador" / "2 listos" when all share that status.
  static String? _examsSummary(AppLocalizations l10n, List<ExamSummary> e) {
    if (e.isEmpty) return null;
    if (e.every((s) => s.exam.status == ExamStatus.draft)) {
      return l10n.groupDraftCount(e.length);
    }
    if (e.every((s) => s.exam.status == ExamStatus.ready)) {
      return l10n.groupReadyCount(e.length);
    }
    return l10n.groupExamCount(e.length);
  }
}

class _ArchivedToggle extends StatelessWidget {
  const _ArchivedToggle({
    required this.count,
    required this.open,
    required this.onTap,
  });

  final int count;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      expanded: open,
      child: AppPressable(
        onTap: onTap,
        borderRadius: AppRadii.banner,
        child: SizedBox(
          height: AppSizes.minTouch,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.groupsArchivedToggle(count),
                    style: context.type.label.copyWith(
                      fontSize: 14,
                      color: c.textMuted,
                    ),
                  ),
                ),
                AppIcon(
                  open ? AppIcons.chevronUp : AppIcons.chevronDown,
                  size: AppSizes.iconSmall,
                  color: c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
