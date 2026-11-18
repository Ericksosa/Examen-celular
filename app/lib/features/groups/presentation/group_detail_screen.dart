import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/presentation/exams_list_screen.dart' show ExamStatusChip;
import '../data/groups_repository.dart';
import '../domain/list_numbering.dart';

enum _GroupAction { edit, archive, unarchive, delete }

enum _StudentAction { edit, delete }

enum _Tab { students, exams }

/// A group with its students and exams
/// (docs/design/pantallas/GrupoDetalle.dc.html): add, edit, delete, reorder,
/// import.
class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  _Tab _tab = _Tab.students;

  /// Local order shown while a reorder is saved, so the list does not jump.
  List<Student>? _pending;
  List<Student>? _lastStudents;

  String get groupId => widget.groupId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final groupAsync = ref.watch(groupByIdProvider(groupId));
    final gate = asyncGate(
      context,
      groupAsync,
      onRetry: () => ref.invalidate(groupByIdProvider(groupId)),
    );
    if (gate != null) return gate;
    final g = groupAsync.value;
    final studentsAsync = ref.watch(groupStudentsProvider(groupId));
    final students = studentsAsync.value;
    if (!identical(students, _lastStudents)) {
      _lastStudents = students;
      _pending = null;
    }
    final exams = [
      for (final s in ref.watch(examListProvider).value ?? const [])
        if (s.exam.groupId == groupId) s,
    ];
    final details = g == null
        ? ''
        : [g.grade, g.schoolYear].where((s) => s.isNotEmpty).join(' · ');
    final title = g == null
        ? ''
        : g.subjectArea.trim().isEmpty
        ? g.name
        : '${g.subjectArea} · ${g.name}';

    return Scaffold(
      bottomNavigationBar: AppBottomActions(
        flex: const [10, 13],
        children: [
          AppButton.outline(
            label: l10n.studentAddShort,
            icon: AppIcons.plus,
            height: AppSizes.minTouch,
            onPressed: () => _addStudent(context),
          ),
          AppButton(
            label: l10n.studentsImportShort,
            icon: AppIcons.upload,
            height: AppSizes.minTouch,
            onPressed: () => context.push(AppRoutes.groupImport(groupId)),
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
          final list = _pending ?? students ?? const <Student>[];
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: BlueHeader(
                  compact: true,
                  leading: const AppBackButton(onBrand: true),
                  actions: [if (g != null) _groupMenu(context, g)],
                  title: title,
                  subtitle: details.isEmpty ? null : details,
                  stats: [
                    HeaderStat(
                      value: '${students?.length ?? 0}',
                      label: l10n.groupStatStudents(students?.length ?? 0),
                      highlight: true,
                    ),
                    HeaderStat(
                      value: '${exams.length}',
                      label: l10n.groupStatExams(exams.length),
                    ),
                    // TODO(fase-1): the group's average once grades exist
                    // (task 1.8).
                    HeaderStat(
                      value: l10n.groupNoAverage,
                      label: l10n.groupStatAverage,
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  AppSpacing.s16,
                  side,
                  AppSpacing.s12,
                ),
                sliver: SliverList.list(
                  children: [
                    if (g?.archived ?? false) ...[
                      AppBanner(
                        tone: AppTone.warning,
                        message: l10n.groupArchivedBanner,
                        action: AppButton.text(
                          label: l10n.groupUnarchive,
                          onPressed: () => ref
                              .read(groupsRepositoryProvider)
                              .setArchived(groupId, archived: false),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                    ],
                    Wrap(
                      spacing: 6,
                      children: [
                        AppFilterPill(
                          label: l10n.groupTabStudents,
                          selected: _tab == _Tab.students,
                          onTap: () => setState(() => _tab = _Tab.students),
                        ),
                        AppFilterPill(
                          label: l10n.groupTabExams,
                          selected: _tab == _Tab.exams,
                          onTap: () => setState(() => _tab = _Tab.exams),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_tab == _Tab.students) ...[
                if (studentsAsync.isLoading && students == null)
                  const SliverToBoxAdapter(child: AppLoadingView())
                else if (studentsAsync.hasError && students == null)
                  SliverToBoxAdapter(
                    child: LoadErrorView(
                      studentsAsync.error!,
                      onRetry: () =>
                          ref.invalidate(groupStudentsProvider(groupId)),
                    ),
                  )
                else if (list.isEmpty)
                  SliverToBoxAdapter(
                    child: AppEmptyState(
                      icon: AppIcons.plus,
                      message: l10n.groupStudentsEmpty,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    sliver: DecoratedSliver(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        border: Border.all(
                          color: c.outlineSubtle,
                          width: AppSizes.borderThin,
                        ),
                        boxShadow: AppShadows.card(c),
                      ),
                      sliver: SliverPadding(
                        padding: const EdgeInsets.all(10),
                        sliver: SliverReorderableList(
                          itemCount: list.length,
                          onReorderItem: (a, b) => _onReorder(list, a, b),
                          itemBuilder: (context, i) => _StudentRow(
                            key: ValueKey(list[i].id),
                            index: i,
                            divider: i > 0,
                            student: list[i],
                            onAction: (a) => _onStudentAction(list[i], a),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (list.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      AppSpacing.s12,
                      side,
                      AppSpacing.s24,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        l10n.studentsFooter(
                          l10n.groupStudentCount(list.length),
                        ),
                        style: context.type.caption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ),
              ] else if (exams.isEmpty)
                SliverToBoxAdapter(
                  child: AppEmptyState(
                    icon: AppIcons.document,
                    message: l10n.groupExamsEmpty,
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, AppSpacing.s24),
                  sliver: SliverList.list(
                    children: [
                      for (final s in exams)
                        AppListCard(
                          title: s.exam.title,
                          subtitle: l10n.examQuestionCount(s.questionCount),
                          trailing: ExamStatusChip(s.exam.status),
                          onTap: () => context.push(AppRoutes.exam(s.exam.id)),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _groupMenu(BuildContext context, SchoolGroup g) {
    final l10n = context.l10n;
    return PopupMenuButton<_GroupAction>(
      tooltip: l10n.moreOptions,
      icon: AppIcon(AppIcons.more, color: context.colors.onBrand),
      onSelected: (a) => _onGroupAction(context, g, a),
      itemBuilder: (_) => [
        PopupMenuItem(value: _GroupAction.edit, child: Text(l10n.groupEdit)),
        PopupMenuItem(
          value: g.archived ? _GroupAction.unarchive : _GroupAction.archive,
          child: Text(g.archived ? l10n.groupUnarchive : l10n.groupArchive),
        ),
        PopupMenuItem(
          value: _GroupAction.delete,
          child: Text(l10n.groupDelete),
        ),
      ],
    );
  }

  Future<void> _onReorder(List<Student> current, int oldIndex, int newIndex) {
    final reordered = ListNumbering.reorder(current, oldIndex, newIndex);
    setState(() => _pending = reordered);
    return ref.read(groupsRepositoryProvider).reorderStudents(groupId, [
      for (final s in reordered) s.id,
    ]);
  }

  Future<void> _onGroupAction(
    BuildContext context,
    SchoolGroup g,
    _GroupAction action,
  ) async {
    final repo = ref.read(groupsRepositoryProvider);
    switch (action) {
      case _GroupAction.edit:
        await context.push(AppRoutes.groupEdit(g.id));
      case _GroupAction.archive:
        await repo.setArchived(g.id, archived: true);
      case _GroupAction.unarchive:
        await repo.setArchived(g.id, archived: false);
      case _GroupAction.delete:
        final l10n = context.l10n;
        final ok = await confirmDialog(
          context,
          message: l10n.groupDeleteConfirm(g.name),
          confirm: l10n.delete,
        );
        if (!ok) return;
        await repo.deleteGroup(g.id);
        if (context.mounted) context.pop();
    }
  }

  Future<void> _addStudent(BuildContext context) async {
    final name = await studentNameDialog(
      context,
      title: context.l10n.studentAdd,
    );
    if (name == null) return;
    await ref.read(groupsRepositoryProvider).addStudent(groupId, name);
  }

  Future<void> _onStudentAction(Student s, _StudentAction action) async {
    final l10n = context.l10n;
    final repo = ref.read(groupsRepositoryProvider);
    switch (action) {
      case _StudentAction.edit:
        final name = await studentNameDialog(
          context,
          title: l10n.studentEdit,
          initial: s.name,
        );
        if (name != null) await repo.renameStudent(s.id, name);
      case _StudentAction.delete:
        final ok = await confirmDialog(
          context,
          message: l10n.studentDeleteConfirm(s.name),
          confirm: l10n.delete,
        );
        if (ok) await repo.deleteStudent(s.id);
    }
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    super.key,
    required this.index,
    required this.student,
    required this.onAction,
    this.divider = false,
  });

  final bool divider;
  final int index;
  final Student student;
  final ValueChanged<_StudentAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return ReorderableDelayedDragStartListener(
      index: index,
      child: Material(
        color: c.surface,
        shape: Border(
          top: BorderSide(
            color: divider ? c.outlineSubtle : Colors.transparent,
            width: AppSizes.borderThin,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
          child: Row(
            children: [
              AnswerBubble(size: 34, label: '${ListNumbering.numberAt(index)}'),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  student.name,
                  style: context.type.bodyMedium.copyWith(
                    color: c.text,
                    fontSize: 15,
                  ),
                ),
              ),
              PopupMenuButton<_StudentAction>(
                tooltip: l10n.studentOptions(student.name),
                icon: AppIcon(AppIcons.more, color: c.textMuted),
                onSelected: onAction,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _StudentAction.edit,
                    child: Text(l10n.studentEdit),
                  ),
                  PopupMenuItem(
                    value: _StudentAction.delete,
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for a student's name. Returns null when cancelled.
Future<String?> studentNameDialog(
  BuildContext context, {
  required String title,
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (context) => _StudentNameDialog(title: title, initial: initial),
);

class _StudentNameDialog extends StatefulWidget {
  const _StudentNameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: AppTextField(
          controller: _controller,
          autofocus: true,
          maxLength: 160,
          textCapitalization: TextCapitalization.words,
          label: l10n.studentFieldName,
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
          onSubmitted: (_) => _submit(),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      actions: [
        AppButton.text(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(label: l10n.save, onPressed: _submit),
      ],
    );
  }
}
