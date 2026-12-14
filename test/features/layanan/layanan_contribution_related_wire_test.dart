import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/layanan/data/layanan_api.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('layananContributionRelatedWire omit bila null', () {
    expect(layananContributionRelatedWire(null), isEmpty);
  });

  test('layananContributionRelatedWire kirim ref tanpa title', () {
    final wire = layananContributionRelatedWire(const [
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

  test('layananContributionRelatedWire menerima array kosong', () {
    final wire = layananContributionRelatedWire(const []);
    expect(wire['related'], isEmpty);
  });
}