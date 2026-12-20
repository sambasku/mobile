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

  test('probe: urutan repo save sheet selesai tanpa hang', () async {
    final db = await BejelujorDatabase.openInMemoryForTest();
    addTearDown(db.raw.close);
    final repo = BejelujorRepository(db);
    final tree = await repo.createTree(
      title: 'Probe',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    final g0 = await repo.loadGraph(tree.id);
    final person = g0.persons.single;
    print('P1 createTree ok');

    await repo.upsertPerson(BejelujorPerson(
      id: person.id,
      treeId: person.treeId,
      name: 'Pak A Bin B',
      sex: BejelujorSex.male,
      isLiving: true,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    ));
    print('P2 upsertPerson ok');

    await repo.upsertPersonEvent(
      treeId: tree.id,
      personId: person.id,
      type: BejelujorEventType.birth,
      dateText: '',
      dateKind: null,
      dateFrom: null,
      dateTo: null,
      place: '',
      placeId: null,
    );
    print('P3 upsertPersonEvent birth ok');

    await repo.replacePersonContacts(
      treeId: tree.id,
      personId: person.id,
      contacts: const [],
    );
    print('P4 contacts ok');

    await repo.replacePersonAppellations(
      treeId: tree.id,
      personId: person.id,
      values: const [],
    );
    print('P5 appellations ok');

    await repo.replacePersonTitles(
      treeId: tree.id,
      personId: person.id,
      titles: const [],
    );
    print('P6 titles ok');

    await repo.replacePersonClans(
      treeId: tree.id,
      personId: person.id,
      links: const [],
    );
    print('P7 clans ok');

    await repo.replacePersonLifeEvents(
      treeId: tree.id,
      personId: person.id,
      items: const [],
    );
    print('P8 lifeEvents ok');

    final g = await repo.loadGraph(tree.id);
    expect(g.persons.single.name, 'Pak A Bin B');
    print('P9 all ok');
  });
}
