import 'dart:convert';

import 'markup.dart';

/// Question types. Phase 1 only has the two that fit the bubble sheet.
enum QuestionType { multipleChoice, trueFalse }

/// Phase 1: every question is private. Shared bank comes in phase 3.
enum QuestionVisibility { private }

/// One answer option. [id] is stable so the answer key survives edits and
/// option shuffling in exam versions (task 1.5).
class QuestionOption {
  const QuestionOption({required this.id, required this.text});

  final String id;

  /// Markup text. Empty for true/false options (labels come from l10n).
  final String text;

  QuestionOption copyWith({String? text}) =>
      QuestionOption(id: id, text: text ?? this.text);

  Map<String, Object?> toJson() => {'id': id, 'text': text};

  static QuestionOption fromJson(Map<String, Object?> j) => QuestionOption(
    id: j['id']! as String,
    text: (j['text'] as String?) ?? '',
  );

  @override
  bool operator ==(Object other) =>
      other is QuestionOption && other.id == id && other.text == text;

  @override
  int get hashCode => Object.hash(id, text);
}

/// Fixed option ids for true/false questions.
abstract final class TrueFalseIds {
  static const String trueId = 'true';
  static const String falseId = 'false';
  static const List<QuestionOption> options = [
    QuestionOption(id: trueId, text: ''),
    QuestionOption(id: falseId, text: ''),
  ];
}

enum QuestionError {
  emptyStem,
  tooFewOptions,
  tooManyOptions,
  emptyOption,
  duplicateOption,
  noCorrectAnswer,
  trueFalseNeedsOneAnswer,
  invalidPoints,
}

/// A question being edited, before it is saved. Pure value object.
class QuestionDraft {
  const QuestionDraft({
    required this.type,
    required this.stem,
    required this.options,
    required this.correctOptionIds,
    this.defaultPoints = 1,
    this.curriculumNodeIds = const [],
    this.imageId,
  });

  /// New multiple-choice question with [optionCount] empty options.
  factory QuestionDraft.multipleChoice({
    required String Function() newOptionId,
    int optionCount = 4,
  }) => QuestionDraft(
    type: QuestionType.multipleChoice,
    stem: '',
    options: [
      for (var i = 0; i < optionCount; i++)
        QuestionOption(id: newOptionId(), text: ''),
    ],
    correctOptionIds: const {},
  );

  static const int minOptions = 2;
  static const int maxOptions = 6;

  final QuestionType type;

  /// Markup text of the question.
  final String stem;
  final List<QuestionOption> options;

  /// One or more ids from [options] (true/false: exactly one).
  final Set<String> correctOptionIds;
  final double defaultPoints;
  final List<String> curriculumNodeIds;
  final String? imageId;

  QuestionDraft copyWith({
    QuestionType? type,
    String? stem,
    List<QuestionOption>? options,
    Set<String>? correctOptionIds,
    double? defaultPoints,
    List<String>? curriculumNodeIds,
    String? Function()? imageId,
  }) => QuestionDraft(
    type: type ?? this.type,
    stem: stem ?? this.stem,
    options: options ?? this.options,
    correctOptionIds: correctOptionIds ?? this.correctOptionIds,
    defaultPoints: defaultPoints ?? this.defaultPoints,
    curriculumNodeIds: curriculumNodeIds ?? this.curriculumNodeIds,
    imageId: imageId != null ? imageId() : this.imageId,
  );

  /// Switches type. Going to true/false replaces the options; going back to
  /// multiple choice starts from empty options.
  QuestionDraft withType(QuestionType t, String Function() newOptionId) {
    if (t == type) return this;
    return switch (t) {
      QuestionType.trueFalse => copyWith(
        type: t,
        options: TrueFalseIds.options,
        correctOptionIds: const {},
      ),
      QuestionType.multipleChoice => copyWith(
        type: t,
        options: [
          for (var i = 0; i < 4; i++)
            QuestionOption(id: newOptionId(), text: ''),
        ],
        correctOptionIds: const {},
      ),
    };
  }

  /// Every problem, in the order the editor shows them. Empty = valid.
  List<QuestionError> validate() {
    final errors = <QuestionError>[];
    if (Markup.plain(stem).trim().isEmpty) errors.add(QuestionError.emptyStem);
    final ids = {for (final o in options) o.id};
    final correct = correctOptionIds.where(ids.contains).toSet();
    switch (type) {
      case QuestionType.multipleChoice:
        if (options.length < minOptions) {
          errors.add(QuestionError.tooFewOptions);
        }
        if (options.length > maxOptions) {
          errors.add(QuestionError.tooManyOptions);
        }
        final texts = [for (final o in options) Markup.plain(o.text).trim()];
        if (texts.any((t) => t.isEmpty)) errors.add(QuestionError.emptyOption);
        final nonEmpty = [
          for (final t in texts)
            if (t.isNotEmpty) t.toLowerCase(),
        ];
        if (nonEmpty.toSet().length != nonEmpty.length) {
          errors.add(QuestionError.duplicateOption);
        }
        if (correct.isEmpty) errors.add(QuestionError.noCorrectAnswer);
      case QuestionType.trueFalse:
        if (correct.length != 1) {
          errors.add(QuestionError.trueFalseNeedsOneAnswer);
        }
    }
    if (!(defaultPoints > 0) || defaultPoints > 1000) {
      errors.add(QuestionError.invalidPoints);
    }
    return errors;
  }

  bool get isValid => validate().isEmpty;

  static String encodeOptions(List<QuestionOption> options) =>
      jsonEncode([for (final o in options) o.toJson()]);

  static List<QuestionOption> decodeOptions(String json) => [
    for (final o in jsonDecode(json) as List)
      QuestionOption.fromJson((o as Map).cast<String, Object?>()),
  ];

  static String encodeIds(Iterable<String> ids) => jsonEncode(ids.toList());

  static List<String> decodeIds(String json) =>
      (jsonDecode(json) as List).cast<String>();
}
