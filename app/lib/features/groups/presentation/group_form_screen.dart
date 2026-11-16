import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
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
  bool _saving = false;

  bool get _isEdit => widget.groupId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final g = await ref
        .read(groupsRepositoryProvider)
        .getGroup(widget.groupId!);
    if (!mounted) return;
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
      appBar: AppBar(title: Text(_isEdit ? l10n.groupEdit : l10n.groupNew)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _name,
                    autofocus: !_isEdit,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.groupFieldName,
                      hintText: l10n.groupFieldNameHint,
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _grade,
                    decoration: InputDecoration(
                      labelText: l10n.groupFieldGrade,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _area,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.groupFieldSubjectArea,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _year,
                    decoration: InputDecoration(
                      labelText: l10n.groupFieldSchoolYear,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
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
