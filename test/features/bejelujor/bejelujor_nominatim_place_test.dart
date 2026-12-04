import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_nominatim.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('parseBejelujorNominatimHits', () {
    test('parse ID + MY + SA tanpa filter Sambas', () {
      final hits = parseBejelujorNominatimHits([
        {
          'lat': '0.0263',
          'lon': '109.3425',
          'display_name': 'Pontianak, Kalimantan Barat, Indonesia',
          'name': 'Pontianak',
          'osm_type': 'relation',
          'osm_id': 123,
          'address': {
            'city': 'Pontianak',
            'state': 'Kalimantan Barat',
            'country_code': 'id',
          },
        },
        {
          'lat': '1.4927',
          'lon': '103.7414',
          'display_name': 'Johor Bahru, Johor, Malaysia',
          'name': 'Johor Bahru',
          'osm_type': 'relation',
          'osm_id': 456,
          'address': {
            'city': 'Johor Bahru',
            'state': 'Johor',
            'country_code': 'my',
          },
        },
        {
          'lat': '21.4225',
          'lon': '39.8262',
          'display_name': 'Makkah, Saudi Arabia',
          'name': 'Makkah',
          'osm_type': 'relation',
          'osm_id': 789,
          'address': {
            'city': 'Makkah',
            'country_code': 'sa',
          },
        },
      ]);

      expect(hits, hasLength(3));
      expect(hits[0].shortLabel, 'Pontianak');
      expect(hits[0].countryCode, 'id');
      expect(hits[0].admin1, 'Kalimantan Barat');
      expect(hits[0].osmId, '123');
      expect(hits[1].countryCode, 'my');
      expect(hits[2].countryCode, 'sa');
      expect(hits[2].lat, closeTo(21.4225, 0.0001));
    });

    test('buang baris tanpa lat/lon atau display_name', () {
      final hits = parseBejelujorNominatimHits([
        {'lat': 'x', 'lon': '1', 'display_name': 'Bad'},
        {'lat': '1', 'lon': '2', 'display_name': '  '},
        {'lat': '1', 'lon': '2', 'display_name': 'Ok', 'name': 'Ok'},
      ]);
      expect(hits, hasLength(1));
      expect(hits.single.shortLabel, 'Ok');
    });
  });

  group('upsertPlaceFromHit', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    late BejelujorDatabase db;
    late BejelujorRepository repo;
    late String treeId;

    setUp(() async {
      db = await BejelujorDatabase.openInMemoryForTest();
      repo = BejelujorRepository(db);
      final tree = await repo.createTree(
        title: 'Uji tempat',
        ownerUserId: null,
        firstPersonName: 'Amat',
        firstPersonSex: BejelujorSex.male,
      );
      treeId = tree.id;
    });

    tearDown(() async {
      await db.raw.close();
    });

    test('dedupe by osm_type+osm_id dalam tree yang sama', () async {
      const hit = BejelujorNominatimHit(
        lat: 0.0263,
        lng: 109.3425,
        displayName: 'Pontianak, Kalimantan Barat, Indonesia',
        shortLabel: 'Pontianak',
        countryCode: 'id',
        admin1: 'Kalimantan Barat',
        osmType: 'relation',
        osmId: '999',
      );
      final a = await repo.upsertPlaceFromHit(treeId: treeId, hit: hit);
      final b = await repo.upsertPlaceFromHit(
        treeId: treeId,
        hit: BejelujorNominatimHit(
          lat: 0.03,
          lng: 109.35,
          displayName: 'Pontianak Kota, Kalimantan Barat, Indonesia',
          shortLabel: 'Pontianak Kota',
          countryCode: 'id',
          admin1: 'Kalimantan Barat',
          osmType: 'relation',
          osmId: '999',
        ),
      );
      expect(b.id, a.id);
      expect(b.shortLabel, 'Pontianak Kota');
      expect(b.lat, closeTo(0.03, 0.0001));

      final rows = await db.raw.query(
        'places',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId],
      );
      expect(rows, hasLength(1));
    });

    test('event birth menyimpan place_id dan place teks', () async {
      final graph = await repo.loadGraph(treeId);
      final personId = graph.persons.single.id;
      final place = await repo.upsertPlaceFromHit(
        treeId: treeId,
        hit: const BejelujorNominatimHit(
          lat: 1.0,
          lng: 109.0,
          displayName: 'Sambas, Kalimantan Barat, Indonesia',
          shortLabel: 'Sambas',
          countryCode: 'id',
          osmType: 'relation',
          osmId: '1',
        ),
      );
      await repo.upsertPersonEvent(
        treeId: treeId,
        personId: personId,
        type: BejelujorEventType.birth,
        dateFrom: '1990-01-01',
        dateKind: BejelujorDateKind.exact.wire,
        place: place.shortLabel,
        placeId: place.id,
      );
      final next = await repo.loadGraph(treeId);
      final birth = next.events.singleWhere(
        (e) => e.type == BejelujorEventType.birth,
      );
      expect(birth.place, 'Sambas');
      expect(birth.placeId, place.id);
    });
  });
}
