import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/async_state.dart';
import '../../../core/database/sync_columns.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/question_image_picker.dart';
import '../data/questions_repository.dart';
import '../domain/question_draft.dart';
import 'curriculum_picker.dart';
import 'markup_text.dart';

/// Creates a question, or edits it when [questionId] is given. Pops with the
/// saved question's id (so the exam editor can create questions inline).
class QuestionEditorScreen extends ConsumerStatefulWidget {
  const QuestionEditorScreen({super.key, this.questionId, this.imagePicker});

  final String? questionId;

  /// Injected in tests.
  final QuestionImagePicker? imagePicker;

  @override
  ConsumerState<QuestionEditorScreen> createState() =>
      _QuestionEditorScreenState();
}

class _QuestionEditorScreenState extends ConsumerState<QuestionEditorScreen> {
  late QuestionDraft _draft = QuestionDraft.multipleChoice(newOptionId: newId);
  final _stem = TextEditingController();
  final _points = TextEditingController(text: '1');
  final Map<String, TextEditingController> _optionText = {};
  late final QuestionImagePicker _picker =
      widget.imagePicker ?? QuestionImagePicker();
  bool _loading = false;

  /// Loading the record failed, or it no longer exists (PLAN 1.15).
  Object? _loadError;
  bool _gone = false;
  bool get _blocked => _loadError != null || _gone;
  bool _saving = false;
  bool _showErrors = false;
  bool _imageError = false;

  bool get _isEdit => widget.questionId != null;

