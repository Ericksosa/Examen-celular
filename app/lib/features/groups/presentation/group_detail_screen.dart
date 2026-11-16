import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../data/groups_repository.dart';
import '../domain/list_numbering.dart';

enum _GroupAction { edit, archive, unarchive, delete }

enum _StudentAction { edit, delete }

/// A group with its students: add, edit, delete, reorder, import.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final group = ref.watch(groupByIdProvider(groupId));
    final students = ref.watch(groupStudentsProvider(groupId));
    final g = group.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(g?.name ?? ''),
        actions: [
          IconButton(
            tooltip: l10n.studentsImport,
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () => context.push(AppRoutes.groupImport(groupId)),
          ),
          if (g != null)
            PopupMenuButton<_GroupAction>(
              onSelected: (a) => _onGroupAction(context, ref, g, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _GroupAction.edit,
                  child: Text(l10n.groupEdit),
                ),
                PopupMenuItem(
                  value: g.archived
                      ? _GroupAction.unarchive
                      : _GroupAction.archive,
                  child: Text(
                    g.archived ? l10n.groupUnarchive : l10n.groupArchive,
                  ),
                ),
                PopupMenuItem(
                  value: _GroupAction.delete,
                  child: Text(l10n.groupDelete),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addStudent(context, ref),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text(l10n.studentAdd),
      ),
      body: students.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => Column(
          children: [
            if (g?.archived ?? false)
              MaterialBanner(
                content: Text(l10n.groupArchivedBanner),
                actions: [
                  TextButton(
                    onPressed: () => ref
                        .read(groupsRepositoryProvider)
                        .setArchived(groupId, archived: false),
                    child: Text(l10n.groupUnarchive),
                  ),
                ],
              ),
            if (list.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.groupStudentsEmpty,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.push(AppRoutes.groupImport(groupId)),
                          icon: const Icon(Icons.upload_file_outlined),
                          label: Text(l10n.studentsImport),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      l10n.groupStudentCount(list.length),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.studentReorderHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: _StudentList(groupId: groupId, students: list),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _onGroupAction(
    BuildContext context,
    WidgetRef ref,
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

  Future<void> _addStudent(BuildContext context, WidgetRef ref) async {
    final name = await studentNameDialog(
      context,
      title: context.l10n.studentAdd,
    );
    if (name == null) return;
    await ref.read(groupsRepositoryProvider).addStudent(groupId, name);
  }
}

class _StudentList extends ConsumerStatefulWidget {
  const _StudentList({required this.groupId, required this.students});

  final String groupId;
  final List<Student> students;

  @override
  ConsumerState<_StudentList> createState() => _StudentListState();
}

class _StudentListState extends ConsumerState<_StudentList> {
  /// Local order shown while the reorder is saved, so the list does not jump.
  List<Student>? _pending;

  @override
  void didUpdateWidget(covariant _StudentList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    final reordered = ListNumbering.reorder(
      _pending ?? widget.students,
      oldIndex,
      newIndex,
    );
    setState(() => _pending = reordered);
    await ref.read(groupsRepositoryProvider).reorderStudents(widget.groupId, [
      for (final s in reordered) s.id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _pending ?? widget.students;
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: list.length,
      onReorderItem: _onReorder,
      itemBuilder: (context, i) {
        final s = list[i];
        return ListTile(
          key: ValueKey(s.id),
          leading: CircleAvatar(child: Text('${ListNumbering.numberAt(i)}')),
          title: Text(s.name),
          trailing: PopupMenuButton<_StudentAction>(
            onSelected: (a) => _onStudentAction(context, s, a),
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
        );
      },
    );
  }

  Future<void> _onStudentAction(
    BuildContext context,
    Student s,
    _StudentAction action,
  ) async {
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
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 160,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.studentFieldName),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

/// Yes/no confirmation. Returns true when confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String message,
  required String confirm,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}
