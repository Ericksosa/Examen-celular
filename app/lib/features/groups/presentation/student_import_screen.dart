import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../data/groups_repository.dart';
import '../data/student_file_picker.dart';
import '../data/student_file_reader.dart';
import '../domain/student_import_parser.dart';

/// Imports students from .xlsx/.csv: pick a file, check the column mapping,
/// preview the result and the discarded rows, then save.
class StudentImportScreen extends ConsumerStatefulWidget {
  const StudentImportScreen({
    super.key,
    required this.groupId,
    this.pickFile = pickStudentFile,
  });

  final String groupId;

  /// Injected so tests can provide a file without the platform picker.
  final StudentFilePicker pickFile;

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
    final mapping = _mapping;
    final result = mapping == null
        ? null
        : _parser.parse(_rows, mapping, existingNames: _existingNames);
    final canImport = result != null && result.students.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      bottomNavigationBar: canImport
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _saving ? null : () => _import(result),
                  child: Text(l10n.importConfirm(result.students.length)),
                ),
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                if (_fileName == null) ...[
                  Text(l10n.importIntro),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _pick,
                      icon: const Icon(Icons.folder_open_outlined),
                      label: Text(
                        _fileName == null
                            ? l10n.importPickFile
                            : l10n.importChangeFile,
                      ),
                    ),
                    if (_fileName != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _fileName!,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if (_readError) _Message(l10n.importReadError, error: true),
                if (_fileName != null && !_readError && _rows.isEmpty)
                  _Message(l10n.importFileEmpty, error: true),
                if (mapping != null) ...[
                  const SizedBox(height: 8),
                  _MappingForm(
                    rows: _rows,
                    mapping: mapping,
                    onChanged: (m) => setState(() => _mapping = m),
                  ),
                ],
                if (result != null && result.students.isEmpty)
                  _Message(l10n.importNothing, error: true),
              ],
            ),
          ),
          if (result != null && result.discarded.isNotEmpty)
            SliverToBoxAdapter(child: _DiscardedReport(result.discarded)),
          if (canImport) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.importPreviewTitle(result.students.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            SliverList.builder(
              itemCount: result.students.length,
              itemBuilder: (context, i) => ListTile(
                dense: true,
                leading: Text(
                  '${_existingNames.length + i + 1}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                title: Text(result.students[i].name),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MappingForm extends StatelessWidget {
  const _MappingForm({
    required this.rows,
    required this.mapping,
    required this.onChanged,
  });

  final List<List<String>> rows;
  final ColumnMapping mapping;
  final ValueChanged<ColumnMapping> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = rows.fold(0, (w, r) => r.length > w ? r.length : w);
    final columns = [
      for (var c = 0; c < width; c++)
        DropdownMenuItem<int?>(
          value: c,
          child: Text(
            l10n.importColumnLabel(columnLetter(c), _sample(c)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
    final none = DropdownMenuItem<int?>(child: Text(l10n.importNoColumn));
    final surname = mapping.nameColumns.length > 1
        ? mapping.nameColumns[1]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: mapping.hasHeader,
          title: Text(l10n.importHasHeader),
          onChanged: (v) => onChanged(mapping.copyWith(hasHeader: v)),
        ),
        _Dropdown(
          label: l10n.importNameColumn,
          value: mapping.nameColumns.first,
          items: columns,
          onChanged: (c) =>
              onChanged(mapping.copyWith(nameColumns: [c!, ?surname])),
        ),
        const SizedBox(height: 12),
        _Dropdown(
          label: l10n.importSurnameColumn,
          value: surname,
          items: [none, ...columns],
          onChanged: (c) => onChanged(
            mapping.copyWith(nameColumns: [mapping.nameColumns.first, ?c]),
          ),
        ),
        const SizedBox(height: 12),
        _Dropdown(
          label: l10n.importNumberColumn,
          value: mapping.listNumberColumn,
          items: [none, ...columns],
          onChanged: (c) =>
              onChanged(mapping.copyWith(listNumberColumn: () => c)),
        ),
      ],
    );
  }

  /// The header (if any) or the first non-blank value, to recognize a column.
  String _sample(int c) {
    for (final row in rows.take(20)) {
      if (c < row.length && row[c].trim().isNotEmpty) {
        final v = row[c].trim();
        return v.length > 30 ? '${v.substring(0, 30)}…' : v;
      }
    }
    return '';
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final List<DropdownMenuItem<int?>> items;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<int?>(
        isExpanded: true,
        value: value,
        items: items,
        onChanged: onChanged,
      ),
    ),
  );
}

class _DiscardedReport extends StatelessWidget {
  const _DiscardedReport(this.discarded);

  final List<DiscardedRow> discarded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String reason(DiscardReason r) => switch (r) {
      DiscardReason.empty => l10n.importDiscardEmpty,
      DiscardReason.missingName => l10n.importDiscardMissingName,
      DiscardReason.duplicate => l10n.importDiscardDuplicate,
    };
    return ExpansionTile(
      leading: Icon(
        Icons.warning_amber_rounded,
        color: Theme.of(context).colorScheme.tertiary,
      ),
      title: Text(l10n.importDiscardedTitle(discarded.length)),
      children: [
        for (final d in discarded)
          ListTile(
            dense: true,
            title: Text(
              '${l10n.importRowLabel(d.sourceRow)} · ${reason(d.reason)}',
            ),
            subtitle: d.text.isEmpty ? null : Text(d.text),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(
      text,
      style: TextStyle(
        color: error ? Theme.of(context).colorScheme.error : null,
      ),
    ),
  );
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
