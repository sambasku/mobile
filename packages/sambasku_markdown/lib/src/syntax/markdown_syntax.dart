import 'package:flutter/widgets.dart';

import 'https_url.dart' as https_url;

/// Helper sisip/bungkus sintaks Markdown pada [TextEditingController.selection].
class MarkdownSyntax {
  MarkdownSyntax._();

  static final RegExp _headingPrefix = RegExp(r'^#{1,6}\s+');
  static final RegExp _bulletPrefix = RegExp(r'^[-*+]\s+');
  static final RegExp _orderedPrefix = RegExp(r'^\d+\.\s+');
  static final RegExp _quotePrefix = RegExp(r'^>\s?');
  static final RegExp _unicodeBulletLine = RegExp(
    r'^([ \t]*)([•●◦▪‣∙])(?:[\u200B-\u200D\u2060\uFEFF\s]+)(.+)$',
  );
  static final RegExp _tightMdBulletLine = RegExp(
    r'^([ \t]*)([-*+])([^\s].*)$',
  );
  static final RegExp _parenOrderedLine = RegExp(
    r'^([ \t]*)(\d+|[A-Za-z])[)\-]\s+(.+)$',
  );

  /// Bungkus seleksi dengan [left] dan [right]. Bila tidak ada seleksi,
  /// sisip pasangan dan letakkan kursor di tengah.
  static void wrap(
    TextEditingController controller, {
    required String left,
    required String right,
  }) {
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.start.clamp(0, text.length);
    final end = selection.end.clamp(0, text.length);
    final selected = text.substring(start, end);

    if (selected.isEmpty) {
      final inserted = '$left$right';
      final newText = text.replaceRange(start, end, inserted);
      final cursor = start + left.length;
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: cursor),
      );
      return;
    }

    final wrapped = '$left$selected$right';
    final newText = text.replaceRange(start, end, wrapped);
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: start,
        extentOffset: start + wrapped.length,
      ),
    );
  }

  /// Sisip teks di posisi kursor (atau ganti seleksi).
  static void insert(TextEditingController controller, String snippet) {
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid
        ? selection.start.clamp(0, text.length)
        : text.length;
    final end = selection.isValid
        ? selection.end.clamp(0, text.length)
        : text.length;
    final newText = text.replaceRange(start, end, snippet);
    final cursor = start + snippet.length;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  /// Awal baris yang berisi [offset] (aman untuk offset 0).
  static int _lineStart(String text, int offset) {
    if (offset <= 0) return 0;
    final i = text.lastIndexOf('\n', offset - 1);
    return i < 0 ? 0 : i + 1;
  }

  /// Akhir baris (indeks setelah karakter terakhir baris, sebelum `\n` atau EOF).
  static int _lineEnd(String text, int offset) {
    if (offset >= text.length) return text.length;
    final i = text.indexOf('\n', offset);
    return i < 0 ? text.length : i;
  }

  /// Rentang baris yang disentuh seleksi (atau baris kursor).
  static (int start, int end) _affectedLineRange(
    String text,
    TextSelection selection,
  ) {
    final rawStart = selection.isValid
        ? selection.start.clamp(0, text.length)
        : text.length;
    final rawEnd = selection.isValid
        ? selection.end.clamp(0, text.length)
        : text.length;
    final a = rawStart <= rawEnd ? rawStart : rawEnd;
    final b = rawStart <= rawEnd ? rawEnd : rawStart;
    final endProbe = b > a && b > 0 && text[b - 1] == '\n' ? b - 1 : b;
    return (_lineStart(text, a), _lineEnd(text, endProbe));
  }

  /// Ubah tiap baris di rentang seleksi lewat [mapLine] (index 0-based).
  static void _mapAffectedLines(
    TextEditingController controller,
    String Function(int index, String line) mapLine,
  ) {
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    final (rangeStart, rangeEnd) = _affectedLineRange(text, selection);
    final block = text.substring(rangeStart, rangeEnd);
    final lines = block.split('\n');
    final mapped = <String>[];
    for (var i = 0; i < lines.length; i++) {
      mapped.add(mapLine(i, lines[i]));
    }
    final replacement = mapped.join('\n');
    final newText = text.replaceRange(rangeStart, rangeEnd, replacement);
    final cursor = rangeStart + replacement.length;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  static String _stripLinePrefixes(String line) {
    var out = line;
    out = out.replaceFirst(_headingPrefix, '');
    out = out.replaceFirst(_bulletPrefix, '');
    out = out.replaceFirst(_orderedPrefix, '');
    return out;
  }

  /// Set heading level 1-3 di tiap baris seleksi (strip prefix heading/list dulu).
  static void setHeadingLine(
    TextEditingController controller, {
    required int level,
  }) {
    final clamped = level.clamp(1, 3);
    final prefix = '${'#' * clamped} ';
    _mapAffectedLines(controller, (_, line) {
      final body = _stripLinePrefixes(line);
      return '$prefix$body';
    });
  }

  /// Set daftar bullet (`- `) atau bernomor (`1. `) di tiap baris seleksi.
  static void setListLines(
    TextEditingController controller, {
    required bool ordered,
  }) {
    var orderedIndex = 1;
    _mapAffectedLines(controller, (_, line) {
      if (line.trim().isEmpty) return '';
      final body = _stripLinePrefixes(line);
      if (ordered) {
        final out = '$orderedIndex. $body';
        orderedIndex += 1;
        return out;
      }
      return '- $body';
    });
  }

  /// Toggle `> ` di awal tiap baris seleksi (sudah quote -> cabut).
  static void setBlockquoteLines(TextEditingController controller) {
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid
        ? selection.start.clamp(0, text.length)
        : text.length;
    final end = selection.isValid
        ? selection.end.clamp(0, text.length)
        : text.length;
    final lineStart = _lineStart(text, start);
    final lineEnd = _lineEnd(text, end > start ? end : start);
    final block = text.substring(lineStart, lineEnd);
    final lines = block.split('\n');
    final allQuoted =
        lines.isNotEmpty && lines.every((l) => _quotePrefix.hasMatch(l));
    _mapAffectedLines(controller, (_, line) {
      if (allQuoted) {
        return line.replaceFirst(_quotePrefix, '');
      }
      if (_quotePrefix.hasMatch(line)) return line;
      return '> $line';
    });
  }

  /// Seleksi berisi newline -> fenced code; selain itu bungkus inline `` ` ``.
  static void wrapOrFenceCode(TextEditingController controller) {
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid
        ? selection.start.clamp(0, text.length)
        : text.length;
    final end = selection.isValid
        ? selection.end.clamp(0, text.length)
        : text.length;
    final selected = text.substring(start, end);
    if (selected.contains('\n')) {
      final fenced = '```\n$selected\n```';
      final newText = text.replaceRange(start, end, fenced);
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start,
          extentOffset: start + fenced.length,
        ),
      );
      return;
    }
    wrap(controller, left: '`', right: '`');
  }

  /// Sisip skeleton tabel Markdown (header + separator + [bodyRows] baris kosong).
  static void insertTable(
    TextEditingController controller, {
    required List<String> headers,
    int bodyRows = 2,
  }) {
    assert(headers.isNotEmpty);
    final cols = headers.length;
    final header = '| ${headers.join(' | ')} |';
    final sep = '| ${List.filled(cols, '---').join(' | ')} |';
    final emptyCell = List.filled(cols, ' ').join(' | ');
    final body = List.generate(bodyRows, (_) => '| $emptyCell |').join('\n');
    final snippet = '\n$header\n$sep\n$body\n';
    insert(controller, snippet);
  }

  /// Serialize grid (baris 0 = header) ke GFM table.
  static String serializeTable(List<List<String>> rows) {
    assert(rows.isNotEmpty && rows.first.isNotEmpty);
    final cols = rows.first.length;
    String cell(String raw) =>
        raw.replaceAll('|', '\\|').replaceAll('\n', ' ').trim();
    String line(List<String> cells) {
      final padded = [
        for (var i = 0; i < cols; i++) cell(i < cells.length ? cells[i] : ''),
      ];
      return '| ${padded.join(' | ')} |';
    }

    final header = line(rows.first);
    final sep = '| ${List.filled(cols, '---').join(' | ')} |';
    final body = rows.length <= 1
        ? line(List.filled(cols, ''))
        : rows.skip(1).map(line).join('\n');
    return '$header\n$sep\n$body';
  }

  static bool _isTableLine(String line) {
    final t = line.trim();
    return t.startsWith('|') && t.contains('|', 1);
  }

  static bool _isTableSep(String line) {
    final t = line.trim();
    if (!t.startsWith('|')) return false;
    final inner = t.substring(1, t.endsWith('|') ? t.length - 1 : t.length);
    final parts = inner.split('|').map((e) => e.trim()).toList();
    if (parts.isEmpty) return false;
    return parts.every((p) => RegExp(r'^:?-+:?$').hasMatch(p));
  }

  static List<String> _tableCells(String line) {
    var t = line.trim();
    if (t.startsWith('|')) t = t.substring(1);
    if (t.endsWith('|')) t = t.substring(0, t.length - 1);
    return t.split('|').map((e) => e.trim()).toList();
  }

  static ({int start, int end, List<List<String>> rows})? _tableAtLines(
    List<String> lines,
    int startLine,
    int endLine,
  ) {
    if (startLine < 0 || endLine >= lines.length || startLine > endLine) {
      return null;
    }
    if (!_isTableLine(lines[startLine])) return null;
    final block = lines.sublist(startLine, endLine + 1);
    if (block.length < 2 || !_isTableSep(block[1])) return null;
    final header = _tableCells(block[0]);
    if (header.isEmpty) return null;
    final body = <List<String>>[
      for (var i = 2; i < block.length; i++)
        if (_isTableLine(block[i]) && !_isTableSep(block[i]))
          _tableCells(block[i]),
    ];
    final rows = [
      header,
      ...body.map((r) {
        if (r.length == header.length) return r;
        return [
          for (var c = 0; c < header.length; c++) c < r.length ? r[c] : '',
        ];
      }),
    ];
    var start = 0;
    for (var i = 0; i < startLine; i++) {
      start += lines[i].length + 1;
    }
    var end = start;
    for (var i = startLine; i <= endLine; i++) {
      end += lines[i].length;
      if (i < endLine) end += 1;
    }
    return (start: start, end: end, rows: rows);
  }

  /// Parse GFM table di sekitar caret/seleksi; null bila tidak ketemu.
  static ({int start, int end, List<List<String>> rows})? findTableAround(
    String text,
    int offset,
  ) {
    final lines = text.split('\n');
    if (lines.isEmpty) return null;
    var pos = 0;
    var lineIndex = 0;
    for (var i = 0; i < lines.length; i++) {
      final end = pos + lines[i].length;
      if (offset <= end || i == lines.length - 1) {
        lineIndex = i;
        break;
      }
      pos = end + 1;
    }

    var startLine = lineIndex;
    while (startLine > 0 && _isTableLine(lines[startLine - 1])) {
      startLine--;
    }
    var endLine = lineIndex;
    while (endLine + 1 < lines.length && _isTableLine(lines[endLine + 1])) {
      endLine++;
    }
    return _tableAtLines(lines, startLine, endLine);
  }

  /// Tabel di caret, atau tabel terdekat di dokumen.
  static ({int start, int end, List<List<String>> rows})? findNearestTable(
    String text,
    int offset,
  ) {
    final around = findTableAround(text, offset);
    if (around != null) return around;

    final lines = text.split('\n');
    if (lines.isEmpty) return null;
    ({int start, int end, List<List<String>> rows})? best;
    var bestDist = 1 << 30;
    var i = 0;
    while (i < lines.length) {
      if (!_isTableLine(lines[i])) {
        i++;
        continue;
      }
      var end = i;
      while (end + 1 < lines.length && _isTableLine(lines[end + 1])) {
        end++;
      }
      final block = _tableAtLines(lines, i, end);
      if (block != null) {
        final dist = offset < block.start
            ? block.start - offset
            : (offset > block.end ? offset - block.end : 0);
        if (dist < bestDist) {
          bestDist = dist;
          best = block;
        }
      }
      i = end + 1;
    }
    return best;
  }

  /// Ganti / sisip tabel di [controller] dari grid visual.
  static void applyTable(
    TextEditingController controller, {
    required List<List<String>> rows,
    int? aroundOffset,
    int? replaceStart,
    int? replaceEnd,
  }) {
    final md = serializeTable(rows);
    final text = controller.text;
    final offset =
        aroundOffset ??
        (controller.selection.isValid
            ? controller.selection.baseOffset
            : text.length);
    final start = replaceStart;
    final end = replaceEnd;
    if (start != null && end != null) {
      final next = text.replaceRange(start, end, md);
      controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: start + md.length),
      );
      return;
    }
    final found = findNearestTable(text, offset.clamp(0, text.length));
    if (found != null) {
      final next = text.replaceRange(found.start, found.end, md);
      controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: found.start + md.length),
      );
      return;
    }
    insert(controller, '\n$md\n');
  }

  /// Sisip garis horizontal Markdown.
  static void insertHorizontalRule(TextEditingController controller) {
    insert(controller, '\n---\n');
  }

  /// Delegasi ke [https_url.normalizeHttpsUrl].
  static String? normalizeHttpsUrl(String raw) =>
      https_url.normalizeHttpsUrl(raw);

  /// Delegasi ke [https_url.isHttpsUrl].
  static bool isHttpsUrl(String raw) => https_url.isHttpsUrl(raw);

  static final RegExp _imageOpenRe = RegExp(r'!\[([^\]]*)\]\(');
  static final RegExp _linkOpenRe = RegExp(r'\[([^\]]+)\]\(');

  /// Sisip tautan `[label](url)`. Seleksi yang ada diganti.
  static void insertLink(
    TextEditingController controller, {
    required String label,
    required String url,
  }) {
    final href = normalizeHttpsUrl(url) ?? url.trim();
    final cleaned = label.trim().replaceAll(RegExp(r'[\[\]]'), '');
    final text = cleaned.isEmpty ? href : cleaned;
    insert(controller, '[$text]($href)');
  }

  /// Sisip gambar Markdown `![alt](url)`.
  static void insertImage(
    TextEditingController controller, {
    required String url,
    required String alt,
  }) {
    final safeAlt = alt.trim().isEmpty ? 'img' : alt.trim();
    insert(controller, '\n![$safeAlt]($url)\n');
  }

  /// Gambar `![alt](url)` yang mengandung [offset]; null bila tidak ada.
  static ({int start, int end, String alt, String url})? findImageAround(
    String text,
    int offset,
  ) {
    final o = offset.clamp(0, text.length);
    for (final m in _imageOpenRe.allMatches(text)) {
      final close = _findClosingParen(text, m.end - 1);
      if (close == null) continue;
      final end = close + 1;
      if (o >= m.start && o <= end) {
        return (
          start: m.start,
          end: end,
          alt: m.group(1) ?? '',
          url: text.substring(m.end, close).trim(),
        );
      }
    }
    return null;
  }

  /// Tautan `[label](url)` (bukan gambar) yang mengandung [offset].
  static ({int start, int end, String label, String url})? findLinkAround(
    String text,
    int offset,
  ) {
    final o = offset.clamp(0, text.length);
    for (final m in _linkOpenRe.allMatches(text)) {
      if (m.start > 0 && text[m.start - 1] == '!') continue;
      final close = _findClosingParen(text, m.end - 1);
      if (close == null) continue;
      final end = close + 1;
      if (o >= m.start && o <= end) {
        return (
          start: m.start,
          end: end,
          label: m.group(1) ?? '',
          url: text.substring(m.end, close).trim(),
        );
      }
    }
    return null;
  }

  /// Cari penutup `)` dari token Markdown `(url)` dengan dukungan nested `()`.
  static int? _findClosingParen(String text, int openParenIndex) {
    if (openParenIndex < 0 || openParenIndex >= text.length) return null;
    if (text[openParenIndex] != '(') return null;
    var depth = 1;
    var escaped = false;
    for (var i = openParenIndex + 1; i < text.length; i++) {
      final ch = text[i];
      if (escaped) {
        escaped = false;
        continue;
      }
      if (ch == '\\') {
        escaped = true;
        continue;
      }
      if (ch == '(') {
        depth += 1;
        continue;
      }
      if (ch == ')') {
        depth -= 1;
        if (depth == 0) return i;
      }
    }
    return null;
  }

  /// Ganti rentang teks; caret di akhir pengganti.
  static void replaceSpan(
    TextEditingController controller, {
    required int start,
    required int end,
    required String replacement,
  }) {
    final text = controller.text;
    final s = start.clamp(0, text.length);
    final e = end.clamp(0, text.length);
    final next = text.replaceRange(s, e, replacement);
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: s + replacement.length),
    );
  }

  /// Hapus rentang teks; caret di [start].
  static void removeSpan(
    TextEditingController controller, {
    required int start,
    required int end,
  }) {
    replaceSpan(controller, start: start, end: end, replacement: '');
  }

  static String formatLink({required String label, required String url}) {
    final href = url.trim();
    final cleaned = label.trim().replaceAll(RegExp(r'[\[\]]'), '');
    final text = cleaned.isEmpty ? href : cleaned;
    return '[$text]($href)';
  }

  static String formatImage({required String alt, required String url}) {
    final safeAlt = alt.trim().isEmpty ? 'img' : alt.trim();
    return '![$safeAlt]($url)';
  }

  static final RegExp _thematicBreakLine = RegExp(
    r'^(-{3,}|\*{3,}|_{3,})$',
  );

  /// Garis horizontal GFM (`---`, `***`, `___`) - jangan diubah jadi bullet.
  static bool _isThematicBreakLine(String line) =>
      _thematicBreakLine.hasMatch(line.trim());

  /// Emphasis `*teks*` / bold `**teks**` - jangan diubah jadi bullet ketat.
  static bool _isAsteriskEmphasisContent(String marker, String content) {
    if (marker != '*') return false;
    if (content.startsWith('*')) return true;
    return content.endsWith('*');
  }

  /// Normalisasi bullet hasil copy-paste (Word/WA/Docs) menjadi markdown `- `.
  static String normalizePastedBulletList(String input) {
    final lines = input.split('\n');
    final out = <String>[];
    for (final line in lines) {
      if (_isThematicBreakLine(line)) {
        out.add(line);
        continue;
      }

      final match = _unicodeBulletLine.firstMatch(line);
      if (match != null) {
        final indent = match.group(1) ?? '';
        final content = (match.group(3) ?? '').trim();
        if (content.isNotEmpty) {
          out.add('$indent- $content');
          continue;
        }
      }

      final tightBullet = _tightMdBulletLine.firstMatch(line);
      if (tightBullet != null) {
        final indent = tightBullet.group(1) ?? '';
        final marker = tightBullet.group(2) ?? '-';
        final content = (tightBullet.group(3) ?? '').trim();
        if (content.isNotEmpty &&
            !_isAsteriskEmphasisContent(marker, content)) {
          out.add('$indent$marker $content');
          continue;
        }
      }

      final parenOrdered = _parenOrderedLine.firstMatch(line);
      if (parenOrdered != null) {
        final indent = parenOrdered.group(1) ?? '';
        final rawIndex = parenOrdered.group(2) ?? '1';
        final content = (parenOrdered.group(3) ?? '').trim();
        if (content.isNotEmpty) {
          final numeric = int.tryParse(rawIndex);
          final index = numeric ?? 1;
          out.add('$indent$index. $content');
          continue;
        }
      }

      out.add(line);
    }
    return out.join('\n');
  }
}
