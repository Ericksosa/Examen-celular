import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exam_versions_repository.dart';
import '../../exams/data/exams_repository.dart';
import '../../subscription/domain/entitlements.dart';
import '../../exams/domain/exam_enums.dart';
import '../../exams/domain/version_shuffler.dart';
import '../../groups/data/groups_repository.dart';
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/markup.dart';
import '../../question_bank/domain/question_draft.dart';
import '../data/exam_print_builder.dart';
import '../domain/answer_sheet_layout.dart';

/// Imprimir (mocks/Impresión.png): how many sheets, what goes in the PDF
/// (exam, answer sheets, blank extra sheets, teacher's key) and share/print.
/// Everything is built on the device, offline.
class PrintScreen extends ConsumerStatefulWidget {
  const PrintScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends ConsumerState<PrintScreen> {
  static const String _fontAsset = 'assets/fonts/NotoSans-Variable.ttf';

  bool _exam = true;
  bool _sheets = true;
  bool _key = true;
  int _extra = 5;
  bool _busy = false;

  /// Answer sheet for this exam on the paper chosen in Configuración.
  List<AnswerSheetLayout>? _layoutFor(List<ExamQuestionItem> items) {
    final paper = ref.read(preferencesProvider).value?.paper == PaperSize.a4
        ? SheetPaper.a4
        : SheetPaper.letter;
    var maxOptions = 2;
    for (final i in items) {
      final n = QuestionsRepository.toDraft(i.question).options.length;
      if (n > maxOptions) maxOptions = n;
    }
    return AnswerSheetLayout.sheetsForExam(
      questions: items.length,
      maxOptions: maxOptions,
      paper: paper,
    );
  }

  Future<Uint8List> _build() async {
    final l10n = context.l10n;
    final exam = await ref.read(examsRepositoryProvider).getExam(widget.examId);
    final items = await ref
        .read(examsRepositoryProvider)
        .getItems(widget.examId);
    final groups = ref.read(groupsRepositoryProvider);
    final group = await groups.getGroup(exam!.groupId);
    final students = await groups.getStudents(exam.groupId);
    final font = pw.Font.ttf(await rootBundle.load(_fontAsset));
    final teacher =
        (await ref.read(preferencesRepositoryProvider).get()).teacherName;
    final total = ExamScoring.totalPoints([
      for (final i in items) i.examQuestion.points,
    ]);

    final plans = await ref
        .read(examVersionsRepositoryProvider)
        .sync(widget.examId);
    final byId = {for (final i in items) i.examQuestion.id: i};

    PrintQuestion question(VersionPlan plan, String examQuestionId) {
      final item = byId[examQuestionId]!;
      final d = QuestionsRepository.toDraft(item.question);
      final tf = d.type == QuestionType.trueFalse;
      final order = plan.optionOrders[examQuestionId]!;
      final text = {
        for (final o in d.options)
          o.id: tf
              ? (o.id == TrueFalseIds.trueId
                    ? l10n.questionTrue
                    : l10n.questionFalse)
              : Markup.plain(o.text),
      };
      return PrintQuestion(
        stem: Markup.plain(d.stem),
        options: [for (final id in order) text[id] ?? ''],
        correct: {
          for (final (j, id) in order.indexed)
            if (d.correctOptionIds.contains(id)) j,
        },
        points: ExamScoring.format(item.examQuestion.points),
      );
    }

    final versions = [
      for (final p in plans)
        PrintVersion(
          version: p.version,
          questions: [for (final id in p.questionOrder) question(p, id)],
        ),
    ];

    return ExamPrintBuilder(font: font).build(
      examId: exam.id,
      versions: versions,
      sheetLayouts: _layoutFor(items),
      includeExam: _exam,
      includeKey: _key,
      extraSheets: _extra,
      students: _sheets
          ? [
              for (final (i, s) in students.indexed)
                PrintStudent(
                  id: s.id,
                  label: '${s.listNumber} · ${s.name}',
                  version: VersionShuffler.versionFor(i, versions.length),
                ),
            ]
          : const [],
      texts: ExamPrintTexts(
        title: exam.title,
        subtitle: [
          if (teacher.isNotEmpty) teacher,
          l10n.printExamSubtitle(group?.name ?? '', ExamScoring.format(total)),
        ].join(' · '),
        nameLabel: l10n.answerSheetNameLabel,
        instructions: exam.instructions,
        keyTitle: l10n.printKeyTitle,
        keyWarning: l10n.printKeyWarning,
        sheetTitle: l10n.answerSheetTitle,
        sheetInstructions: l10n.answerSheetInstructions,
        sheetInfo: (student, version) => [
          exam.title,
          if (student.isNotEmpty) student,
          if (version.isNotEmpty) version,
        ].join(' · '),
        versionLabel: l10n.versionLetter,
        dateLabel: l10n.printDateLabel,
        pointsLabel: l10n.printPoints,
      ),
    );
  }

  Future<void> _run(
    Future<void> Function(Uint8List pdf, String name) action,
  ) async {
    setState(() => _busy = true);
    try {
      final pdf = await _build();
      final exam = ref.read(examByIdProvider(widget.examId)).value;
      await action(pdf, '${exam?.title ?? 'examen'}.pdf');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final examAsync = ref.watch(examByIdProvider(widget.examId));
    final gate = asyncGate(
      context,
      examAsync,
      onRetry: () => ref.invalidate(examByIdProvider(widget.examId)),
    );
    if (gate != null) return gate;
    final exam = examAsync.value;
    final items = ref.watch(examItemsProvider(widget.examId)).value ?? const [];
    final versionCount =
        ref.watch(examVersionsProvider(widget.examId)).value?.length ?? 1;
    final group = exam == null
        ? null
        : ref.watch(groupByIdProvider(exam.groupId)).value;
    final studentCount = exam == null
        ? 0
        : ref.watch(groupStudentCountProvider(exam.groupId)).value ?? 0;
    final layout = _layoutFor(items);
    final fits = layout != null;
    final sheetTotal = (_sheets ? studentCount : 0) + _extra;
    final ent = ref.watch(entitlementsProvider);
    final overLimit =
        ent.maxStudentsPerExam != null &&
        _sheets &&
        studentCount > ent.maxStudentsPerExam!;
    final canPrint = fits && items.isNotEmpty && !_busy && !overLimit;

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.printTitle,
        subtitle: exam == null
            ? null
            : l10n.printSubtitle(exam.title, group?.name ?? ''),
      ),
      bottomNavigationBar: AppFooterBar(
        flex: const [11, 10],
        children: [
          AppButton.outline(
            label: l10n.printShare,
            icon: AppIcons.upload,
            onPressed: canPrint
                ? () => _run(
                    (pdf, name) =>
                        Printing.sharePdf(bytes: pdf, filename: name),
                  )
                : null,
          ),
          AppButton(
            label: l10n.printPrint,
            icon: AppIcons.print,
            onPressed: canPrint
                ? () => _run(
                    (pdf, name) => Printing.layoutPdf(
                      name: name,
                      onLayout: (_) async => pdf,
                    ),
                  )
                : null,
          ),
        ],
      ),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.brand,
              borderRadius: BorderRadius.circular(AppRadii.toast),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
              child: Row(
                spacing: 16,
                children: [
                  const _SheetIllustration(),
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            '$sheetTotal',
                            style: t
                                .numberOf(44)
                                .copyWith(color: c.azulClaro, height: 1),
                          ),
                          Text(
                            l10n.printSheetsCount(sheetTotal),
                            style: t.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.onBrand,
                            ),
                          ),
                          Text(
                            l10n.printSheetsBody,
                            style: t.bodySmall.copyWith(color: c.onBrandMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (overLimit) ...[
            AppBanner(
              tone: AppTone.warning,
              message: l10n.printStudentLimit(ent.maxStudentsPerExam!),
              action: AppButton.text(
                label: l10n.printSeePlans,
                onPressed: () => context.push(
                  AppRoutes.plans,
                  extra: l10n.plansReasonStudents(ent.maxStudentsPerExam!),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (!fits) ...[
            AppBanner(
              tone: AppTone.warning,
              message: l10n.printTooManyQuestions(
                AnswerSheetLayout.maxQuestions,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
            child: Column(
              children: [
                _Item(
                  title: l10n.printExam,
                  detail: l10n.printExamDetail(
                    versionCount,
                    ExamPrintBuilder.examPages(items.length),
                  ),
                  value: _exam,
                  onChanged: (v) => setState(() => _exam = v),
                ),
                _Item(
                  title: l10n.printAnswerSheets,
                  detail: l10n.printAnswerSheetsDetail(studentCount),
                  value: _sheets,
                  onChanged: (v) => setState(() => _sheets = v),
                ),
                _Item(
                  title: l10n.printExtraSheets,
                  detail: l10n.printExtraSheetsDetail,
                  value: _extra > 0,
                  onChanged: (v) => setState(() => _extra = v ? 5 : 0),
                  trailing: _Stepper(
                    value: _extra,
                    onChanged: (v) => setState(() => _extra = v),
                  ),
                ),
                _Item(
                  title: l10n.printKey,
                  detail: l10n.printKeyDetail,
                  value: _key,
                  onChanged: (v) => setState(() => _key = v),
                  last: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppBanner(message: l10n.printOfflineNote),
          if (_busy) ...[
            const SizedBox(height: AppSpacing.s16),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

/// One thing that goes in the PDF: check bubble (tap to leave it out),
/// title, detail and an optional control.
class _Item extends StatelessWidget {
  const _Item({
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
    this.trailing,
    this.last = false,
  });

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? trailing;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Container(
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                  color: c.outlineSubtle,
                  width: AppSizes.borderThin,
                ),
              ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        spacing: 6,
        children: [
          Semantics(
            checked: value,
            label: title,
            child: InkResponse(
              onTap: () => onChanged(!value),
              radius: 24,
              child: SizedBox.square(
                dimension: AppSizes.minTouch,
                child: Center(
                  child: AnswerBubble(
                    size: AppSizes.bubbleCheckbox,
                    state: value ? BubbleState.filled : BubbleState.empty,
                    icon: value ? AppIcons.check : null,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: t.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: value ? c.text : c.textMuted,
                  ),
                ),
                Text(detail, style: t.bodySmall.copyWith(color: c.textMuted)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// "− 5 +" pill for the extra sheets.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    Widget button(String text, String tooltip, VoidCallback? onTap) => Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: SizedBox.square(
          dimension: 36,
          child: Center(
            child: Text(
              text,
              style: context.type
                  .numberOf(20)
                  .copyWith(color: onTap == null ? c.disabledText : c.text),
            ),
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: c.outline, width: AppSizes.border),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(
              '−',
              l10n.printLess,
              value > 0 ? () => onChanged(value - 1) : null,
            ),
            SizedBox(
              width: 24,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: context.type.numberOf(18).copyWith(color: c.text),
              ),
            ),
            button(
              '+',
              l10n.printMore,
              value < 99 ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Small tilted answer sheet: corner markers, bubbles and the QR.
class _SheetIllustration extends StatelessWidget {
  const _SheetIllustration();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -2.5 * math.pi / 180,
        child: SizedBox(
          width: 140,
          height: 190,
          child: CustomPaint(painter: _SheetPainter(context.colors)),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.c);

  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    const paper = Color(0xFFFFFFFF);
    const ink = Color(0xFF0F1B33);
    const ring = Color(0xFF8A8F98);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      Paint()..color = paper,
    );
    final fill = Paint()..color = ink;
    const m = 8.0;
    for (final o in [
      const Offset(m, m),
      Offset(size.width - m - 8, m),
      Offset(m, size.height - m - 8),
    ]) {
      canvas.drawRect(o & const Size(8, 8), fill);
    }
    // QR stripes.
    final qr = Rect.fromLTWH(size.width - 36, 18, 26, 26);
    canvas.drawRect(qr, Paint()..color = ink);
    final white = Paint()
      ..color = paper
      ..strokeWidth = 2.2;
    canvas.save();
    canvas.clipRect(qr);
    for (var x = qr.left - qr.height; x < qr.right; x += 5) {
      canvas.drawLine(
        Offset(x, qr.bottom),
        Offset(x + qr.height, qr.top),
        white,
      );
    }
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTWH(qr.left - 1, qr.top - 1, qr.width + 2, qr.height + 2),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke,
    );
    // Header lines.
    final line = Paint()..color = const Color(0xFFDDE3EA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(14, 22, 70, 5),
        const Radius.circular(3),
      ),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(14, 32, 44, 4),
        const Radius.circular(2),
      ),
      line,
    );
    // Bubbles: 4 rows × 2 blocks × 4 options.
    final ringPaint = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const marks = [1, 3, 0, 2, 0, 2, 1, 3];
    for (var block = 0; block < 2; block++) {
      for (var row = 0; row < 4; row++) {
        for (var o = 0; o < 4; o++) {
          final center = Offset(20 + block * 66 + o * 14.0, 62 + row * 16.0);
          if (marks[block * 4 + row] == o) {
            canvas.drawCircle(center, 5, fill);
          } else {
            canvas.drawCircle(center, 5, ringPaint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SheetPainter old) => false;
}
