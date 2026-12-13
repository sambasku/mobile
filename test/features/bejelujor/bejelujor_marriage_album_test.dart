import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;
  late String treeId;
  late String husbandId;
  late String wifeId;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    final tree = await repo.createTree(
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Randi',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    husbandId = graph.persons.single.id;
    final wife = (await repo.addRelation(
      treeId: treeId,
      fromPersonId: husbandId,
      role: BejelujorRelationRole.wife,
      newPersonName: 'Ani',
      newPersonSex: BejelujorSex.female,
    )).person;
    wifeId = wife.id;
  });

  tearDown(() async {
    await db.raw.close();
  });

  group('tanggal dan tempat nikah', () {
    test('simpan lalu baca lewat snapshot', () async {
      await repo.setCoupleMarriage(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        dateText: ' 1990 ',
        place: 'Jakarta',
      );

      final graph = await repo.loadGraph(treeId);
      final marriage = graph.marriageEventOf(husbandId, wifeId);
      expect(marriage, isNotNull);
      expect(marriage!.type, BejelujorEventType.marriage);
      expect(marriage.dateText, '1990');
      expect(marriage.place, 'Jakarta');
      expect(graph.marriagesOf(husbandId).keys, [wifeId]);
    });

    test('pasangan dibaca dua arah dan tidak membuat baris kedua', () async {
      await repo.setCoupleMarriage(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        dateText: '1990',
      );
      await repo.setCoupleMarriage(
        treeId: treeId,
        personA: wifeId,
        personB: husbandId,
        dateText: '1991',
      );

      final graph = await repo.loadGraph(treeId);
      expect(graph.marriageEventOf(wifeId, husbandId)!.dateText, '1991');
      expect(
        graph.events.where((e) => e.type == BejelujorEventType.marriage),
        hasLength(1),
      );
    });

    test('tanggal dan tempat kosong menghapus event', () async {
      await repo.setCoupleMarriage(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        dateText: '1990',
      );
      await repo.setCoupleMarriage(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        dateText: '  ',
        place: '',
      );

      final graph = await repo.loadGraph(treeId);
      expect(graph.marriageEventOf(husbandId, wifeId), isNull);
    });

    test('pasangan yang belum terhubung ditolak', () async {
      await expectLater(
        repo.setCoupleMarriage(
          treeId: treeId,
          personA: husbandId,
          personB: 'bukan-pasangan',
          dateText: '1990',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('cara kawin (marriage_kind)', () {
    test('simpan lalu baca lewat spousesOf', () async {
      await repo.setCoupleMarriageKind(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        kind: BejelujorMarriageKind.adat,
      );

      final graph = await repo.loadGraph(treeId);
      final spouses = graph.spousesOf(husbandId);
      expect(spouses, hasLength(1));
      expect(spouses.single.marriageKind, BejelujorMarriageKind.adat);
      expect(
        graph.coupleFamilyOf(husbandId, wifeId)!.marriageKind,
        BejelujorMarriageKind.adat,
      );
    });

    test('null mengosongkan kind', () async {
      await repo.setCoupleMarriageKind(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        kind: BejelujorMarriageKind.siri,
      );
      await repo.setCoupleMarriageKind(
        treeId: treeId,
        personA: husbandId,
        personB: wifeId,
        kind: null,
      );

      final graph = await repo.loadGraph(treeId);
      expect(graph.coupleFamilyOf(husbandId, wifeId)!.marriageKind, isNull);
    });

    test('wire parse menolak nilai asing', () {
      expect(BejelujorMarriageKindWire.tryParse('adat'), BejelujorMarriageKind.adat);
      expect(BejelujorMarriageKindWire.tryParse('kawin_lari'), BejelujorMarriageKind.kawinLari);
      expect(BejelujorMarriageKindWire.tryParse('xyz'), isNull);
      expect(BejelujorMarriageKindWire.tryParse(null), isNull);
    });
  });

  group('album foto', () {
    late Directory tmp;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('bejelujor_album_test');
    });

    tearDown(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
    });

    Future<String> insertPhoto({
      required String id,
      required int sortOrder,
      required bool primary,
    }) async {
      final file = File('${tmp.path}/$id.webp');
      await file.writeAsBytes([0]);
      await db.raw.insert('media', {
        'id': id,
        'tree_id': treeId,
        'person_id': husbandId,
        'local_path': file.path,
        'mime': 'image/webp',
        'sort_order': sortOrder,
        'is_primary': primary ? 1 : 0,
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      });
      return file.path;
    }

    test('album urut sort_order dan menandai avatar', () async {
      await insertPhoto(id: 'm1', sortOrder: 0, primary: true);
      await insertPhoto(id: 'm2', sortOrder: 1, primary: false);

      final album = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(album.map((m) => m.id), ['m1', 'm2']);
      expect(album.map((m) => m.isPrimary), [true, false]);
    });

    test('file yang hilang disembunyikan dari album', () async {
      final path = await insertPhoto(id: 'm1', sortOrder: 0, primary: true);
      await File(path).delete();

      final album = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(album, isEmpty);
    });

    test('jadikan avatar memindahkan penanda utama', () async {
      await insertPhoto(id: 'm1', sortOrder: 0, primary: true);
      await insertPhoto(id: 'm2', sortOrder: 1, primary: false);

      await repo.setPersonPhotoPrimary(
        treeId: treeId,
        personId: husbandId,
        mediaId: 'm2',
      );

      final album = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(album.map((m) => m.isPrimary), [false, true]);
    });

    test('hapus avatar menaikkan foto terbaru yang tersisa', () async {
      final oldPath = await insertPhoto(id: 'm1', sortOrder: 0, primary: false);
      await insertPhoto(id: 'm2', sortOrder: 1, primary: true);
      await insertPhoto(id: 'm3', sortOrder: 2, primary: false);

      await repo.deletePersonPhoto(
        treeId: treeId,
        personId: husbandId,
        mediaId: 'm3',
      );
      final afterFirst = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(afterFirst.map((m) => m.id), ['m1', 'm2']);
      expect(afterFirst.map((m) => m.isPrimary), [false, true]);

      await repo.deletePersonPhoto(
        treeId: treeId,
        personId: husbandId,
        mediaId: 'm2',
      );
      final afterSecond = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(afterSecond.map((m) => m.id), ['m1']);
      expect(afterSecond.single.isPrimary, isTrue);
      expect(File(oldPath).existsSync(), isTrue);
    });

    test('hapus foto menghapus file dari disk', () async {
      final path = await insertPhoto(id: 'm1', sortOrder: 0, primary: true);

      await repo.deletePersonPhoto(
        treeId: treeId,
        personId: husbandId,
        mediaId: 'm1',
      );

      expect(File(path).existsSync(), isFalse);
      final album = await repo.listPersonMedia(
        treeId: treeId,
        personId: husbandId,
      );
      expect(album, isEmpty);
    });
  });
}
