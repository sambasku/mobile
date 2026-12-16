import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/domain/road_snap.dart';

void main() {
  // Satu jalan lurus timur-barat di lat 1.0, lng 109.00-109.01.
  final ways = [
    [109.0, 1.0, 109.01, 1.0],
  ];

  test('nearest snaps ke titik tegak lurus pada ruas', () {
    // ~11 m di utara jalan, di tengah ruas.
    final r = RoadSnap.nearest(ways, 1.0001, 109.005)!;
    expect(r.lat, closeTo(1.0, 1e-6));
    expect(r.lng, closeTo(109.005, 1e-6));
    expect(r.distanceM, closeTo(11, 1));
  });

  test('nearest menjepit ke ujung ruas', () {
    final r = RoadSnap.nearest(ways, 1.0, 109.0101)!;
    expect(r.lng, closeTo(109.01, 1e-6));
  });

  test('nearest null bila lebih jauh dari batas', () {
    expect(RoadSnap.nearest(ways, 1.01, 109.005), isNull); // ~1,1 km
  });

  test('nearest null pada data kosong', () {
    expect(RoadSnap.nearest(const [], 1, 109), isNull);
    expect(
      RoadSnap.nearest(
        const [
          <double>[109, 1],
        ],
        1,
        109,
      ),
      isNull,
    );
  });

  test('bearing ke utara, timur, selatan, barat', () {
    expect(RoadSnap.bearing(1, 109, 1.01, 109), closeTo(0, 0.1));
    expect(RoadSnap.bearing(1, 109, 1, 109.01), closeTo(90, 0.1));
    expect(RoadSnap.bearing(1, 109, 0.99, 109), closeTo(180, 0.1));
    expect(RoadSnap.bearing(1, 109, 1, 108.99), closeTo(270, 0.1));
  });

  test('streetViewUri memuat viewpoint dan heading', () {
    final u = streetViewUri(1.361, 109.309, heading: 89.6);
    expect(u.host, 'www.google.com');
    expect(u.queryParameters['map_action'], 'pano');
    expect(u.queryParameters['viewpoint'], '1.361000,109.309000');
    expect(u.queryParameters['heading'], '90');
    expect(streetViewUri(1, 2).queryParameters.containsKey('heading'), false);
  });

  test('googleMapsUri memuat query koordinat', () {
    final u = googleMapsUri(1.361, 109.309);
    expect(u.path, '/maps/search/');
    expect(u.queryParameters['query'], '1.361000,109.309000');
  });

  test('googleDirectionsUri memuat destination koordinat', () {
    final u = googleDirectionsUri(1.361, 109.309);
    expect(u.path, '/maps/dir/');
    expect(u.queryParameters['destination'], '1.361000,109.309000');
  });

  test('data jalan bundel valid dan snap di pusat kota Sambas', () {
    final roads = RoadSnap.parse(
      File('assets/data/roads.json').readAsStringSync(),
    );
    expect(roads.length, greaterThan(1000));
    expect(RoadSnap.nearest(roads, 1.361, 109.309), isNotNull);
  });
}
