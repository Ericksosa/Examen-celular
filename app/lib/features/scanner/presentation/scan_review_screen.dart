import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../print/domain/answer_sheet_layout.dart';
import '../../print/domain/sheet_qr_payload.dart';
import '../domain/bubble_classifier.dart' hide BubbleState;
import '../domain/bubble_classifier.dart' as reader show BubbleState;
import '../domain/sheet_read_result.dart';

/// Review of one scanned sheet (mocks/Revisión de marcas dudosas.png):
/// who it belongs to, the doubtful question explained, every question with
/// its bubbles and the actions "Dejar en blanco" / "Confirmar". A doubtful
/// mark never counts until the teacher confirms it (DESIGN.md §4).
/// Prototype: corrections are not saved yet (task 1.7).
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

  List<int> get _doubtful => [
    for (var q = 0; q < widget.result.answers.length; q++)
      if (widget.result.answers[q].isDoubtful) q,
  ];

  /// First doubtful question the teacher has not resolved yet.
  int? get _current {
    for (final q in _doubtful) {
      if (!_edited.contains(q)) return q;
    }
    return null;
  }

  void _tap(int question, int option) => setState(() {
    _selected[question] = _selected[question] == option ? null : option;
    _edited.add(question);
  });

  void _resolve({required bool blank}) {
    final q = _current;
    if (q == null) {
      // Done: the scanner saves these answers.
      Navigator.of(context).pop(List<int?>.of(_selected));
      return;
    }
    setState(() {
      if (blank) _selected[q] = null;
      _edited.add(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final r = widget.result;
    final doubtful = _doubtful;
    final current = _current;
    final resolved = doubtful.where(_edited.contains).length;

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.scanReviewTitle,
        subtitle: current == null
            ? l10n.scanReviewNonePending
            : l10n.scanReviewPending(resolved + 1, doubtful.length),
      ),
      bottomNavigationBar: AppFooterBar(
        flex: const [11, 10],
        children: [
          AppButton.outline(
            label: l10n.scanReviewLeaveBlank,
            onPressed: current == null ? null : () => _resolve(blank: true),
          ),
          AppButton(
            label: l10n.scanReviewConfirm,
            onPressed: () => _resolve(blank: false),
          ),
        ],
      ),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          _Header(
            result: r,
            answered: _selected.where((s) => s != null).length,
          ),
          const SizedBox(height: AppSpacing.s16),
          if (current == null)
            AppBanner(tone: AppTone.success, message: l10n.scanReviewAllClear)
          else
            AppBanner(
              tone: AppTone.warning,
              message: r.answers[current].state == QuestionState.multiple
                  ? l10n.scanReviewDoubleMark(current + 1)
                  : l10n.scanReviewFaintMark(current + 1),
            ),
          const SizedBox(height: AppSpacing.s16),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Column(
              children: [
                for (var q = 0; q < r.answers.length; q++)
                  _QuestionRow(
                    number:
                        (AnswerSheetLayout.byId(
                              r.qr?.layoutId ?? 1,
                            )?.firstQuestion ??
                            0) +
                        q +
                        1,
                    reading: r.answers[q],
                    selected: _selected[q],
                    edited: _edited.contains(q),
                    onTap: (o) => _tap(q, o),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.scanReviewTapHint,
            style: t.caption.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}

/// Brand card: version bubble, who the sheet belongs to (from the QR) and
/// the answered questions as a big number.
class _Header extends StatelessWidget {
  const _Header({required this.result, required this.answered});

  final SheetReadResult result;
  final int answered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final qr = result.qr;
    if (qr == null) {
      return AppBanner(
        tone: AppTone.danger,
        icon: AppIcons.scan,
        message: l10n.scanReviewQrMissing,
      );
    }
    return AppCard.brand(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        spacing: 14,
        children: [
          CodeBubble(qr.version.code, size: 48, highlight: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.scanReviewStudent(qr.studentId),
                  style: t.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.onBrand,
                  ),
                ),
                Text(
                  l10n.scanReviewSheetMeta(
                    qr.version.code,
                    result.elapsed.inMilliseconds,
                  ),
                  style: t.bodySmall.copyWith(color: c.onBrandMuted),
                ),
              ],
            ),
          ),
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$answered',
                  style: t.numberOf(34).copyWith(color: c.azulClaro),
                ),
                Text(
                  l10n.scanReviewAnswered(result.answers.length),
                  style: t.caption.copyWith(color: c.onBrandMuted),
                ),
              ],
            ),
          ),
        ],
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
    final c = context.colors;
    final t = context.type;
    final doubtful = reading.isDoubtful && !edited;

    final Widget status;
    if (doubtful) {
      status = Text(
        l10n.scanReviewDoubtful.toUpperCase(),
        style: t.caption.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.96,
          color: c.onWarningContainer,
        ),
      );
    } else if (edited) {
      status = Text(
        l10n.scanReviewEdited,
        textAlign: TextAlign.end,
        style: t.label.copyWith(fontSize: 13, color: c.primary),
      );
    } else if (selected == null) {
      status = Text(
        l10n.scanReasonBlank,
        style: t.label.copyWith(fontSize: 14, color: c.textMuted),
      );
    } else {
      status = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          AppIcon(AppIcons.check, size: 18, color: c.success),
          Text(
            l10n.scanReviewRead,
            style: t.label.copyWith(fontSize: 14, color: c.success),
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: doubtful ? c.warningContainer : null,
        borderRadius: BorderRadius.circular(AppRadii.header),
        border: doubtful
            ? Border.all(color: c.warning, width: AppSizes.borderStrong)
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$number',
              style: t.numberOf(20).copyWith(color: c.text),
            ),
          ),
          for (var o = 0; o < reading.fills.length; o++)
            _Bubble(
              label: AnswerSheetLayout.optionLabels[o],
              question: number,
              marked:
                  selected == o ||
                  (doubtful && reading.bubbles[o] != reader.BubbleState.empty),
              doubtful: doubtful,
              onTap: () => onTap(o),
            ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: status,
            ),
          ),
        ],
      ),
    );
  }
}

/// One option: marked = filled `text` (the pencil mark), else an empty
/// bubble. On a doubtful row the marks get a 3 px `warning` ring.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.label,
    required this.question,
    required this.marked,
    required this.doubtful,
    required this.onTap,
  });

  final String label;
  final int question;
  final bool marked;
  final bool doubtful;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = doubtful ? 40.0 : AppSizes.bubbleReview;
    return Semantics(
      button: true,
      selected: marked,
      label: context.l10n.scanReviewBubble(question, label),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppSizes.minTouch / 2,
        child: SizedBox(
          width: 46,
          height: 52,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: marked ? c.text : c.surface,
                border: Border.all(
                  color: marked ? (doubtful ? c.warning : c.text) : c.outline,
                  width: marked && doubtful ? 3 : AppSizes.border,
                ),
              ),
              child: Text(
                label,
                style: context.type.label.copyWith(
                  color: marked ? c.surface : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
