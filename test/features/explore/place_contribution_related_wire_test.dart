import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/data/place_contribution_api.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('placeContributionRelatedWire omit bila null', () {
    expect(placeContributionRelatedWire(null), isEmpty);
  });

  test('placeContributionRelatedWire kirim ref tanpa title', () {
    final wire = placeContributionRelatedWire(const [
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

  test('placeContributionRelatedWire menerima array kosong', () {
    final wire = placeContributionRelatedWire(const []);
    expect(wire['related'], isEmpty);
  });
}