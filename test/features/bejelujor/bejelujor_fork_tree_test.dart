import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
  });

  tearDown(() => db.raw.close());

  test('forkTree salin orang dengan id baru, mode lokal, tanpa outbox sumber', () async {
    final source = await repo.createTree(
      title: 'Asli',
      ownerUserId: 'u1',
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    await db.raw.update(
      'trees',
      {'storage_mode': 'online', 'my_role': 'owner', 'remote_rev': 3},
      where: 'id = ?',
      whereArgs: [source.id],
    );
    await db.raw.insert('sync_outbox', {
      'op_id': 'op1',
      'tree_id': source.id,
      'entity': 'person',
      'entity_key': 'x',
      'action': 'upsert',
      'fields_json': '{}',
      'created_at': '2026-12-04T00:00:00.000Z',
    });

    final copy = await repo.forkTree(source.id, ownerUserId: 'u1');

    expect(copy.id, isNot(source.id));
    expect(copy.title, 'Asli (salinan)');
    expect(copy.storageMode, BejelujorStorageMode.local);
    expect(copy.ownerUserId, 'u1');
    expect(copy.myRole, isNull);

    final sourcePersons = await db.raw.query(
      'persons',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [source.id],
    );
    final copyPersons = await db.raw.query(
      'persons',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [copy.id],
    );
    expect(copyPersons, hasLength(sourcePersons.length));
    expect(copyPersons.single['id'], isNot(sourcePersons.single['id']));
    expect(copyPersons.single['name'], sourcePersons.single['name']);

    final outbox = await db.raw.query(
      'sync_outbox',
      where: 'tree_id = ?',
      whereArgs: [copy.id],
    );
    expect(outbox, isEmpty);

    final sourceStill = await repo.getTree(source.id);
    expect(sourceStill?.storageMode, BejelujorStorageMode.online);
  });
}
