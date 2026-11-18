import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/export/save_file.dart';
import '../../../core/export/xlsx_writer.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../../grading/data/submissions_repository.dart';
import '../../grading/domain/exam_results.dart';
import '../../groups/data/groups_repository.dart';

/// Informes (mocks/Calificaciones e informes.png): group and period, the
/// group's numbers on a brand card, the grade table (students × exams) and
/// the export buttons. Grades come from grading (task 1.8) and export from
/// task 1.9: until then cells show "—".
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _groupId;

  bool _exporting = false;

  /// Header and rows of the gradebook (also what is exported).
  static List<List<Object?>> _rows(
    AppLocalizations l10n,
    List<Student> students,
    Gradebook book,
  ) => [
    [
      l10n.exportColNumber,
      l10n.exportColStudent,
      for (final r in book.exams) r.exam.title,
      l10n.reportsAverage,
    ],
    for (final st in students)
      () {
        final g = book.grades[st.id] ?? const <String, double>{};
        final avg = g.isEmpty
            ? null
            : (g.values.reduce((a, b) => a + b) / g.length * 10).round() / 10;
        return [
          st.listNumber,
          st.name,
          for (final r in book.exams) g[r.exam.id],
          avg,
        ];
      }(),
  ];

  Future<void> _export({
    required String groupName,
    required List<Student> students,
    required Gradebook book,
    required bool excel,
  }) async {
    final l10n = context.l10n;
    setState(() => _exporting = true);
    try {
      final rows = _rows(l10n, students, book);
      final name = safeFileName('${l10n.reportsTitle} $groupName');
      final bool saved;
      if (excel) {
        saved = await saveFileAs(
          fileName: '$name.xlsx',
          bytes: const XlsxWriter().write([
            XlsxSheet(name: l10n.exportSheetGrades, rows: rows),
          ]),
          mimeType: xlsxMime,
        );
      } else {
        final font = pw.Font.ttf(
          await rootBundle.load('assets/fonts/NotoSans-Variable.ttf'),
        );
        final doc = pw.Document(
          theme: pw.ThemeData.withFont(base: font, bold: font),
        );
        String cell(Object? v) => switch (v) {
          null => '—',
          final double d => ExamScoring.format(d),
          _ => '$v',
        };
        doc.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.letter.landscape,
            margin: const pw.EdgeInsets.all(32),
            build: (_) => [
              pw.Text(
                '${l10n.reportsTitle} · $groupName',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.TableHelper.fromTextArray(
                headers: [for (final h in rows.first) '$h'],
                data: [
                  for (final row in rows.skip(1))
                    [for (final c in row) cell(c)],
                ],
                headerStyle: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(width: 0.5),
              ),
            ],
          ),
        );
        saved = await saveFileAs(
          fileName: '$name.pdf',
          bytes: await doc.save(),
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

  /// Short column title: "Fracciones — unidad 3" → "FRACC.".
  static String _abbr(String title) {
    final word = title.trim().split(RegExp(r'\s+')).first;
    return (word.length > 5 ? '${word.substring(0, 5)}.' : word).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final groupsAsync = ref.watch(groupsListProvider(false));
    final groups = groupsAsync.value;
    final groupId = groups == null || groups.isEmpty
        ? null
        : (groups.any((g) => g.id == _groupId) ? _groupId : groups.first.id);
    final students = groupId == null
        ? null
        : ref.watch(groupStudentsProvider(groupId)).value;
    final exams = [
      for (final s in ref.watch(examListProvider).value ?? const [])
        if (s.exam.groupId == groupId) s,
    ];
    final bookAsync = groupId == null
        ? null
        : ref.watch(gradebookProvider(groupId));
    final book = bookAsync?.value;
    final prefs = ref.watch(preferencesProvider).value ?? const Preferences();
    final passPercent = prefs.gradeScale == 0
        ? 70.0
        : prefs.passMark / prefs.gradeScale * 100;
    final groupName =
        groups?.where((g) => g.id == groupId).firstOrNull?.name ?? '';
    final canExport =
        book != null &&
        book.exams.isNotEmpty &&
        students != null &&
        !_exporting;

    return Scaffold(
      bottomNavigationBar: groupId == null
          ? null
          : AppBottomActions(
              flex: const [10, 15],
              children: [
                AppButton.outline(
                  label: l10n.reportsExportPdf,
                  icon: AppIcons.download,
                  onPressed: canExport
                      ? () => _export(
                          groupName: groupName,
                          students: students,
                          book: book,
                          excel: false,
                        )
                      : null,
                ),
                AppButton(
                  label: l10n.reportsExportExcel,
                  icon: AppIcons.download,
                  onPressed: canExport
                      ? () => _export(
                          groupName: groupName,
                          students: students,
                          book: book,
                          excel: true,
                        )
                      : null,
                ),
              ],
            ),
      body: SafeArea(
        bottom: false,
        child: AppListBody(
          children: [
            AppPageHeader(
              title: l10n.reportsTitle,
              subtitle: Text(l10n.reportsSubtitle),
            ),
            if (groups == null && groupsAsync.hasError)
              LoadErrorView(
                groupsAsync.error!,
                onRetry: () => ref.invalidate(groupsListProvider(false)),
              )
            else if (bookAsync != null &&
                bookAsync.hasError &&
                !bookAsync.hasValue)
              LoadErrorView(
                bookAsync.error!,
                onRetry: () => ref.invalidate(gradebookProvider(groupId!)),
              )
            else if (groups == null)
              const AppLoadingView()
            else if (groupId == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s48),
                child: AppEmptyState(
                  icon: AppIcons.chart,
                  message: l10n.reportsNoGroups,
                ),
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Expanded(
                    child: AppSelectField<String>(
                      label: l10n.reportsGroup,
                      value: groupId,
                      items: [
                        for (final g in groups) AppSelectItem(g.id, g.name),
                      ],
                      onChanged: (v) => setState(() => _groupId = v),
                    ),
                  ),
                  Expanded(
                    // TODO(fase-1): school periods (task 1.9).
                    child: AppSelectField<int>(
                      label: l10n.reportsPeriod,
                      value: 0,
                      items: [AppSelectItem(0, l10n.reportsWholeYear)],
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.brand,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Row(
                    children: [
                      for (final (value, label, highlight) in [
                        (
                          book?.average == null
                              ? l10n.reportsNoGrade
                              : ExamScoring.format(book!.average!),
                          l10n.reportsAverage,
                          true,
                        ),
                        (
                          '${exams.length}',
                          l10n.groupStatExams(exams.length),
                          false,
                        ),
                        (
                          book == null || book.exams.isEmpty
                              ? l10n.reportsNoGrade
                              : '${book.below(passPercent)}',
                          l10n.reportsBelow(passPercent.round()),
                          false,
                        ),
                      ])
                        Expanded(
                          child: MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  value,
                                  style: t
                                      .numberOf(34)
                                      .copyWith(
                                        height: 1,
                                        color: highlight
                                            ? c.azulClaro
                                            : c.onBrand,
                                      ),
                                ),
                                Text(
                                  label,
                                  style: t.bodySmall.copyWith(
                                    color: c.onBrandMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              _GradeTable(
                columns: [
                  for (final r in book?.exams ?? const <ExamResults>[])
                    _abbr(r.exam.title),
                ],
                rows: [
                  for (final st in students ?? const <Student>[])
                    (
                      st.name,
                      [
                        for (final r in book?.exams ?? const <ExamResults>[])
                          switch (book!.grades[st.id]?[r.exam.id]) {
                            null => l10n.reportsNoGrade,
                            final g => ExamScoring.format(g),
                          },
                      ],
                    ),
                ],
              ),
              if (book == null || book.exams.isEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.reportsNoGradesYet,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Students × exams, scrolling sideways on phones (DESIGN.md §3 "Tabla").
class _GradeTable extends StatelessWidget {
  const _GradeTable({required this.rows, required this.columns});

  /// Student name and one grade per column (0–100, or "—").
  final List<(String, List<String>)> rows;
  final List<String> columns;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final head = t.caption.copyWith(
      color: c.textMuted,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.96,
    );
    const nameWidth = 150.0;
    const cellWidth = 72.0;

    Widget cell(Widget child, {double width = cellWidth, bool end = true}) =>
        SizedBox(
          width: width,
          child: Align(
            alignment: end
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: child,
          ),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.outlineSubtle, width: AppSizes.borderThin),
        boxShadow: AppShadows.card(c),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth:
                  MediaQuery.sizeOf(context).width - 2 * AppSpacing.gutter,
            ),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: Row(
                      children: [
                        cell(
                          Text(l10n.reportsStudent.toUpperCase(), style: head),
                          width: nameWidth,
                          end: false,
                        ),
                        for (final col in columns) cell(Text(col, style: head)),
                      ],
                    ),
                  ),
                  for (final (name, cells) in rows)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: c.outlineSubtle,
                            width: AppSizes.borderThin,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            cell(
                              Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodyMedium.copyWith(
                                  fontSize: 15,
                                  color: c.text,
                                ),
                              ),
                              width: nameWidth,
                              end: false,
                            ),
                            for (var i = 0; i < columns.length; i++)
                              cell(
                                Text(
                                  cells[i],
                                  style: t
                                      .numberOf(15)
                                      .copyWith(
                                        color: c.textMuted,
                                        fontWeight: FontWeight.w400,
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
          ),
        ),
      ),
    );
  }
}
