import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/widgets/async_state.dart';
import '../../../core/export/save_file.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../../print/domain/answer_sheet_layout.dart';
import '../../question_bank/domain/markup.dart';
import '../data/results_export.dart';
import '../data/submissions_repository.dart';
import 'restart_exam.dart';
import '../domain/exam_results.dart';
import '../domain/integrity_signals.dart';

enum _Tab { summary, students, questions }

/// Resultados del examen (mocks/Resultados del examen.png): average,
/// passed, hardest question; histogram and questions to reinforce;
/// students and questions tabs. Export comes with task 1.9.
class ExamResultsScreen extends ConsumerStatefulWidget {
  const ExamResultsScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<ExamResultsScreen> createState() => _ExamResultsScreenState();
}

class _ExamResultsScreenState extends ConsumerState<ExamResultsScreen> {
  _Tab _tab = _Tab.summary;

  /// Semaphore of the live sessions (empty for paper exams).
  Map<String, LiveTrace> _traces = const {};

  @override
  void initState() {
    super.initState();
    ref.read(submissionsRepositoryProvider).liveTraces(widget.examId).then((t) {
      if (mounted) setState(() => _traces = t);
    });
  }

  /// Signals of one student, already worded.
  List<String> _signals(ExamResults r, GradedSheet s) {
    final l10n = context.l10n;
    final out = <String>[];
    for (final p in IntegritySignals.similarPairs(r)) {
      final other = identical(p.a, s) ? p.b : (identical(p.b, s) ? p.a : null);
      if (other == null) continue;
      out.add(
        l10n.signalsSameWrong(
          p.sameWrong,
          other.studentName ?? l10n.resultsExtraSheet,
        ),
      );
    }
    final trace = s.studentId == null ? null : _traces[s.studentId];
    if (trace != null) {
      if (trace.leftApp > 0) out.add(l10n.signalsLeftApp(trace.leftApp));
      if (trace.leftMoment > 0) {
        out.add(l10n.signalsLeftMoment(trace.leftMoment));
      }
      if (IntegritySignals.tooFast(_traces).contains(s.studentId)) {
        out.add(l10n.signalsTooFast(trace.duration!.inMinutes));
      }
    }
    return out;
  }

  bool _exporting = false;

