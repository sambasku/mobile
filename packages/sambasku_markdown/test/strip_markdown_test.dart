import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

void main() {
  group('stripMarkdownToPlainText', () {
    test('returns empty string for blank input', () {
      expect(stripMarkdownToPlainText(''), '');
      expect(stripMarkdownToPlainText('   \n\t '), '');
    });

    test('strips headings, emphasis, links, images, lists in single line', () {
      const md = '''
# Pantai Temajuk

Tempat **indah** dengan _pasir putih_ dan ~~ramai~~ tenang.

- Akses [Peta](https://maps.example/pantai)
- ![Foto pantai](https://cdn.example/pantai.webp)
''';
      final plain = stripMarkdownToPlainText(md);
      expect(plain, contains('Pantai Temajuk'));
      expect(plain, contains('Tempat indah dengan pasir putih dan ramai tenang.'));
      expect(plain, contains('Akses Peta'));
      expect(plain, contains('Foto pantai'));
      expect(plain, isNot(contains('#')));
      expect(plain, isNot(contains('**')));
      expect(plain, isNot(contains('https://')));
      expect(plain, isNot(contains('\n')));
    });

    test('preserves line breaks when singleLine is false', () {
      const md = '# Bahan\n\n- Beras\n- Santan';
      final plain = stripMarkdownToPlainText(md, singleLine: false);
      expect(plain, 'Bahan\n\n- Beras\n- Santan');
    });

    test('strips tables and hr cleanly', () {
      const md = '| A | B |\n| --- | --- |\n| 1 | 2 |\n\n---';
      final plain = stripMarkdownToPlainText(md);
      expect(plain, 'A B 1 2');
    });
  });
}
