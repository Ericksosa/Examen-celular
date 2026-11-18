import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/groups_repository.dart';
import '../data/student_file_picker.dart';
import '../data/student_file_reader.dart';
import '../domain/student_import_parser.dart';

/// Imports students from .xlsx/.csv (docs/design/pantallas/Importar.dc.html):
/// pick a file, check the column mapping, preview the result and the
/// discarded rows, then save.
class StudentImportScreen extends ConsumerStatefulWidget {
  const StudentImportScreen({
    super.key,
    required this.groupId,
    this.pickFile = pickStudentFile,
  });

  final String groupId;

  /// Injected so tests can provide a file without the platform picker.
  final StudentFilePicker pickFile;

  /// Key of the preview list (tests look for list numbers inside it).
  static const previewKey = Key('importPreview');

  @override
  ConsumerState<StudentImportScreen> createState() =>
      _StudentImportScreenState();
}

class _StudentImportScreenState extends ConsumerState<StudentImportScreen> {
  static const _parser = StudentImportParser();
  static const _reader = StudentFileReader();

  String? _fileName;
  List<List<String>> _rows = const [];
  ColumnMapping? _mapping;
  List<String> _existingNames = const [];
  bool _readError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    ref.read(groupsRepositoryProvider).getStudents(widget.groupId).then((s) {
      if (mounted) setState(() => _existingNames = [for (final x in s) x.name]);
    });
  }

  Future<void> _pick() async {
    final file = await widget.pickFile();
    if (file == null || !mounted) return;
    List<List<String>> rows;
    try {
      rows = _reader.read(file.bytes, file.name);
    } on StudentFileException {
      setState(() {
        _fileName = file.name;
        _rows = const [];
        _mapping = null;
        _readError = true;
      });
      return;
    }
    setState(() {
      _fileName = file.name;
      _rows = rows;
      _mapping = rows.isEmpty ? null : _parser.guessMapping(rows);
      _readError = false;
    });
  }

  Future<void> _import(StudentImportResult result) async {
    setState(() => _saving = true);
    final names = [for (final s in result.students) s.name];
    await ref.read(groupsRepositoryProvider).addStudents(widget.groupId, names);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.importDone(names.length);
    context.pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final group = ref.watch(groupByIdProvider(widget.groupId)).value;
    final mapping = _mapping;
    final result = mapping == null
        ? null
        : _parser.parse(_rows, mapping, existingNames: _existingNames);
    final canImport = result != null && result.students.isNotEmpty;
    final reviewing = _fileName != null && !_readError;

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.importTitle,
        subtitle: _fileName == null || group == null
            ? group?.name
            : l10n.importSubtitle(_fileName!, group.name),
      ),
      bottomNavigationBar: AppFooterBar(
        flex: const [10, 12],
        children: [
          AppButton.outline(label: l10n.cancel, onPressed: () => context.pop()),
          AppButton(
            label: canImport
                ? l10n.importConfirm(result.students.length)
                : l10n.importStepSave,
            onPressed: canImport && !_saving ? () => _import(result) : null,
          ),
        ],
      ),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          AppDotSteps(
            caption: l10n.importStepCaption(
              reviewing ? 2 : 1,
              3,
              reviewing ? l10n.importStepReviewDesc : l10n.importStepFileDesc,
            ),
            current: reviewing ? 1 : 0,
            total: 3,
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_fileName == null) ...[
            Text(l10n.importIntro, style: t.body.copyWith(color: c.text)),
            const SizedBox(height: AppSpacing.s16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton.outline(
                label: l10n.importPickFile,
                icon: AppIcons.file,
                onPressed: _saving ? null : _pick,
              ),
            ),
          ],
          if (_readError) ...[
            AppBanner(tone: AppTone.danger, message: l10n.importReadError),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (_fileName != null && !_readError && _rows.isEmpty) ...[
            AppBanner(tone: AppTone.danger, message: l10n.importFileEmpty),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (mapping != null)
            _MappingForm(
              rows: _rows,
              mapping: mapping,
              onChanged: (m) => setState(() => _mapping = m),
            ),
          if (result != null && result.students.isEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            AppBanner(tone: AppTone.warning, message: l10n.importNothing),
          ],
          if (result != null &&
              (result.students.isNotEmpty || result.discarded.isNotEmpty)) ...[
            const SizedBox(height: AppSpacing.s16),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                StatusChip(
                  label: l10n.importReady(result.students.length),
                  tone: AppTone.success,
                ),
                if (result.discarded.isNotEmpty)
                  StatusChip(
                    label: l10n.importDiscardedShort(result.discarded.length),
                    tone: AppTone.warning,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            _PreviewTable(
              key: StudentImportScreen.previewKey,
              students: result.students,
              discarded: result.discarded,
              firstNumber: _existingNames.length + 1,
            ),
          ],
          if (reviewing) ...[
            const SizedBox(height: AppSpacing.s8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton.text(
                label: l10n.importChangeFile,
                icon: AppIcons.file,
                onPressed: _saving ? null : _pick,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MappingForm extends StatefulWidget {
  const _MappingForm({
    required this.rows,
    required this.mapping,
    required this.onChanged,
  });

  final List<List<String>> rows;
  final ColumnMapping mapping;
  final ValueChanged<ColumnMapping> onChanged;

  @override
  State<_MappingForm> createState() => _MappingFormState();
}

class _MappingFormState extends State<_MappingForm> {
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = widget.rows;
    final mapping = widget.mapping;
    final onChanged = widget.onChanged;
    final width = rows.fold(0, (w, r) => r.length > w ? r.length : w);
    final columns = [
      for (var c = 0; c < width; c++)
        AppSelectItem<int?>(c, l10n.importColumnOnly(columnLetter(c))),
    ];
    final detailed = [
      for (var c = 0; c < width; c++)
        AppSelectItem<int?>(
          c,
          l10n.importColumnLabel(columnLetter(c), _sample(c)),
        ),
    ];
    final none = AppSelectItem<int?>(null, l10n.importNoColumn);
    final surname = mapping.nameColumns.length > 1
        ? mapping.nameColumns[1]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: AppSelectField<int?>(
                label: l10n.importNumberColumnShort,
                value: mapping.listNumberColumn,
                items: [none, ...columns],
                onChanged: (c) =>
                    onChanged(mapping.copyWith(listNumberColumn: () => c)),
              ),
            ),
            Expanded(
              child: AppSelectField<int?>(
                label: l10n.importNameColumnShort,
                value: mapping.nameColumns.first,
                items: columns,
                onChanged: (c) {
                  if (c != null) {
                    onChanged(mapping.copyWith(nameColumns: [c, ?surname]));
                  }
                },
              ),
            ),
          ],
        ),
        if (!_more)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppTextLink(
              label: l10n.importMoreOptions,
              onPressed: () => setState(() => _more = true),
            ),
          )
        else ...[
          const SizedBox(height: AppSpacing.s8),
          AppCheckbox(
            value: mapping.hasHeader,
            label: l10n.importHasHeader,
            onChanged: (v) => onChanged(mapping.copyWith(hasHeader: v)),
          ),
          const SizedBox(height: AppSpacing.s8),
          AppSelectField<int?>(
            label: l10n.importSurnameColumn,
            value: surname,
            items: [none, ...detailed],
            onChanged: (c) => onChanged(
              mapping.copyWith(nameColumns: [mapping.nameColumns.first, ?c]),
            ),
          ),
        ],
      ],
    );
  }

  /// The header (if any) or the first non-blank value, to recognize a column.
  String _sample(int c) {
    for (final row in widget.rows.take(20)) {
      if (c < row.length && row[c].trim().isNotEmpty) {
        final v = row[c].trim();
        return v.length > 30 ? '${v.substring(0, 30)}…' : v;
      }
    }
    return '';
  }
}

