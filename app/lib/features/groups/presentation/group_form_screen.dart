import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../data/groups_repository.dart';

/// Creates a group, or edits it when [groupId] is given.
class GroupFormScreen extends ConsumerStatefulWidget {
  const GroupFormScreen({super.key, this.groupId});

  final String? groupId;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _grade = TextEditingController();
  final _area = TextEditingController();
  final _year = TextEditingController(text: defaultSchoolYear(DateTime.now()));
  bool _loading = false;

  /// Loading the record failed, or it no longer exists (PLAN 1.15).
  Object? _loadError;
  bool _gone = false;
  bool get _blocked => _loadError != null || _gone;
  bool _saving = false;

  bool get _isEdit => widget.groupId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final SchoolGroup? g;
    try {
      g = await ref.read(groupsRepositoryProvider).getGroup(widget.groupId!);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e;
        });
      }
      return;
    }
    if (!mounted) return;
    _gone = g == null;
    if (g != null) {
      _name.text = g.name;
      _grade.text = g.grade;
      _area.text = g.subjectArea;
      _year.text = g.schoolYear;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_name, _grade, _area, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(groupsRepositoryProvider);
    if (_isEdit) {
      await repo.updateGroup(
        widget.groupId!,
        name: _name.text,
        grade: _grade.text,
        subjectArea: _area.text,
        schoolYear: _year.text,
      );
      if (mounted) context.pop();
    } else {
      final id = await repo.createGroup(
        name: _name.text,
        grade: _grade.text,
        subjectArea: _area.text,
        schoolYear: _year.text,
      );
      if (mounted) context.pushReplacement(AppRoutes.group(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: _isEdit ? l10n.groupEdit : l10n.groupNew),
      bottomNavigationBar: AppFooterBar(
        children: [
          AppButton.outline(label: l10n.cancel, onPressed: () => context.pop()),
          AppButton(
            label: l10n.save,
            onPressed: _saving || _loading || _blocked ? null : _save,
          ),
        ],
      ),
      body: _loading
          ? const AppLoadingView()
          : _loadError != null
          ? LoadErrorView(_loadError!, onRetry: _load)
          : _gone
          ? const GoneView()
          : Form(
              key: _formKey,
              child: AppListBody(
                children: [
                  const SizedBox(height: AppSpacing.s8),
                  AppTextField(
                    controller: _name,
                    autofocus: !_isEdit,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    label: l10n.groupFieldName,
                    hint: l10n.groupFieldNameHint,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(controller: _grade, label: l10n.groupFieldGrade),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    controller: _area,
                    textCapitalization: TextCapitalization.sentences,
                    label: l10n.groupFieldSubjectArea,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    controller: _year,
                    label: l10n.groupFieldSchoolYear,
                  ),
                ],
              ),
            ),
    );
  }
}

/// "2026-2027" from August on, "2025-2026" before (school years start in
/// August/September in most of Latin America).
// TODO(fase-1): take the start month from the curriculum module (task 1.2).
String defaultSchoolYear(DateTime now) {
  final start = now.month >= 8 ? now.year : now.year - 1;
  return '$start-${start + 1}';
}
