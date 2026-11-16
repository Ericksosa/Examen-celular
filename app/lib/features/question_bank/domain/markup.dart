/// Lightweight markup for question text: `**bold**`, `*italic*`, and `\` to
/// escape a literal `*` or `\`. Stored as plain text, so it syncs, searches
/// and prints (PDF, task 1.6) without an editor format.
library;

class MarkupSpan {
  const MarkupSpan(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;

  @override
  bool operator ==(Object other) =>
      other is MarkupSpan &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic;

  @override
  int get hashCode => Object.hash(text, bold, italic);

  @override
  String toString() =>
      'MarkupSpan(${[if (bold) 'b', if (italic) 'i'].join()}"$text")';
}

abstract final class Markup {
  /// Splits [source] into styled runs. Unclosed markers are kept as text.
  static List<MarkupSpan> parse(String source) {
    // Pass 1: tokens. Markers are only real if they are closed later.
    final tokens = <_Token>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) {
        tokens.add(_Token.text(buf.toString()));
        buf.clear();
      }
    }

    for (var i = 0; i < source.length; i++) {
      final ch = source[i];
      if (ch == r'\' && i + 1 < source.length) {
        final next = source[i + 1];
        if (next == '*' || next == r'\') {
          buf.write(next);
          i++;
          continue;
        }
      }
      if (ch == '*') {
        flush();
        if (i + 1 < source.length && source[i + 1] == '*') {
          tokens.add(const _Token.marker('**'));
          i++;
        } else {
          tokens.add(const _Token.marker('*'));
        }
        continue;
      }
      buf.write(ch);
    }
    flush();

    // Pass 2: pair markers left to right; unpaired ones become text.
    final paired = List<bool>.filled(tokens.length, false);
    for (final kind in ['**', '*']) {
      int? open;
      for (var i = 0; i < tokens.length; i++) {
        if (tokens[i].marker != kind || paired[i]) continue;
        if (open == null) {
          open = i;
        } else {
          paired[open] = true;
          paired[i] = true;
          open = null;
        }
      }
    }

    final spans = <MarkupSpan>[];
    var bold = false;
    var italic = false;
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (t.marker != null && paired[i]) {
        if (t.marker == '**') {
          bold = !bold;
        } else {
          italic = !italic;
        }
        continue;
      }
      final text = t.marker ?? t.text!;
      if (spans.isNotEmpty &&
          spans.last.bold == bold &&
          spans.last.italic == italic) {
        final last = spans.removeLast();
        spans.add(MarkupSpan(last.text + text, bold: bold, italic: italic));
      } else {
        spans.add(MarkupSpan(text, bold: bold, italic: italic));
      }
    }
    return spans;
  }

  /// Text without markers (search, list previews, accessibility).
  static String plain(String source) => parse(source).map((s) => s.text).join();

  /// Wraps the [start]..[end] range of [source] with [marker] (`**` or `*`).
  /// Returns the new text and the selection to restore (inside the markers).
  static ({String text, int start, int end}) wrap(
    String source,
    int start,
    int end,
    String marker,
  ) {
    final s = start.clamp(0, source.length);
    final e = end.clamp(s, source.length);
    final text =
        source.substring(0, s) +
        marker +
        source.substring(s, e) +
        marker +
        source.substring(e);
    return (text: text, start: s + marker.length, end: e + marker.length);
  }

  /// Common symbols offered in the editor's palette.
  static const List<String> symbols = [
    '×', '÷', '±', '≠', '≈', '≤', '≥', '√', '∛', 'π', '∞', '°', //
    '²', '³', 'ⁿ', '½', '⅓', '¼', '¾', '%', '∠', '△', '⊥', '∥', //
    '∈', '∉', '⊂', '∪', '∩', '∅', '→', '⇒', '⇔', 'α', 'β', 'Δ', //
  ];
}

class _Token {
  const _Token.text(String this.text) : marker = null;
  const _Token.marker(String this.marker) : text = null;

  final String? text;
  final String? marker;
}
