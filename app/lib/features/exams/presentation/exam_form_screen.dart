import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../groups/data/groups_repository.dart';
import '../data/exams_repository.dart';

/// Grade scales offered for an exam: maximum grade and the grade to pass
/// (70 %).
const List<int> examGradeScales = [100, 20, 10];

int passMark(int scale) => (scale * 0.7).round();

/// Step 1 of an exam (mocks/1 · Detalles del examen.png): title, group,
/// scale, paper and instructions. Creates the exam, or edits it when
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
  int _scale = 100;
  bool _groupMissing = false;
  bool _loading = false;

  /// Loading the record failed, or it no longer exists (PLAN 1.15).
  Object? _loadError;
  bool _gone = false;
  bool get _blocked => _loadError != null || _gone;
  bool _saving = false;

  bool get _isEdit => widget.examId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _load();
    } else {
      final prefs = ref.read(preferencesProvider).value;
      if (prefs != null) _scale = prefs.gradeScale.round();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final Exam? e;
    try {
      e = await ref.read(examsRepositoryProvider).getExam(widget.examId!);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = error;
        });
      }
      return;
    }
    if (!mounted) return;
    _gone = e == null;
    if (e != null) {
      _title.text = e.title;
      _instructions.text = e.instructions;
      _groupId = e.groupId;
      _scale = e.gradeScale.round();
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
    final validFields = _formKey.currentState!.validate();
    setState(() => _groupMissing = _groupId == null);
    if (!validFields || _groupId == null) return;
    setState(() => _saving = true);
    final repo = ref.read(examsRepositoryProvider);
    if (_isEdit) {
      await repo.updateExamInfo(
        widget.examId!,
        groupId: _groupId!,
        title: _title.text,
        instructions: _instructions.text,
        gradeScale: _scale.toDouble(),
      );
      if (mounted) context.pop();
    } else {
      final id = await repo.createExam(
        groupId: _groupId!,
        title: _title.text,
        instructions: _instructions.text,
        gradeScale: _scale.toDouble(),
      );
      if (mounted) context.pushReplacement(AppRoutes.exam(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = ref.watch(groupsListProvider(false)).value;
    final noGroups = groups != null && groups.isEmpty && !_isEdit;
    final c = context.colors;

    return Scaffold(
      appBar: AppTopBar(
        title: _isEdit ? l10n.examEditInfo : l10n.examNew,
        trailing: _isEdit
            ? Text(
                l10n.examDraftSaved,
                style: context.type.caption.copyWith(color: c.textMuted),
              )
            : null,
      ),
      bottomNavigationBar: noGroups
          ? null
          : AppFooterBar(
              flex: const [10, 16],
              children: [
                AppButton.outline(
                  label: l10n.cancel,
                  onPressed: () => context.pop(),
                ),
                AppButton(
                  label: _isEdit ? l10n.save : l10n.next,
                  onPressed: _saving || _loading || _blocked || groups == null
                      ? null
                      : _save,
                ),
              ],
            ),
      body: _loadError != null
          ? LoadErrorView(_loadError!, onRetry: _load)
          : _gone
          ? const GoneView()
          : _loading || groups == null
          ? const AppLoadingView()
          : noGroups
          ? AppEmptyState(
              icon: AppIcons.groups,
              message: l10n.examNoGroups,
              action: AppButton(
                label: l10n.examCreateGroup,
                icon: AppIcons.plus,
                onPressed: () => context.push(AppRoutes.groupNew),
              ),
            )
          : Form(
              key: _formKey,
              child: AppListBody(
                children: [
                  const SizedBox(height: AppSpacing.s4),
                  if (!_isEdit) ...[
                    AppSteps(
                      current: 0,
                      semanticLabel: l10n.examStepsLabel,
                      labels: [
                        l10n.examStepDetails,
                        l10n.examStepQuestions,
                        l10n.examStepVersions,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                  ],
                  AppTextField(
                    controller: _title,
                    autofocus: !_isEdit,
                    maxLength: 160,
                    textCapitalization: TextCapitalization.sentences,
                    label: l10n.examFieldTitle,
                    hint: l10n.examFieldTitleHint,
                    helper: l10n.examTitleHelper,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Expanded(
                        child: AppSelectField<String>(
                          label: l10n.examFieldGroup,
                          hint: l10n.examGroupHint,
                          value: groups.any((g) => g.id == _groupId)
                              ? _groupId
                              : null,
                          items: [
                            for (final g in groups)
                              AppSelectItem(
                                g.id,
                                '${g.name} · '
                                '${ref.watch(groupStudentCountProvider(g.id)).value ?? 0}',
                              ),
                          ],
                          errorText: _groupMissing ? l10n.fieldRequired : null,
                          onChanged: (v) => setState(() {
                            _groupId = v;
                            _groupMissing = false;
                          }),
                        ),
                      ),
                      Expanded(
                        child: AppSelectField<int>(
                          label: l10n.examFieldScale,
                          value: _scale,
                          items: [
                            for (final max in {...examGradeScales, _scale})
                              AppSelectItem(
                                max,
                                l10n.examScaleOption(max, passMark(max)),
                              ),
                          ],
                          onChanged: (v) => setState(() => _scale = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppFieldLabel(l10n.examFieldPaper),
                  const SizedBox(height: 2),
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      Expanded(
                        child: AppChoicePill(
                          label: l10n.settingsPaperLetter,
                          selected: true,
                          onTap: () {},
                        ),
                      ),
                      Expanded(
                        child: AppChoicePill(
                          label: l10n.examPaperA4,
                          selected: false,
                          // TODO(fase-1): A4 answer sheets (task 1.6).
                          onTap: () => infoDialog(
                            context,
                            title: l10n.settingsComingSoonTitle,
                            message: l10n.examPaperComingSoon,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    controller: _instructions,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    label: l10n.examFieldInstructions,
                  ),
                ],
              ),
            ),
    );
  }
}
