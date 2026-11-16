import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../data/groups_repository.dart';

/// The teacher's groups. With [archived] it lists the archived ones instead.
class GroupsListScreen extends ConsumerWidget {
  const GroupsListScreen({super.key, this.archived = false});

  final bool archived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final groups = ref.watch(groupsListProvider(archived));
    return Scaffold(
      appBar: AppBar(
        title: Text(archived ? l10n.groupsArchivedTitle : l10n.groupsTitle),
        actions: [
          if (!archived)
            IconButton(
              tooltip: l10n.groupsShowArchived,
              icon: const Icon(Icons.inventory_2_outlined),
              onPressed: () => context.push(AppRoutes.groupsArchived),
            ),
        ],
      ),
      floatingActionButton: archived
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.groupNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.groupNew),
            ),
      body: groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? _Empty(
                text: archived ? l10n.groupsArchivedEmpty : l10n.groupsEmpty,
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, i) => _GroupTile(group: list[i]),
              ),
      ),
    );
  }
}

class _GroupTile extends ConsumerWidget {
  const _GroupTile({required this.group});

  final SchoolGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = ref.watch(groupStudentCountProvider(group.id)).value ?? 0;
    final details = [
      group.grade,
      group.subjectArea,
      group.schoolYear,
    ].where((s) => s.isNotEmpty).join(' · ');
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.groups_outlined)),
      title: Text(group.name),
      subtitle: Text(
        [
          if (details.isNotEmpty) details,
          l10n.groupStudentCount(count),
        ].join('\n'),
      ),
      isThreeLine: details.isNotEmpty,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(AppRoutes.group(group.id)),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
