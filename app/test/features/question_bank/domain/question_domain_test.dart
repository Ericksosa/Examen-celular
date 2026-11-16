import 'package:examen_app/features/question_bank/domain/markup.dart';
import 'package:examen_app/features/question_bank/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Markup.parse', () {
    test('bold, italic and plain runs', () {
      expect(Markup.parse('Halla **x** si *y* = 2'), const [
        MarkupSpan('Halla '),
        MarkupSpan('x', bold: true),
        MarkupSpan(' si '),
        MarkupSpan('y', italic: true),
        MarkupSpan(' = 2'),
      ]);
    });

    test('nested bold and italic', () {
      expect(Markup.parse('**a *b* c**'), const [
        MarkupSpan('a ', bold: true),
        MarkupSpan('b', bold: true, italic: true),
        MarkupSpan(' c', bold: true),
      ]);
    });

    test('unclosed markers stay as text', () {
      expect(Markup.parse('2 * 3 = 6'), const [MarkupSpan('2 * 3 = 6')]);
      expect(Markup.parse('**hola'), const [MarkupSpan('**hola')]);
    });

    test(r'escaped \* is a literal star', () {
      expect(Markup.parse(r'5 \* 4 y **b**'), const [
        MarkupSpan('5 * 4 y '),
        MarkupSpan('b', bold: true),
      ]);
      expect(Markup.plain(r'a\\b'), r'a\b');
    });

    test('plain keeps symbols, tildes and ñ', () {
      expect(
        Markup.plain('¿Cuánto es **√9** × π? (año)'),
        '¿Cuánto es √9 × π? (año)',
      );
    });

    test('wrap selection and cursor', () {
      final r = Markup.wrap('el gato', 3, 7, '**');
      expect(r.text, 'el **gato**');
      expect((r.start, r.end), (5, 9));
      final empty = Markup.wrap('ab', 1, 1, '*');
      expect(empty.text, 'a**b');
      expect(empty.start, 2);
    });
  });

  group('QuestionDraft.validate', () {
    var n = 0;
    String id() => 'o${n++}';

    QuestionDraft mc(List<String> texts, Set<int> correct) {
      final options = [
        for (final t in texts) QuestionOption(id: id(), text: t),
      ];
      return QuestionDraft(
        type: QuestionType.multipleChoice,
        stem: '¿Cuál es la capital?',
        options: options,
        correctOptionIds: {for (final i in correct) options[i].id},
      );
    }

    test('valid multiple choice', () {
      expect(mc(['Santo Domingo', 'Santiago'], {0}).validate(), isEmpty);
    });

    test('needs at least one correct answer', () {
      expect(mc(['A', 'B'], {}).validate(), [QuestionError.noCorrectAnswer]);
    });

    test('several correct answers are allowed', () {
      expect(mc(['A', 'B', 'C'], {0, 2}).validate(), isEmpty);
    });

    test('options cannot be empty (markup-only counts as empty)', () {
      expect(mc(['A', '  ', '****'], {0}).validate(), [
        QuestionError.emptyOption,
      ]);
    });

    test('2 to 6 options', () {
      expect(mc(['A'], {0}).validate(), contains(QuestionError.tooFewOptions));
      expect(
        mc(['A', 'B', 'C', 'D', 'E', 'F', 'G'], {0}).validate(),
        contains(QuestionError.tooManyOptions),
      );
      expect(mc(['A', 'B', 'C', 'D', 'E', 'F'], {0}).validate(), isEmpty);
    });

    test('duplicate options (ignoring case and markup)', () {
      expect(mc(['Perro', '**perro**'], {0}).validate(), [
        QuestionError.duplicateOption,
      ]);
    });

    test('empty stem and invalid points', () {
      final d = mc(['A', 'B'], {0}).copyWith(stem: ' ** ** ', defaultPoints: 0);
      expect(d.validate(), [
        QuestionError.emptyStem,
        QuestionError.invalidPoints,
      ]);
    });

    test('correct ids of removed options do not count', () {
      final d = mc(['A', 'B'], {0});
      final removed = d.copyWith(
        options: [
          d.options[1],
          QuestionOption(id: id(), text: 'C'),
        ],
      );
      expect(removed.validate(), [QuestionError.noCorrectAnswer]);
    });

    test('true/false needs exactly one answer', () {
      final tf = mc(['A', 'B'], {0}).withType(QuestionType.trueFalse, id);
      expect(tf.options, TrueFalseIds.options);
      expect(tf.validate(), [QuestionError.trueFalseNeedsOneAnswer]);
      expect(
        tf.copyWith(correctOptionIds: {TrueFalseIds.falseId}).validate(),
        isEmpty,
      );
      expect(
        tf
            .copyWith(
              correctOptionIds: {TrueFalseIds.trueId, TrueFalseIds.falseId},
            )
            .validate(),
        [QuestionError.trueFalseNeedsOneAnswer],
      );
    });

    test('back to multiple choice starts with 4 empty options', () {
      final d = mc(['A', 'B'], {0})
          .withType(QuestionType.trueFalse, id)
          .withType(QuestionType.multipleChoice, id);
      expect(d.options, hasLength(4));
      expect(d.options.every((o) => o.text.isEmpty), isTrue);
      expect(d.correctOptionIds, isEmpty);
    });

    test('options and ids round-trip through JSON', () {
      final d = mc(['Ñandú', '**Águila**'], {1});
      expect(
        QuestionDraft.decodeOptions(QuestionDraft.encodeOptions(d.options)),
        d.options,
      );
      expect(QuestionDraft.decodeIds(QuestionDraft.encodeIds(['a', 'b'])), [
        'a',
        'b',
      ]);
    });
  });
}
