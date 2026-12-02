import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/utils/thread_reply_draft.dart';

void main() {
  group('buildThreadReplyDraft', () {
    test('mention saja + quotePreview (tanpa > di text)', () {
      final draft = buildThreadReplyDraft(
        username: 'budi',
        body: 'Halo dunia',
      );
      expect(draft.text, '@budi ');
      expect(draft.prefix, '@budi ');
      expect(draft.cursor, draft.text.length);
      expect(draft.mentionUsername, 'budi');
      expect(draft.quotePreview, 'Halo dunia');
      expect(draft.text.contains('>'), isFalse);
    });

    test('skip mention ke diri sendiri', () {
      final draft = buildThreadReplyDraft(
        username: 'Budi',
        body: 'teks',
        currentUsername: 'budi',
      );
      expect(draft.text, '');
      expect(draft.mentionUsername, isNull);
      expect(draft.quotePreview, 'teks');
    });

    test('tanpa body → hanya mention', () {
      final draft = buildThreadReplyDraft(username: 'budi', body: null);
      expect(draft.text, '@budi ');
      expect(draft.quotePreview, isNull);
    });

    test('username tidak linkable → tanpa mention', () {
      final draft = buildThreadReplyDraft(
        username: 'anonim',
        body: 'isi',
      );
      expect(draft.text, '');
      expect(draft.mentionUsername, isNull);
      expect(draft.quotePreview, 'isi');
    });

    test('cuplikan dipotong max chars', () {
      final long = 'a' * 200;
      final draft = buildThreadReplyDraft(username: 'budi', body: long);
      expect(draft.quotePreview!.endsWith('…'), isTrue);
      expect(draft.quotePreview!.length, lessThanOrEqualTo(121));
      expect(draft.text, '@budi ');
    });

    test('balas ke balas: preview dari quote lama, text tanpa >', () {
      final draft = buildThreadReplyDraft(
        username: 'budi',
        body: '> a\n\n@x balasan',
      );
      expect(draft.text, '@budi ');
      expect(draft.quotePreview, 'a');
      expect(draft.text.contains('>'), isFalse);
    });
  });

  group('stripLeadingReplyDraft', () {
    test('hapus prefix mention bila masih di awal', () {
      expect(
        stripLeadingReplyDraft('@budi balasan', '@budi '),
        'balasan',
      );
    });

    test('biarkan teks bila prefix sudah diubah', () {
      expect(
        stripLeadingReplyDraft('ubah manual', '@budi '),
        'ubah manual',
      );
    });
  });

  group('splitLeadingBlockquote', () {
    test('pisah quote dan sisa (legacy body)', () {
      const body = '> satu\n> dua\n\n@budi ya';
      final split = splitLeadingBlockquote(body);
      expect(split.quote, 'satu\ndua');
      expect(split.rest, '@budi ya');
      expect(split.restStart, 14);
      expect(body.substring(split.restStart), split.rest);
    });

    test('tanpa quote', () {
      final split = splitLeadingBlockquote('@budi halo');
      expect(split.quote, isEmpty);
      expect(split.rest, '@budi halo');
      expect(split.restStart, 0);
    });
  });
}
