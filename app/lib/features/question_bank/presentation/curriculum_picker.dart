import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../curriculum/data/curriculum_repository.dart';

/// Lets the teacher drill down the curriculum tree and pick any node
/// (grade, area, competency...). Returns the node id, or null.
Future<String?> showCurriculumPicker(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.85,
        child: _CurriculumPicker(),
      ),
    );

class _CurriculumPicker extends ConsumerStatefulWidget {
  const _CurriculumPicker();

  @override
  ConsumerState<_CurriculumPicker> createState() => _CurriculumPickerState();
}

class _CurriculumPickerState extends ConsumerState<_CurriculumPicker> {
  CurriculumModule? _module;

  /// Nodes from the root to the one being browsed.
  final List<CurriculumNode> _path = [];

  Future<List<Object>> _items() async {
    final repo = ref.read(curriculumRepositoryProvider);
    final module = _module;
    if (module == null) {
      final modules = await repo.modules();
      // TODO(fase-1): start from the teacher's curriculum (task 1.10).
      return modules;
    }
    return repo.children(
      module.id,
      parentId: _path.isEmpty ? null : _path.last.id,
    );
  }

  void _back() => setState(() {
    if (_path.isNotEmpty) {
      _path.removeLast();
    } else {
      _module = null;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = _path.isNotEmpty
        ? _path.last.name
        : _module?.name ?? l10n.curriculumPickerTitle;
    return Column(
      children: [
        ListTile(
          leading: _module == null
              ? const AppIcon(AppIcons.book)
              : IconButton(
                  icon: const BackButtonIcon(),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: _back,
                ),
          title: Text(
            title,
            style: context.type.section.copyWith(color: context.colors.text),
          ),
        ),
        if (_path.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: AppButton(
              expand: true,
              icon: AppIcons.check,
              label: l10n.curriculumPickerSelect(_path.last.name),
              onPressed: () => Navigator.of(context).pop(_path.last.id),
            ),
          ),
        const Divider(),
        Expanded(
          child: FutureBuilder<List<Object>>(
            // Keyed so a new level reloads.
            key: ValueKey('${_module?.id}/${_path.length}'),
            future: _items(),
            builder: (context, snap) {
              final items = snap.data;
              if (items == null) {
                return const AppLoadingView();
              }
              if (items.isEmpty) {
                return AppEmptyState(message: l10n.curriculumPickerEmpty);
              }
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => switch (items[i]) {
                  final CurriculumModule m => ListTile(
                    title: Text(m.name),
                    trailing: const AppIcon(AppIcons.chevronRight),
                    onTap: () => setState(() => _module = m),
                  ),
                  final CurriculumNode n => ListTile(
                    title: Text(n.name),
                    trailing: const AppIcon(AppIcons.chevronRight),
                    onTap: () => setState(() => _path.add(n)),
                  ),
                  _ => const SizedBox.shrink(),
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
