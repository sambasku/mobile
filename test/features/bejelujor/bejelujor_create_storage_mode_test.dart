import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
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

  test('createTree tanpa mode memakai local', () async {
    final tree = await repo.createTree(title: 'Uji', ownerUserId: null);

    final row = (await db.raw.query(
      'trees',
      columns: ['storage_mode'],
      where: 'id = ?',
      whereArgs: [tree.id],
    )).single;
    expect(row['storage_mode'], 'local');
  });
}
