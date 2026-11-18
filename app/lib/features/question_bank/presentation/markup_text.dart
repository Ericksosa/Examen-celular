import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../domain/markup.dart';

/// Renders markup text (`**bold**`, `*italic*`).
class MarkupText extends StatelessWidget {
  const MarkupText(this.source, {super.key, this.style, this.maxLines});

  final String source;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final s in Markup.parse(source))
          TextSpan(
            text: s.text,
            style: TextStyle(
              fontWeight: s.bold ? FontWeight.bold : null,
              fontStyle: s.italic ? FontStyle.italic : null,
            ),
          ),
      ],
    ),
    style: style,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    semanticsLabel: Markup.plain(source),
  );
}

/// Text field with bold/italic buttons and a symbol palette.
class MarkupField extends StatefulWidget {
  const MarkupField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.onChanged,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  @override
  State<MarkupField> createState() => _MarkupFieldState();
}

class _MarkupFieldState extends State<MarkupField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  TextSelection get _selection {
    final sel = widget.controller.selection;
    final len = widget.controller.text.length;
    return sel.isValid ? sel : TextSelection.collapsed(offset: len);
  }

  void _wrap(String marker) {
    final sel = _selection;
    final r = Markup.wrap(widget.controller.text, sel.start, sel.end, marker);
    _set(r.text, TextSelection(baseOffset: r.start, extentOffset: r.end));
  }

  void _insert(String symbol) {
    final sel = _selection;
    final text = widget.controller.text;
    final updated = text.replaceRange(sel.start, sel.end, symbol);
    _set(updated, TextSelection.collapsed(offset: sel.start + symbol.length));
  }

  void _set(String text, TextSelection selection) {
    widget.controller.value = TextEditingValue(
      text: text,
      selection: selection,
    );
    widget.onChanged?.call(text);
    _focus.requestFocus();
  }

  Future<void> _pickSymbol() async {
    final symbol = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Wrap(
            spacing: AppSpacing.s4,
            runSpacing: AppSpacing.s4,
            children: [
              for (final s in Markup.symbols)
                SizedBox(
                  width: AppSizes.minTouch,
                  height: AppSizes.minTouch,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => Navigator.of(context).pop(s),
                    child: Text(s, style: context.type.examOption),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (symbol != null) _insert(symbol);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.label != null) AppFieldLabel(widget.label!),
              TextField(
                key: widget.fieldKey,
                controller: widget.controller,
                focusNode: _focus,
                minLines: widget.minLines,
                maxLines: widget.maxLines,
                textCapitalization: TextCapitalization.sentences,
                onChanged: widget.onChanged,
                style: context.type.body.copyWith(color: c.text),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintMaxLines: 2,
                  constraints: const BoxConstraints(minHeight: AppSizes.field),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: l10n.markupBold,
              icon: const Icon(Icons.format_bold_rounded),
              onPressed: () => _wrap('**'),
            ),
            IconButton(
              tooltip: l10n.markupItalic,
              icon: const Icon(Icons.format_italic_rounded),
              onPressed: () => _wrap('*'),
            ),
            IconButton(
              tooltip: l10n.markupSymbols,
              icon: const Icon(Icons.functions_rounded),
              onPressed: _pickSymbol,
            ),
          ],
        ),
      ],
    );
  }
}
