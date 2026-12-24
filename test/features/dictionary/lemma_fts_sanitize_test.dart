import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/dictionary/data/dataset/lemma_fts_sanitize.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/lemma_search_match_mode.dart';

void main() {
  test('contains: frasa dikutip tanpa prefix', () {
    expect(
      sanitizeFtsMatchQuery('lapar angin'),
      '"lapar angin"',
    );
    final q = sanitizeFtsMatchQuery('kong" * ^:', qMatch: LemmaSearchMatchMode.contains);
    expect(q, '"kong"');
    expect(q.contains('^'), isFalse);
  });

  test('tokens_any: prefix per token', () {
    final q = sanitizeFtsMatchQuery('kong" * ^:', qMatch: LemmaSearchMatchMode.tokensAny);
    expect(q.contains('"'), isTrue);
    expect(q.contains('*'), isTrue);
    expect(q.contains('^'), isFalse);
    expect(q, contains('kong'));
  });

  test('empty after sanitize', () {
    expect(sanitizeFtsMatchQuery('"""'), '');
    expect(sanitizeFtsMatchQuery('   '), '');
  });

  test('tokens_any limits tokens', () {
    final q = sanitizeFtsMatchQuery(
      'a b c d e f g h i j k',
      qMatch: LemmaSearchMatchMode.tokensAny,
    );
    final parts = q.split(' ');
    expect(parts.length, lessThanOrEqualTo(8));
  });
}