  @override
  void initState() {
    super.initState();
    _syncOptionControllers();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final Question? q;
    try {
      q = await ref
          .read(questionsRepositoryProvider)
          .getQuestion(widget.questionId!);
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
    _gone = q == null;
    if (q != null) {
      _draft = QuestionsRepository.toDraft(q);
      _stem.text = _draft.stem;
      _points.text = _formatPoints(_draft.defaultPoints);
      _syncOptionControllers();
    }
    setState(() => _loading = false);
  }

  /// One controller per option id; texts come from the draft.
  void _syncOptionControllers() {
    final ids = {for (final o in _draft.options) o.id};
    for (final id in [..._optionText.keys]) {
      if (!ids.contains(id)) _optionText.remove(id)!.dispose();
    }
    for (final o in _draft.options) {
      _optionText.putIfAbsent(o.id, () => TextEditingController(text: o.text));
    }
  }

  @override
  void dispose() {
    _stem.dispose();
    _points.dispose();
    for (final c in _optionText.values) {
      c.dispose();
    }
    super.dispose();
  }

  QuestionDraft get _current => _draft.copyWith(
    stem: _stem.text,
    options: [
      for (final o in _draft.options)
        o.copyWith(text: _optionText[o.id]?.text ?? o.text),
    ],
    defaultPoints:
        double.tryParse(_points.text.trim().replaceAll(',', '.')) ?? 0,
  );

  void _update(QuestionDraft d) {
    setState(() {
      _draft = d;
      _syncOptionControllers();
    });
  }

  Future<void> _save() async {
    final draft = _current;
    if (!draft.isValid) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(questionsRepositoryProvider);
    final id = widget.questionId;
    if (id != null) {
      await repo.update(id, draft);
    } else {
      final newQuestionId = await repo.create(draft);
      if (mounted) context.pop(newQuestionId);
      return;
    }
    if (mounted) context.pop(id);
  }

  Future<void> _pickImage({required bool camera}) async {
    try {
      final img = await _picker.pick(camera: camera);
      if (img == null) return;
      final id = await ref
          .read(questionsRepositoryProvider)
          .saveImage(img.bytes, img.mimeType);
      if (!mounted) return;
      setState(() {
        _imageError = false;
        _draft = _current.copyWith(imageId: () => id);
      });
    } on Exception {
      if (mounted) setState(() => _imageError = true);
    }
  }

  Future<void> _addTag() async {
    final nodeId = await showCurriculumPicker(context);
    if (nodeId == null || _draft.curriculumNodeIds.contains(nodeId)) return;
    _update(
      _current.copyWith(
        curriculumNodeIds: [..._draft.curriculumNodeIds, nodeId],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final errors = _showErrors ? _current.validate() : const <QuestionError>[];
    return Scaffold(
      appBar: AppTopBar(title: _isEdit ? l10n.questionEdit : l10n.questionNew),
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
          : AppListBody(
              children: [
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  children: [
                    for (final (type, label) in [
                      (
                        QuestionType.multipleChoice,
                        l10n.questionTypeMultipleChoice,
                      ),
                      (QuestionType.trueFalse, l10n.questionTypeTrueFalse),
                    ])
                      AppFilterPill(
                        label: label,
                        selected: _draft.type == type,
                        onTap: () => _update(_current.withType(type, newId)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                MarkupField(
                  fieldKey: const Key('stem'),
                  controller: _stem,
                  label: l10n.questionStem,
                  hint: l10n.questionStemHint,
                  minLines: 3,
                  maxLines: 8,
                  onChanged: (_) => setState(() {}),
                ),
                if (_stem.text.contains('*')) ...[
                  Text(
                    l10n.questionPreview,
                    style: t.label.copyWith(fontSize: 13, color: c.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppCard(child: MarkupText(_stem.text, style: t.body)),
                ],
                const SizedBox(height: AppSpacing.s16),
                _ImageSection(
                  imageId: _draft.imageId,
                  supportsCamera: _picker.supportsCamera,
                  error: _imageError,
                  onPick: (camera) => _pickImage(camera: camera),
                  onRemove: () =>
                      _update(_current.copyWith(imageId: () => null)),
                ),
                const Divider(height: AppSpacing.s32),
                if (_draft.type == QuestionType.multipleChoice)
                  _multipleChoiceOptions(l10n)
                else
                  _trueFalseOptions(l10n),
                const Divider(height: AppSpacing.s32),
                AppTextField(
                  controller: _points,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  label: l10n.questionPoints,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppSectionHeader(title: l10n.questionTags),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final id in _draft.curriculumNodeIds)
                      _TagChip(
                        nodeId: id,
                        onDeleted: () => _update(
                          _current.copyWith(
                            curriculumNodeIds: [
                              for (final t in _draft.curriculumNodeIds)
                                if (t != id) t,
                            ],
                          ),
                        ),
                      ),
                    AppButton.text(
                      label: l10n.questionTagAdd,
                      icon: AppIcons.plus,
                      onPressed: _addTag,
                    ),
                  ],
                ),
                if (errors.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.dangerContainer,
                      borderRadius: BorderRadius.circular(AppRadii.banner),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      child: Column(
                        spacing: AppSpacing.s4,
                        children: [
                          for (final e in errors)
                            AppFieldError(questionErrorText(l10n, e)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
              ],
            ),
    );
  }

  Widget _multipleChoiceOptions(AppLocalizations l10n) {
    final c = context.colors;
    final t = context.type;
    final canRemove = _draft.options.length > QuestionDraft.minOptions;
    final canAdd = _draft.options.length < QuestionDraft.maxOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.questionOptions),
        Text(
          l10n.questionOptionsHint,
          style: t.bodySmall.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: AppSpacing.s12),
        for (final (i, o) in _draft.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s24),
                  child: _CorrectToggle(
                    key: Key('correct_$i'),
                    letter: optionLetter(i),
                    selected: _draft.correctOptionIds.contains(o.id),
                    label: l10n.questionCorrectAnswer,
                    onChanged: (v) {
                      final ids = {..._draft.correctOptionIds};
                      v ? ids.add(o.id) : ids.remove(o.id);
                      _update(_current.copyWith(correctOptionIds: ids));
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: MarkupField(
                    fieldKey: Key('option_$i'),
                    controller: _optionText[o.id]!,
                    label: l10n.questionOptionLabel(optionLetter(i)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s24),
                  child: IconButton(
                    tooltip: l10n.questionOptionRemove,
                    icon: const AppIcon(AppIcons.close),
                    onPressed: canRemove
                        ? () => _update(
                            _current.copyWith(
                              options: [
                                for (final x in _current.options)
                                  if (x.id != o.id) x,
                              ],
                              correctOptionIds: {..._draft.correctOptionIds}
                                ..remove(o.id),
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton.text(
            label: l10n.questionOptionAdd,
            icon: AppIcons.plus,
            onPressed: canAdd
                ? () => _update(
                    _current.copyWith(
                      options: [
                        ..._current.options,
                        QuestionOption(id: newId(), text: ''),
                      ],
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _trueFalseOptions(AppLocalizations l10n) {
    final selected = _draft.correctOptionIds.isEmpty
        ? null
        : _draft.correctOptionIds.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.questionCorrectAnswer),
        Wrap(
          spacing: AppSpacing.s8,
          children: [
            for (final (id, label) in [
              (TrueFalseIds.trueId, l10n.questionTrue),
              (TrueFalseIds.falseId, l10n.questionFalse),
            ])
              AppFilterPill(
                label: label,
                selected: selected == id,
                onTap: () => _update(_current.copyWith(correctOptionIds: {id})),
              ),
          ],
        ),
      ],
    );
  }

  static String _formatPoints(double p) =>
      p == p.truncateToDouble() ? '${p.toInt()}' : '$p';
}

class _ImageSection extends ConsumerWidget {
  const _ImageSection({
    required this.imageId,
    required this.supportsCamera,
    required this.error,
    required this.onPick,
    required this.onRemove,
  });

  final String? imageId;
  final bool supportsCamera;
  final bool error;
  final ValueChanged<bool> onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = imageId;
    final image = id == null
        ? null
        : ref.watch(questionImageProvider(id)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldLabel(l10n.questionImage),
        if (image != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: Image.memory(image.bytes, fit: BoxFit.contain),
            ),
          ),
          AppButton.text(
            label: l10n.questionImageRemove,
            icon: AppIcons.trash,
            onPressed: onRemove,
          ),
        ] else
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              AppButton.outline(
                label: l10n.questionImageGallery,
                icon: AppIcons.image,
                onPressed: () => onPick(false),
              ),
              if (supportsCamera)
                AppButton.outline(
                  label: l10n.questionImageCamera,
                  icon: AppIcons.scan,
                  onPressed: () => onPick(true),
                ),
            ],
          ),
        if (error) ...[
          const SizedBox(height: AppSpacing.s8),
          AppFieldError(l10n.questionImageError),
        ],
      ],
    );
  }
}

/// Marks an option as correct: its letter in a bubble, filled when correct.
class _CorrectToggle extends StatelessWidget {
  const _CorrectToggle({
    super.key,
    required this.letter,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final String letter;
  final bool selected;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        checked: selected,
        label: '$label $letter',
        excludeSemantics: true,
        child: AppFocusRing(
          child: InkResponse(
            onTap: () => onChanged(!selected),
            radius: AppSizes.minTouch / 2,
            child: SizedBox.square(
              dimension: AppSizes.minTouch,
              child: Center(
                child: AnswerBubble(
                  size: 36,
                  label: letter,
                  icon: selected ? AppIcons.check : null,
                  state: selected ? BubbleState.filled : BubbleState.empty,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagChip extends ConsumerWidget {
  const _TagChip({required this.nodeId, required this.onDeleted});

  final String nodeId;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = ref.watch(curriculumTagLabelProvider(nodeId)).value ?? '…';
    return InputChip(
      label: Text(label),
      onDeleted: onDeleted,
      deleteButtonTooltipMessage: context.l10n.questionTagRemove,
    );
  }
}

/// Option letter shown to the teacher: A, B, C...
String optionLetter(int index) => String.fromCharCode(65 + index);

String questionErrorText(AppLocalizations l10n, QuestionError e) => switch (e) {
  QuestionError.emptyStem => l10n.questionErrorEmptyStem,
  QuestionError.tooFewOptions => l10n.questionErrorTooFewOptions,
  QuestionError.tooManyOptions => l10n.questionErrorTooManyOptions,
  QuestionError.emptyOption => l10n.questionErrorEmptyOption,
  QuestionError.duplicateOption => l10n.questionErrorDuplicateOption,
  QuestionError.noCorrectAnswer => l10n.questionErrorNoCorrect,
  QuestionError.trueFalseNeedsOneAnswer => l10n.questionErrorTrueFalse,
  QuestionError.invalidPoints => l10n.questionErrorPoints,
};
