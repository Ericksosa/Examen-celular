import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../print/domain/answer_sheet_layout.dart';
import '../../print/domain/sheet_qr_payload.dart';
import '../domain/bubble_classifier.dart';
import '../domain/sheet_read_result.dart';

/// Shows what the reader found on one sheet. Doubtful questions (double or
/// faint/half-erased marks) are highlighted; tapping a bubble corrects it.
/// Prototype: corrections are not saved yet.
class ScanReviewScreen extends StatefulWidget {
  const ScanReviewScreen({super.key, required this.result});

  final SheetReadResult result;

  @override
  State<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends State<ScanReviewScreen> {
  /// Selected option per question (null = blank).
  late final List<int?> _selected = [
    for (final a in widget.result.answers)
      a.state == QuestionState.multiple ? null : a.selected,
  ];
  final Set<int> _edited = {};

  void _tap(int question, int option) => setState(() {
    _selected[question] = _selected[question] == option ? null : option;
    _edited.add(question);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.result;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanReviewTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _Header(result: r),
          const SizedBox(height: 8),
          Text(
            l10n.scanReviewTapHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (var q = 0; q < r.answers.length; q++)
            _QuestionRow(
              number: q + 1,
              reading: r.answers[q],
              selected: _selected[q],
              edited: _edited.contains(q),
              onTap: (o) => _tap(q, o),
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.document_scanner_outlined),
        label: Text(l10n.scanAgain),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.result});

  final SheetReadResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final qr = result.qr;
    final doubtful = result.doubtfulCount;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (qr != null)
              Text(
                l10n.scanReviewSheetInfo(
                  qr.examId,
                  qr.version.code,
                  qr.studentId,
                ),
                style: Theme.of(context).textTheme.titleMedium,
              )
            else
              Row(
                children: [
                  Icon(Icons.qr_code_2, color: scheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.scanReviewQrMissing,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              l10n.scanReviewDoubtfulCount(doubtful),
              style: TextStyle(
                color: doubtful > 0 ? scheme.tertiary : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.scanReadTime(result.elapsed.inMilliseconds),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.number,
    required this.reading,
    required this.selected,
    required this.edited,
    required this.onTap,
  });

  final int number;
  final QuestionReading reading;
  final int? selected;
  final bool edited;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final doubtful = reading.isDoubtful && !edited;

    final String? note = edited
        ? l10n.scanReviewEdited
        : switch (reading.state) {
            QuestionState.multiple => l10n.scanReasonMultiple,
            QuestionState.uncertain => l10n.scanReasonUncertain,
            QuestionState.blank => l10n.scanReasonBlank,
            QuestionState.answered => null,
          };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: doubtful ? scheme.tertiaryContainer : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$number',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          for (var o = 0; o < reading.fills.length; o++)
            _Bubble(
              label: AnswerSheetLayout.optionLabels[o],
              fill: reading.fills[o],
              selected: selected == o,
              onTap: () => onTap(o),
            ),
          const SizedBox(width: 8),
          if (note != null)
            Expanded(
              child: Text(
                note,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: doubtful ? scheme.onTertiaryContainer : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One option. The grey tint shows how dark the reader measured the bubble,
/// so the teacher can see why a question was flagged.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.label,
    required this.fill,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double fill;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final measured = Color.lerp(
      scheme.surface,
      scheme.onSurface,
      fill.clamp(0.0, 1.0) * 0.8,
    )!;
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: measured,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outline,
                width: selected ? 3 : 1,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: fill > 0.45 ? scheme.surface : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
