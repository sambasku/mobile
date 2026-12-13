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
  late String personA;
  late String personB;
  late Directory tmp;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    tmp = await Directory.systemTemp.createTemp('bejelujor_media_meta');
    final tree = await repo.createTree(
      title: 'Uji media',
      ownerUserId: null,
      firstPersonName: 'Amat',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    personA = graph.persons.single.id;
    final spouse = (await repo.addRelation(
      treeId: treeId,
      fromPersonId: personA,
      role: BejelujorRelationRole.wife,
      newPersonName: 'Siti',
      newPersonSex: BejelujorSex.female,
    )).person;
    personB = spouse.id;
  });

  tearDown(() async {
    await db.raw.close();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Future<String> seedPhoto(String id) async {
    final file = File('${tmp.path}/$id.webp');
    await file.writeAsBytes([0]);
    await db.raw.insert('media', {
      'id': id,
      'tree_id': treeId,
      'person_id': personA,
      'local_path': file.path,
      'mime': 'image/webp',
      'sort_order': 0,
      'is_primary': 1,
      'kind': 'image',
      'upload_state': 'local',
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
    });
    return id;
  }

  test('updateMediaMeta menyimpan caption sumber tempat tanggal', () async {
    await seedPhoto('m1');
    await repo.updateMediaMeta(
      treeId: treeId,
      mediaId: 'm1',
      caption: ' Resepsi ',
      source: 'Album nenek',
      placeText: 'Sambas',
      takenAt: '1990-06-01',
      takenKind: BejelujorDateKind.exact,
    );

    final album = await repo.listPersonMedia(
      treeId: treeId,
      personId: personA,
    );
    final media = album.single;
    expect(media.caption, 'Resepsi');
    expect(media.source, 'Album nenek');
    expect(media.placeText, 'Sambas');
    expect(media.takenAt, '1990-06-01');
    expect(media.takenKind, BejelujorDateKind.exact);
    expect(media.kind, BejelujorMediaKind.image);
    expect(media.uploadState, BejelujorMediaUploadState.local);
  });

  test('replaceMediaTags menambah urut dan tombstone yang dilepas', () async {
    await seedPhoto('m1');
    await repo.replaceMediaTags(
      treeId: treeId,
      mediaId: 'm1',
      personIds: [personA, personB, personA],
    );
    var tags = await repo.listMediaTags(treeId: treeId, mediaId: 'm1');
    expect(tags.map((t) => t.personId), [personA, personB]);

    await repo.replaceMediaTags(
      treeId: treeId,
      mediaId: 'm1',
      personIds: [personB],
    );
    tags = await repo.listMediaTags(treeId: treeId, mediaId: 'm1');
    expect(tags.map((t) => t.personId), [personB]);

    final tombstoned = await db.raw.query(
      'media_tags',
      where: 'media_id = ? AND deleted_at IS NOT NULL',
      whereArgs: ['m1'],
    );
    expect(tombstoned, hasLength(1));
    expect(tombstoned.single['person_id'], personA);
  });

  test('upload state: uploading → uploaded + listTreeMedia', () async {
    await seedPhoto('m1');
    await repo.markMediaUploading(treeId: treeId, mediaId: 'm1');
    expect(
      (await repo.getMedia(treeId: treeId, mediaId: 'm1'))!.uploadState,
      BejelujorMediaUploadState.uploading,
    );

    await repo.markMediaUploaded(
      treeId: treeId,
      mediaId: 'm1',
      publicId: 'bejelujor/$treeId/m1',
      width: 800,
      height: 600,
      sizeBytes: 42,
    );
    final uploaded = await repo.getMedia(treeId: treeId, mediaId: 'm1');
    expect(uploaded!.uploadState, BejelujorMediaUploadState.uploaded);
    expect(uploaded.remoteUrl, 'bejelujor/$treeId/m1');
    expect(uploaded.width, 800);
    expect(uploaded.height, 600);
    expect(uploaded.sizeBytes, 42);

    final treeMedia = await repo.listTreeMedia(treeId);
    expect(treeMedia.map((m) => m.id), ['m1']);
  });

  test('markMediaUploadFailed menyimpan state failed', () async {
    await seedPhoto('m2');
    await repo.markMediaUploadFailed(treeId: treeId, mediaId: 'm2');
    expect(
      (await repo.getMedia(treeId: treeId, mediaId: 'm2'))!.uploadState,
      BejelujorMediaUploadState.failed,
    );
  });

  test('hapus foto menombstone tag terkait', () async {
    final path = File('${tmp.path}/m1.webp');
    await path.writeAsBytes([0]);
    await db.raw.insert('media', {
      'id': 'm1',
      'tree_id': treeId,
      'person_id': personA,
      'local_path': path.path,
      'mime': 'image/webp',
      'sort_order': 0,
      'is_primary': 1,
      'kind': 'image',
      'upload_state': 'local',
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
    });
    await repo.replaceMediaTags(
      treeId: treeId,
      mediaId: 'm1',
      personIds: [personA, personB],
    );

    await repo.deletePersonPhoto(
      treeId: treeId,
      personId: personA,
      mediaId: 'm1',
    );

    final live = await repo.listMediaTags(treeId: treeId, mediaId: 'm1');
    expect(live, isEmpty);
    // Baris media hilang (hard delete); tag ikut tombstone sebelum delete.
    final tagRows = await db.raw.query(
      'media_tags',
      where: 'media_id = ?',
      whereArgs: ['m1'],
    );
    // CASCADE setelah hard-delete media ikut menghapus tag, atau tersisa
    // tombstone bila FK off di txn. Keduanya OK: tidak ada tag hidup.
    expect(tagRows.every((r) => r['deleted_at'] != null) || tagRows.isEmpty, isTrue);
  });
}
