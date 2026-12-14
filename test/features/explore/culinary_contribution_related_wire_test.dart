import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/data/culinary_contribution_api.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('culinaryContributionRelatedWire omit bila null', () {
    expect(culinaryContributionRelatedWire(null), isEmpty);
  });

  test('culinaryContributionRelatedWire kirim ref tanpa title', () {
    final wire = culinaryContributionRelatedWire(const [
      ContentRelatedLink(
        kind: 'article',
        id: '01ART',
        title: 'Judul (UI saja)',
        slug: 'judul',
      ),
    ]);
    expect(wire.containsKey('related'), isTrue);
    expect(wire['related'], [
      {'kind': 'article', 'id': '01ART', 'slug': 'judul'},
    ]);
  });

  test('culinaryContributionRelatedWire menerima array kosong', () {
    final wire = culinaryContributionRelatedWire(const []);
    expect(wire['related'], isEmpty);
  });
}