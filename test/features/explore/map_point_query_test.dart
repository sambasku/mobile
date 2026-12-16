import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/domain/map_point_query.dart';

void main() {
  test('pointFromQuery membaca lat/lng valid', () {
    final p = pointFromQuery({'lat': '1.361', 'lng': '109.309'})!;
    expect(p.latitude, closeTo(1.361, 1e-9));
    expect(p.longitude, closeTo(109.309, 1e-9));
  });

  test('pointFromQuery menolak kosong, sampah, NaN, dan di luar rentang', () {
    expect(pointFromQuery({}), isNull);
    expect(pointFromQuery({'lat': 'x', 'lng': '1'}), isNull);
    expect(pointFromQuery({'lat': 'NaN', 'lng': '1'}), isNull);
    expect(pointFromQuery({'lat': '91', 'lng': '1'}), isNull);
    expect(pointFromQuery({'lat': '1', 'lng': '181'}), isNull);
  });

  test('pathWithPoint round-trip lewat pointFromQuery', () {
    final u = Uri.parse(pathWithPoint('/usaha/kontribusi', 1.36, 109.3));
    expect(u.path, '/usaha/kontribusi');
    final p = pointFromQuery(u.queryParameters)!;
    expect(p.latitude, closeTo(1.36, 1e-6));
    expect(p.longitude, closeTo(109.3, 1e-6));
  });
}