/// Preview table (mocks/Importar estudiantes · vista previa.png): N.º,
/// name and a check for each student; the discarded rows at the end in the
/// warning colors with the reason.
class _PreviewTable extends StatelessWidget {
  const _PreviewTable({
    super.key,
    required this.students,
    required this.discarded,
    required this.firstNumber,
  });

  final List<ImportedStudent> students;
  final List<DiscardedRow> discarded;
  final int firstNumber;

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

    Widget row({
      required String number,
      required String name,
      required bool ok,
    }) {
      final fg = ok ? c.text : c.onWarningContainer;
      return MergeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: ok ? c.surface : c.warningContainer,
            border: Border(
              top: BorderSide(
                color: c.outlineSubtle,
                width: AppSizes.borderThin,
              ),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                child: Text(
                  number,
                  style: t.bodyMedium.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  name,
                  style: t.bodyMedium.copyWith(
                    fontSize: 15,
                    fontWeight: ok ? FontWeight.w400 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              SizedBox(
                width: 64,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppIcon(
                    ok ? AppIcons.check : AppIcons.warning,
                    size: 18,
                    color: ok ? c.success : c.warning,
                    semanticLabel: ok
                        ? l10n.importStatusOk
                        : l10n.importStatusDiscarded,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.outlineSubtle, width: AppSizes.borderThin),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 54,
                    child: Text(
                      l10n.importColNumber.toUpperCase(),
                      style: head,
                    ),
                  ),
                  Expanded(
                    child: Text(l10n.importColName.toUpperCase(), style: head),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      l10n.importColStatus.toUpperCase(),
                      style: head,
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < students.length; i++)
              row(
                number: '${firstNumber + i}',
                name: students[i].name,
                ok: true,
              ),
            for (final d in discarded)
              row(
                number: d.reason == DiscardReason.duplicate
                    ? '${d.sourceRow}'
                    : '—',
                name: switch (d.reason) {
                  DiscardReason.empty => l10n.importRowEmpty(d.sourceRow),
                  DiscardReason.missingName => l10n.importRowNoName(
                    d.sourceRow,
                  ),
                  DiscardReason.duplicate => l10n.importRowDuplicate(d.text),
                },
                ok: false,
              ),
          ],
        ),
      ),
    );
  }
}

/// Spreadsheet column letter: 0 → A, 25 → Z, 26 → AA.
String columnLetter(int index) {
  var n = index + 1;
  final buf = StringBuffer();
  while (n > 0) {
    final r = (n - 1) % 26;
    buf.write(String.fromCharCode(65 + r));
    n = (n - 1) ~/ 26;
  }
  return buf.toString().split('').reversed.join();
}
