import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

void main() {
  group('MarkdownSyntax', () {
    test('wrap inserts markers around empty selection', () {
      final c = TextEditingController(text: 'halo');
      c.selection = const TextSelection.collapsed(offset: 4);
      MarkdownSyntax.wrap(c, left: '**', right: '**');
      expect(c.text, 'halo****');
      expect(c.selection.baseOffset, 6);
    });

    test('wrap wraps selected text', () {
      final c = TextEditingController(text: 'halo dunia');
      c.selection = const TextSelection(baseOffset: 5, extentOffset: 10);
      MarkdownSyntax.wrap(c, left: '_', right: '_');
      expect(c.text, 'halo _dunia_');
    });

    test('setHeadingLine prefixes current line', () {
      final c = TextEditingController(text: 'satu\ndua');
      c.selection = const TextSelection.collapsed(offset: 6);
      MarkdownSyntax.setHeadingLine(c, level: 2);
      expect(c.text, 'satu\n## dua');
    });

    test('setHeadingLine replaces existing heading level', () {
      final c = TextEditingController(text: '## lama');
      c.selection = const TextSelection.collapsed(offset: 3);
      MarkdownSyntax.setHeadingLine(c, level: 1);
      expect(c.text, '# lama');
    });

    test('setListLines prefixes current line as bullet', () {
      final c = TextEditingController(text: 'item');
      c.selection = const TextSelection.collapsed(offset: 0);
      MarkdownSyntax.setListLines(c, ordered: false);
      expect(c.text, '- item');
    });

    test('setListLines numbers multi-line selection', () {
      final c = TextEditingController(text: 'a\nb\nc');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
      MarkdownSyntax.setListLines(c, ordered: true);
      expect(c.text, '1. a\n2. b\n3. c');
    });

    test('setListLines skips empty lines and keeps order compact', () {
      final c = TextEditingController(text: 'a\n\nb\n');
      c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
      MarkdownSyntax.setListLines(c, ordered: true);
      expect(c.text, '1. a\n\n2. b\n');
    });

    test('setListLines converts bullet to ordered', () {
      final c = TextEditingController(text: '- a\n- b');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      MarkdownSyntax.setListLines(c, ordered: true);
      expect(c.text, '1. a\n2. b');
    });

    test('setBlockquoteLines prefixes then toggles off', () {
      final c = TextEditingController(text: 'kutip\nsudah');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 11);
      MarkdownSyntax.setBlockquoteLines(c);
      expect(c.text, '> kutip\n> sudah');
      c.selection = TextSelection(
        baseOffset: 0,
        extentOffset: c.text.length,
      );
      MarkdownSyntax.setBlockquoteLines(c);
      expect(c.text, 'kutip\nsudah');
    });

    test('wrapOrFenceCode wraps inline selection', () {
      final c = TextEditingController(text: 'pakai foo di sini');
      c.selection = const TextSelection(baseOffset: 6, extentOffset: 9);
      MarkdownSyntax.wrapOrFenceCode(c);
      expect(c.text, 'pakai `foo` di sini');
    });

    test('wrapOrFenceCode fences multi-line selection', () {
      final c = TextEditingController(text: 'a\nb');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
      MarkdownSyntax.wrapOrFenceCode(c);
      expect(c.text, '```\na\nb\n```');
    });

    test('insertTable inserts header separator and body rows', () {
      final c = TextEditingController();
      MarkdownSyntax.insertTable(
        c,
        headers: const ['Kolom 1', 'Kolom 2'],
        bodyRows: 2,
      );
      expect(
        c.text,
        '\n| Kolom 1 | Kolom 2 |\n| --- | --- |\n|   |   |\n|   |   |\n',
      );
    });

    test('insertHorizontalRule inserts markdown hr', () {
      final c = TextEditingController(text: 'atas');
      c.selection = const TextSelection.collapsed(offset: 4);
      MarkdownSyntax.insertHorizontalRule(c);
      expect(c.text, 'atas\n---\n');
    });

    test('strikethrough wrap uses tilde markers', () {
      final c = TextEditingController(text: 'lama');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      MarkdownSyntax.wrap(c, left: '~~', right: '~~');
      expect(c.text, '~~lama~~');
    });

    test('insertLink replaces the selection', () {
      final c = TextEditingController(text: 'baca sini ya');
      c.selection = const TextSelection(baseOffset: 5, extentOffset: 9);
      MarkdownSyntax.insertLink(
        c,
        label: 'sini',
        url: 'https://sambasku.com',
      );
      expect(c.text, 'baca [sini](https://sambasku.com) ya');
    });

    test('insertLink drops brackets in the label', () {
      final c = TextEditingController();
      MarkdownSyntax.insertLink(
        c,
        label: 'lihat [ini]',
        url: 'https://sambasku.com/a',
      );
      expect(c.text, '[lihat ini](https://sambasku.com/a)');
    });

    test('normalizeHttpsUrl prepend bare host and upgrades http', () {
      expect(
        MarkdownSyntax.normalizeHttpsUrl('kompas.com'),
        'https://kompas.com',
      );
      expect(
        MarkdownSyntax.normalizeHttpsUrl('www.example.com/path'),
        'https://www.example.com/path',
      );
      expect(
        MarkdownSyntax.normalizeHttpsUrl('http://sambasku.com/a'),
        'https://sambasku.com/a',
      );
      expect(
        MarkdownSyntax.normalizeHttpsUrl('https://sambasku.com/a'),
        'https://sambasku.com/a',
      );
      expect(MarkdownSyntax.normalizeHttpsUrl('javascript:alert(1)'), isNull);
      expect(MarkdownSyntax.normalizeHttpsUrl('mailto:a@b.com'), isNull);
      expect(MarkdownSyntax.normalizeHttpsUrl('/profil'), isNull);
      expect(MarkdownSyntax.normalizeHttpsUrl('kata-sambas'), isNull);
      expect(MarkdownSyntax.normalizeHttpsUrl('https://'), isNull);
    });

    test('isHttpsUrl accepts bare host after normalize', () {
      expect(MarkdownSyntax.isHttpsUrl('https://sambasku.com/a'), isTrue);
      expect(MarkdownSyntax.isHttpsUrl('kompas.com'), isTrue);
      expect(MarkdownSyntax.isHttpsUrl('http://sambasku.com'), isTrue);
      expect(MarkdownSyntax.isHttpsUrl('javascript:alert(1)'), isFalse);
      expect(MarkdownSyntax.isHttpsUrl('https://'), isFalse);
    });

    test('insertLink normalizes bare host url', () {
      final c = TextEditingController();
      MarkdownSyntax.insertLink(c, label: 'Kompas', url: 'kompas.com');
      expect(c.text, '[Kompas](https://kompas.com)');
    });

    test('insertImage appends markdown image', () {
      final c = TextEditingController(text: 'teks');
      c.selection = const TextSelection.collapsed(offset: 4);
      MarkdownSyntax.insertImage(
        c,
        url: 'https://cdn.example/a.webp',
        alt: 'foto',
      );
      expect(c.text, 'teks\n![foto](https://cdn.example/a.webp)\n');
    });

    test('serializeTable builds GFM header separator body', () {
      final md = MarkdownSyntax.serializeTable([
        ['A', 'B'],
        ['1', '2'],
      ]);
      expect(md, '| A | B |\n| --- | --- |\n| 1 | 2 |');
    });

    test('findTableAround + applyTable replaces existing block', () {
      const src = 'intro\n| H1 | H2 |\n| --- | --- |\n| a | b |\noutro';
      final c = TextEditingController(text: src);
      c.selection = const TextSelection.collapsed(offset: 20);
      final found = MarkdownSyntax.findTableAround(c.text, 20);
      expect(found, isNotNull);
      expect(found!.rows.first, ['H1', 'H2']);
      MarkdownSyntax.applyTable(
        c,
        rows: [
          ['X', 'Y', 'Z'],
          ['1', '2', '3'],
        ],
        aroundOffset: 20,
      );
      expect(c.text.contains('| X | Y | Z |'), isTrue);
      expect(c.text.contains('| 1 | 2 | 3 |'), isTrue);
      expect(c.text.startsWith('intro\n'), isTrue);
      expect(c.text.endsWith('\noutro'), isTrue);
    });

    test('findNearestTable picks table when caret outside block', () {
      const src = 'intro\n| H1 | H2 |\n| --- | --- |\n| a | b |\noutro far';
      final found = MarkdownSyntax.findNearestTable(src, src.length);
      expect(found, isNotNull);
      expect(found!.rows.first, ['H1', 'H2']);
      expect(found.rows[1], ['a', 'b']);
    });

    test('findLinkAround + replaceSpan updates label and url', () {
      const src = 'lihat [docs](https://a.example) ya';
      final c = TextEditingController(text: src);
      final hit = MarkdownSyntax.findLinkAround(src, 8);
      expect(hit, isNotNull);
      expect(hit!.label, 'docs');
      MarkdownSyntax.replaceSpan(
        c,
        start: hit.start,
        end: hit.end,
        replacement: MarkdownSyntax.formatLink(
          label: 'API',
          url: 'https://b.example',
        ),
      );
      expect(c.text, 'lihat [API](https://b.example) ya');
    });

    test('findImageAround ignores plain links and removeSpan clears image', () {
      const src = 'x ![foto](https://cdn.example/a.webp) y';
      final hit = MarkdownSyntax.findImageAround(src, 4);
      expect(hit, isNotNull);
      expect(hit!.alt, 'foto');
      expect(MarkdownSyntax.findLinkAround(src, 4), isNull);
      final c = TextEditingController(text: src);
      MarkdownSyntax.removeSpan(c, start: hit.start, end: hit.end);
      expect(c.text, 'x  y');
    });

    test('findLinkAround keeps url with parenthesis', () {
      const src = 'lihat [docs](https://example.com/a_(b)) ya';
      final hit = MarkdownSyntax.findLinkAround(src, 10);
      expect(hit, isNotNull);
      expect(hit!.url, 'https://example.com/a_(b)');
    });

    test('findImageAround keeps url with parenthesis', () {
      const src = 'x ![foto](https://cdn.example/a_(b).webp) y';
      final hit = MarkdownSyntax.findImageAround(src, 8);
      expect(hit, isNotNull);
      expect(hit!.url, 'https://cdn.example/a_(b).webp');
    });

    test('setBlockquoteLines toggles quote prefix off', () {
      final c = TextEditingController(text: '> kutip');
      c.selection = const TextSelection.collapsed(offset: 3);
      MarkdownSyntax.setBlockquoteLines(c);
      expect(c.text, 'kutip');
    });

    test('normalizePastedBulletList converts unicode bullets', () {
      const src = '•\u2060  \u2060Dukun\n•\u2060  \u2060Tabib';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, '- Dukun\n- Tabib');
    });

    test('normalizePastedBulletList keeps non-list lines unchanged', () {
      const src = 'Judul\nParagraf biasa';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, src);
    });

    test('normalizePastedBulletList inserts missing space after bullet', () {
      const src = '-Dukun\n*Tabib';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, '- Dukun\n* Tabib');
    });

    test('normalizePastedBulletList keeps bold and emphasis lines', () {
      const src = '**test**\n***tebal miring***\n*item';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, '**test**\n***tebal miring***\n* item');
    });

    test('normalizePastedBulletList keeps thematic breaks and paired emphasis',
        () {
      const src =
          '---\n***\n____\n*italic*\n~~s~~\n__b__\n-item\n*item\n+item';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(
        out,
        '---\n***\n____\n*italic*\n~~s~~\n__b__\n- item\n* item\n+ item',
      );
    });

    test('normalizePastedBulletList converts paren or dash numbering', () {
      const src = '1) Dukun\n2- Tabib';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, '1. Dukun\n2. Tabib');
    });

    test('normalizePastedBulletList converts alpha numbering', () {
      const src = 'a) Dukun\nB- Tabib';
      final out = MarkdownSyntax.normalizePastedBulletList(src);
      expect(out, '1. Dukun\n1. Tabib');
    });
  });
}
