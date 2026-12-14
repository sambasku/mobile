import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/usaha/domain/entities/usaha.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('usahaContributionRelatedWire omit bila null', () {
    expect(usahaContributionRelatedWire(null), isEmpty);
  });

  test('usahaContributionRelatedWire kirim ref tanpa title', () {
    final wire = usahaContributionRelatedWire(const [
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

  test('usahaContributionRelatedWire menerima array kosong', () {
    final wire = usahaContributionRelatedWire(const []);
    expect(wire['related'], isEmpty);
  });
}