import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/wilayah_page.dart';

void main() {
  test('gabung wisata + usaha: satu collection, kind benar, id tidak bentrok', () {
    final fc = wilayahPinsFeatureCollection(
      wisata: [(slug: 'a', name: 'A', lng: 109.1, lat: 1.1)],
      usaha: [(slug: 'a', name: 'U', lng: 109.2, lat: 1.2)],
    );
    final f = (fc['features'] as List).cast<Map<String, dynamic>>();
    expect(f.length, 2);
    expect(f.map((e) => (e['properties'] as Map)['kind']), ['wisata', 'usaha']);
    expect(f.map((e) => e['id']).toSet().length, 2);
    expect((f[1]['geometry'] as Map)['coordinates'], [109.2, 1.2]);
  });
}
