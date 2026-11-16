import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/sync_columns.dart';
import '../../../core/l10n/l10n.dart';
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
    setState(() => _loading = true);
    final q = await ref
        .read(questionsRepositoryProvider)
        .getQuestion(widget.questionId!);
    if (!mounted) return;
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
    final errors = _showErrors ? _current.validate() : const <QuestionError>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? l10n.questionEdit : l10n.questionNew),
        actions: [
          TextButton(
            onPressed: _saving || _loading ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<QuestionType>(
                  segments: [
                    ButtonSegment(
                      value: QuestionType.multipleChoice,
                      label: Text(l10n.questionTypeMultipleChoice),
                    ),
                    ButtonSegment(
                      value: QuestionType.trueFalse,
                      label: Text(l10n.questionTypeTrueFalse),
                    ),
                  ],
                  selected: {_draft.type},
                  onSelectionChanged: (s) =>
                      _update(_current.withType(s.first, newId)),
                ),
                const SizedBox(height: 16),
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
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  MarkupText(_stem.text),
                ],
                const SizedBox(height: 16),
                _ImageSection(
                  imageId: _draft.imageId,
                  supportsCamera: _picker.supportsCamera,
                  error: _imageError,
                  onPick: (camera) => _pickImage(camera: camera),
                  onRemove: () =>
                      _update(_current.copyWith(imageId: () => null)),
                ),
                const Divider(height: 32),
                if (_draft.type == QuestionType.multipleChoice)
                  _multipleChoiceOptions(l10n)
                else
                  _trueFalseOptions(l10n),
                const Divider(height: 32),
                TextField(
                  controller: _points,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.questionPoints),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.questionTags,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
                    ActionChip(
                      avatar: const Icon(Icons.add),
                      label: Text(l10n.questionTagAdd),
                      onPressed: _addTag,
                    ),
                  ],
                ),
                if (errors.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  for (final e in errors)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        questionErrorText(l10n, e),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.save),
                ),
              ],
            ),
    );
  }

  Widget _multipleChoiceOptions(AppLocalizations l10n) {
    final canRemove = _draft.options.length > QuestionDraft.minOptions;
    final canAdd = _draft.options.length < QuestionDraft.maxOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.questionOptions,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(
          l10n.questionOptionsHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final (i, o) in _draft.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  key: Key('correct_$i'),
                  value: _draft.correctOptionIds.contains(o.id),
                  semanticLabel: l10n.questionCorrectAnswer,
                  onChanged: (v) {
                    final ids = {..._draft.correctOptionIds};
                    v == true ? ids.add(o.id) : ids.remove(o.id);
                    _update(_current.copyWith(correctOptionIds: ids));
                  },
                ),
                Expanded(
                  child: MarkupField(
                    fieldKey: Key('option_$i'),
                    controller: _optionText[o.id]!,
                    label: l10n.questionOptionLabel(optionLetter(i)),
                  ),
                ),
                IconButton(
                  tooltip: l10n.questionOptionRemove,
                  icon: const Icon(Icons.close),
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
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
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
            icon: const Icon(Icons.add),
            label: Text(l10n.questionOptionAdd),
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
        Text(
          l10n.questionCorrectAnswer,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (id, label) in [
              (TrueFalseIds.trueId, l10n.questionTrue),
              (TrueFalseIds.falseId, l10n.questionFalse),
            ])
              ChoiceChip(
                label: Text(label),
                selected: selected == id,
                onSelected: (_) =>
                    _update(_current.copyWith(correctOptionIds: {id})),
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
        Text(l10n.questionImage, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        if (image != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: Image.memory(image.bytes, fit: BoxFit.contain),
            ),
          ),
          TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.questionImageRemove),
          ),
        ] else
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => onPick(false),
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.questionImageGallery),
              ),
              if (supportsCamera)
                OutlinedButton.icon(
                  onPressed: () => onPick(true),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.questionImageCamera),
                ),
            ],
          ),
        if (error)
          Text(
            l10n.questionImageError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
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