  Future<void> _export(ExamResults r, {required bool excel}) async {
    final l10n = context.l10n;
    final export = ResultsExport(
      l10n,
      signals: [
        for (final s in r.sheets)
          for (final text in _signals(r, s))
            (s.studentName ?? l10n.resultsExtraSheet, text),
      ],
    );
    setState(() => _exporting = true);
    try {
      final name = safeFileName(r.exam.title);
      final bool saved;
      if (excel) {
        saved = await saveFileAs(
          fileName: '$name.xlsx',
          bytes: export.xlsx(r),
          mimeType: xlsxMime,
        );
      } else {
        final font = pw.Font.ttf(
          await rootBundle.load('assets/fonts/NotoSans-Variable.ttf'),
        );
        saved = await saveFileAs(
          fileName: '$name.pdf',
          bytes: await export.pdf(r, font),
          mimeType: 'application/pdf',
        );
      }
      if (saved && mounted) showAppMessage(context, l10n.exportSaved);
    } on Object catch (e) {
      if (mounted) showAppMessage(context, l10n.exportFailed('$e'));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _toggleVoid(QuestionStat q) async {
    final l10n = context.l10n;
    final voiding = !q.question.voided;
    if (voiding) {
      final ok = await confirmDialog(
        context,
        message: l10n.resultsVoidConfirm,
        confirm: l10n.resultsVoid,
      );
      if (!ok) return;
    }
    await ref.read(examsRepositoryProvider).setVoided(q.question.id, voiding);
  }

  void _showStudent(ExamResults r, GradedSheet s) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) {
        final c = sheet.colors;
        final t = sheet.type;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.resultsStudentTitle(
                      s.studentName ?? l10n.resultsExtraSheet,
                      ExamScoring.format(s.grade),
                    ),
                    style: t.section.copyWith(color: c.text),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      _ScanImage(submissionId: s.submissionId),
                      ...() {
                        final signals = _signals(r, s);
                        if (signals.isEmpty) return const <Widget>[];
                        return [
                          AppBanner(
                            tone: AppTone.warning,
                            title: l10n.signalsTitle,
                            message: [
                              ...signals.map((x) => '• $x'),
                              l10n.signalsDisclaimer,
                            ].join('\n'),
                          ),
                          const SizedBox(height: 8),
                        ];
                      }(),
                      for (final q in r.questions)
                        () {
                          final chosen = s.chosen[q.question.id];
                          final ok = s.correct[q.question.id] ?? false;
                          final color = q.question.voided
                              ? c.textMuted
                              : (ok ? c.success : c.danger);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: AppIcon(
                              q.question.voided
                                  ? AppIcons.info
                                  : (ok
                                        ? AppIcons.checkCircle
                                        : AppIcons.crossSquare),
                              color: color,
                            ),
                            title: Text(
                              '${l10n.resultsQuestionShort(q.number)} · '
                              '${Markup.plain(q.question.stem)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodyMedium.copyWith(color: c.text),
                            ),
                            subtitle: Text(
                              q.question.voided
                                  ? l10n.resultsVoided
                                  : l10n.resultsChose(
                                      chosen == null
                                          ? l10n.resultsBlank
                                          : String.fromCharCode(65 + chosen),
                                      ResultsExport.letters(q.question.correct),
                                    ),
                              style: t.bodySmall.copyWith(color: color),
                            ),
                          );
                        }(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// More options: edit the questions, or give the exam again from
  /// scratch (asked by Erick).
  Widget _menu(BuildContext context, ExamResults r) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l10n.moreOptions,
      icon: AppIcon(AppIcons.more, color: context.colors.onBrand),
      onSelected: (action) async {
        if (action == 'edit') {
          await context.push(AppRoutes.exam(widget.examId));
          return;
        }
        final done = await restartExam(
          context,
          ref,
          examId: widget.examId,
          title: r.exam.title,
          sheets: r.sheets.length,
        );
        // Nothing to show here any more: on to the exam (print or live).
        if (done && context.mounted) {
          context.pushReplacement(AppRoutes.exam(widget.examId));
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.examEditQuestions)),
        PopupMenuItem(value: 'restart', child: Text(l10n.examRestart)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = ref.watch(examResultsProvider(widget.examId));
    final gate = asyncGate(
      context,
      results,
      onRetry: () => ref.invalidate(examResultsProvider(widget.examId)),
    );
    if (gate != null) return gate;
    final r = results.value;
    if (r == null) {
      return const Scaffold(body: AppLoadingView());
    }
    final hardest = r.hardest;
    final details = [
      if (r.groupSubject.isNotEmpty) r.groupSubject,
      if (r.groupName.isNotEmpty) r.groupName,
      l10n.resultsCorrected(r.sheets.length, r.studentCount),
    ].join(' · ');

    return Scaffold(
      bottomNavigationBar: AppFooterBar(
        flex: const [10, 14],
        children: [
          AppButton.outline(
            label: l10n.resultsExportPdf,
            icon: AppIcons.download,
            onPressed: r.sheets.isEmpty || _exporting
                ? null
                : () => _export(r, excel: false),
          ),
          AppButton(
            label: l10n.resultsExportExcel,
            icon: AppIcons.download,
            onPressed: r.sheets.isEmpty || _exporting
                ? null
                : () => _export(r, excel: true),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: BlueHeader(
              compact: true,
              leading: const AppBackButton(onBrand: true),
              actions: [_menu(context, r)],
              title: r.exam.title,
              subtitle: details,
              stats: [
                HeaderStat(
                  value: r.average == null
                      ? l10n.reportsNoGrade
                      : ExamScoring.format(r.average!),
                  label: l10n.resultsAverage,
                  highlight: true,
                ),
                HeaderStat(
                  value: '${r.passed}',
                  label: l10n.resultsPassed(r.sheets.length),
                ),
                HeaderStat(
                  value: hardest == null
                      ? l10n.reportsNoGrade
                      : l10n.resultsQuestionShort(hardest.number),
                  label: l10n.resultsHardest,
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: AppContent(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 0, 24),
                child: r.sheets.isEmpty
                    ? _empty(context)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              spacing: AppSpacing.s8,
                              children: [
                                for (final (tab, label) in [
                                  (_Tab.summary, l10n.resultsTabSummary),
                                  (_Tab.students, l10n.resultsTabStudents),
                                  (_Tab.questions, l10n.resultsTabQuestions),
                                ])
                                  AppSegmentPill(
                                    label: label,
                                    height: 40,
                                    selected: _tab == tab,
                                    onTap: () => setState(() => _tab = tab),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          ...switch (_tab) {
                            _Tab.summary => _summary(context, r),
                            _Tab.students => _students(context, r),
                            _Tab.questions => [
                              for (final q
                                  in [...r.questions]..sort(
                                    (a, b) => a.correctShare.compareTo(
                                      b.correctShare,
                                    ),
                                  )) ...[
                                _QuestionCard(
                                  stat: q,
                                  onTap: () => _toggleVoid(q),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ],
                          },
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s32),
      child: Column(
        spacing: AppSpacing.s16,
        children: [
          AppEmptyState(icon: AppIcons.scan, message: l10n.resultsEmpty),
          AppButton(
            label: l10n.resultsScan,
            icon: AppIcons.scan,
            onPressed: () => context.push(AppRoutes.scanner),
          ),
        ],
      ),
    );
  }

  List<Widget> _summary(BuildContext context, ExamResults r) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final reinforce = r.toReinforce.take(3).toList();
    return [
      AppCard(child: _Histogram(results: r)),
      const SizedBox(height: 8),
      Text(
        l10n.resultsHighLow(
          ExamScoring.format(r.highest ?? 0),
          ExamScoring.format(r.lowest ?? 0),
        ),
        style: t.bodySmall.copyWith(color: c.textMuted),
      ),
      const SizedBox(height: 12),
      Semantics(
        header: true,
        child: Text(
          l10n.resultsReinforce,
          style: t.section.copyWith(color: c.text, fontWeight: FontWeight.w700),
        ),
      ),
      const SizedBox(height: 12),
      if (reinforce.isEmpty)
        Text(
          l10n.resultsNothingToReinforce,
          style: t.bodySmall.copyWith(color: c.textMuted),
        )
      else
        for (final q in reinforce) ...[
          _QuestionCard(stat: q, onTap: () => _toggleVoid(q)),
          const SizedBox(height: 10),
        ],
      if (r.byTag.isNotEmpty) ...[
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            l10n.resultsByTag,
            style: t.section.copyWith(
              color: c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final tag in r.byTag)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tag.name,
                      style: t.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                  Text(
                    '${(tag.correctShare * 100).round()}%',
                    style: t.numberOf(20).copyWith(color: c.text),
                  ),
                ],
              ),
            ),
          ),
      ],
    ];
  }

  List<Widget> _students(BuildContext context, ExamResults r) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return [
      for (final s in r.sheets) ...[
        AppListCard(
          dense: true,
          onTap: () => _showStudent(r, s),
          leading: CodeBubble(
            s.listNumber == null ? '–' : '${s.listNumber}',
            highlight: s.grade >= r.passMark,
          ),
          title: s.studentName ?? l10n.resultsExtraSheet,
          subtitle: l10n.resultsPoints(
            ExamScoring.format(s.score),
            ExamScoring.format(s.maxScore),
            s.version,
          ),
          trailing: Text(
            ExamScoring.format(s.grade),
            style: t
                .numberOf(22)
                .copyWith(color: s.grade >= r.passMark ? c.text : c.danger),
          ),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }
}

/// "La mayoría sacó entre 70 y 89" and five bars (Reporte.dc.html: 126 px,
/// gap 10, radius 12/4, majority in `primary`).
class _Histogram extends StatelessWidget {
  const _Histogram({required this.results});

  final ExamResults results;

  String _bound(double share) {
    final v = share * results.scale;
    return ExamScoring.format((v * 10).round() / 10);
  }

  /// "0–59", "60–69" … "90–100" on the exam scale.
  (String, String) _range(int band) {
    const bands = ExamResults.bands;
    final scale = results.scale;
    final unit = scale >= 50 ? 1.0 : 0.5;
    final from = _bound(bands[band]);
    final to = band == bands.length - 1
        ? ExamScoring.format(scale)
        : ExamScoring.format(bands[band + 1] * scale - unit);
    return (from, to);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final h = results.histogram;
    final top = h.fold(0, (a, b) => a > b ? a : b);
    final majority = results.majority;
    final title = majority == null
        ? ''
        : l10n.resultsMajority(_range(majority.$1).$1, _range(majority.$2).$2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          title,
          style: t.section.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: c.text,
          ),
        ),
        SizedBox(
          height: 126,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 10,
            children: [
              for (var i = 0; i < h.length; i++)
                Expanded(
                  child: Semantics(
                    label: l10n.resultsBarSemantics(
                      h[i],
                      _range(i).$1,
                      _range(i).$2,
                    ),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: 6,
                      children: [
                        Text(
                          '${h[i]}',
                          style: t.numberOf(15).copyWith(color: c.text),
                        ),
                        Container(
                          height: top == 0 ? 4 : 4 + 96 * h[i] / top,
                          decoration: BoxDecoration(
                            color:
                                majority != null &&
                                    (i == majority.$1 || i == majority.$2)
                                ? c.primary
                                : c.chartMuted,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                              bottom: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.text, width: 1.5)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ExcludeSemantics(
              child: Row(
                spacing: 10,
                children: [
                  for (var i = 0; i < h.length; i++)
                    Expanded(
                      child: Text(
                        '${_range(i).$1}–${_range(i).$2}',
                        textAlign: TextAlign.center,
                        style: t.caption.copyWith(
                          fontSize: 11,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "P7 · statement", share of correct answers with a bar, and the wrong
/// option most chosen.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.stat, this.onTap});

  final QuestionStat stat;

  /// Void or restore the question.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final pct = (stat.correctShare * 100).round();
    final color = stat.correctShare < 0.5
        ? c.danger
        : (stat.correctShare < 0.7 ? c.warning : c.success);
    final wrong = stat.commonWrongOption;
    final voided = stat.question.voided;
    return MergeSemantics(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    '${l10n.resultsQuestionShort(stat.number)} · '
                    '${Markup.plain(stat.question.stem)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
                Text(
                  '$pct%',
                  style: t.numberOf(22).copyWith(height: 1, color: color),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.full),
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: c.surfaceVariant),
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: stat.correctShare.clamp(0, 1),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              voided
                  ? l10n.resultsVoided
                  : wrong == null
                  ? l10n.resultsCorrectShare(pct)
                  : '${l10n.resultsCorrectShare(pct)} · '
                        '${l10n.resultsCommonWrong(_letter(wrong))}',
              style: t.caption.copyWith(color: c.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  static String _letter(int i) => i < AnswerSheetLayout.optionLabels.length
      ? AnswerSheetLayout.optionLabels[i]
      : String.fromCharCode(65 + i);
}

/// The kept photo of a corrected sheet (audit), with "delete".
class _ScanImage extends ConsumerStatefulWidget {
  const _ScanImage({required this.submissionId});

  final String submissionId;

  @override
  ConsumerState<_ScanImage> createState() => _ScanImageState();
}

class _ScanImageState extends ConsumerState<_ScanImage> {
  late Future<Uint8List?> _image = ref
      .read(submissionsRepositoryProvider)
      .scanImage(widget.submissionId);

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await confirmDialog(
      context,
      message: l10n.resultsDeleteImageConfirm,
      confirm: l10n.delete,
    );
    if (!ok) return;
    await ref
        .read(submissionsRepositoryProvider)
        .deleteScanImage(widget.submissionId);
    setState(() => _image = Future.value());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: _image,
    builder: (context, snap) {
      final bytes = snap.data;
      if (bytes == null) return const SizedBox.shrink();
      final l10n = context.l10n;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.banner),
              child: InteractiveViewer(
                maxScale: 4,
                child: Image.memory(
                  bytes,
                  height: 260,
                  fit: BoxFit.contain,
                  semanticLabel: l10n.resultsScanImage,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton.text(
                label: l10n.resultsDeleteImage,
                icon: AppIcons.trash,
                onPressed: _delete,
              ),
            ),
          ],
        ),
      );
    },
  );
}
