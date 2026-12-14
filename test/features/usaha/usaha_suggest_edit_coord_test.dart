import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/usaha/domain/entities/usaha.dart';

void main() {
  group('usahaSuggestEditCoordBaseline', () {
    test('pasangan lengkap → string keduanya', () {
      expect(
        usahaSuggestEditCoordBaseline(lat: 1.35, lng: 109.3),
        {'lat': '1.35', 'lng': '109.3'},
      );
    });

    test('hanya lat → keduanya null', () {
      expect(
        usahaSuggestEditCoordBaseline(lat: 1.35, lng: null),
        {'lat': null, 'lng': null},
      );
    });

    test('hanya lng → keduanya null', () {
      expect(
        usahaSuggestEditCoordBaseline(lat: null, lng: 109.3),
        {'lat': null, 'lng': null},
      );
    });
  });

  group('coupleUsahaSuggestEditLatLngFields', () {
    test('lat saja → tambah lng', () {
      final fields = <String>['name', 'lat'];
      coupleUsahaSuggestEditLatLngFields(fields);
      expect(fields, ['name', 'lat', 'lng']);
    });

    test('lng saja → tambah lat', () {
      final fields = <String>['lng', 'phone'];
      coupleUsahaSuggestEditLatLngFields(fields);
      expect(fields, ['lng', 'phone', 'lat']);
    });

    test('sudah berpasangan → tidak dobel', () {
      final fields = <String>['lat', 'lng'];
      coupleUsahaSuggestEditLatLngFields(fields);
      expect(fields, ['lat', 'lng']);
    });
  });

  group('usahaSuggestEditCoordWire', () {
    test('tanpa lat/lng di fields → kosong', () {
      expect(
        usahaSuggestEditCoordWire(fields: ['name'], lat: 1.0, lng: 2.0),
        isEmpty,
      );
    });

    test('lat di fields → kirim keduanya (nilai boleh null)', () {
      expect(
        usahaSuggestEditCoordWire(fields: ['lat'], lat: null, lng: null),
        {'lat': null, 'lng': null},
      );
    });

    test('lng di fields → kirim keduanya', () {
      expect(
        usahaSuggestEditCoordWire(fields: ['lng'], lat: 1.2, lng: 109.4),
        {'lat': 1.2, 'lng': 109.4},
      );
    });
  });
}
