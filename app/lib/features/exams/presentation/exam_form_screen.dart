import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../groups/data/groups_repository.dart';
import '../data/exams_repository.dart';

/// Title, group and instructions of an exam: creates it, or edits it when
/// [examId] is given.
class ExamFormScreen extends ConsumerStatefulWidget {
  const ExamFormScreen({super.key, this.examId});

  final String? examId;

  @override
  ConsumerState<ExamFormScreen> createState() => _ExamFormScreenState();
}

class _ExamFormScreenState extends ConsumerState<ExamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _instructions = TextEditingController();
  String? _groupId;
  bool _loading = false;
  bool _saving = false;

  bool get _isEdit => widget.examId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final e = await ref.read(examsRepositoryProvider).getExam(widget.examId!);
    if (!mounted) return;
    if (e != null) {
      _title.text = e.title;
      _instructions.text = e.instructions;
      _groupId = e.groupId;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _title.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(examsRepositoryProvider);
    if (_isEdit) {
      await repo.updateExamInfo(
        widget.examId!,
        groupId: _groupId!,
        title: _title.text,
        instructions: _instructions.text,
      );
      if (mounted) context.pop();
    } else {
      final id = await repo.createExam(
        groupId: _groupId!,
        title: _title.text,
        instructions: _instructions.text,
      );
      if (mounted) context.pushReplacement(AppRoutes.exam(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = ref.watch(groupsListProvider(false)).value;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.examEditInfo : l10n.examNew)),
      body: _loading || groups == null
          ? const Center(child: CircularProgressIndicator())
          : groups.isEmpty && !_isEdit
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.examNoGroups, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push(AppRoutes.groupNew),
                      child: Text(l10n.examCreateGroup),
                    ),
                  ],
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _title,
                    autofocus: !_isEdit,
                    maxLength: 160,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.examFieldTitle,
                      hintText: l10n.examFieldTitleHint,
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: groups.any((g) => g.id == _groupId)
                        ? _groupId
                        : null,
                    decoration: InputDecoration(labelText: l10n.examFieldGroup),
                    items: [
                      for (final g in groups)
                        DropdownMenuItem(value: g.id, child: Text(g.name)),
                    ],
                    onChanged: (v) => setState(() => _groupId = v),
                    validator: (v) => v == null ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _instructions,
                    minLines: 2,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.examFieldInstructions,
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
