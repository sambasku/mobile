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

  test('GEDCOM wire parse life events', () {
    expect(BejelujorEventTypeWire.parse('grad'), BejelujorEventType.graduation);
    expect(BejelujorEventTypeWire.parse('occu'), BejelujorEventType.occupation);
    expect(BejelujorEventTypeWire.parse('even'), BejelujorEventType.even);
    expect(BejelujorEventType.graduation.wire, 'grad');
    expect(BejelujorEventType.occupation.wire, 'occu');
    expect(BejelujorEventType.even.wire, 'even');
    expect(BejelujorEventType.graduation.isLifeEvent, isTrue);
    expect(BejelujorEventType.birth.isLifeEvent, isFalse);
  });

  test('replacePersonLifeEvents allows multiple grad + requires even title', () async {
    final db = await BejelujorDatabase.openInMemoryForTest();
    addTearDown(() => db.raw.close());
    final repo = BejelujorRepository(db);
    final tree = await repo.createTree(
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Udin',
      firstPersonSex: BejelujorSex.male,
    );
    final personId = (await repo.loadGraph(tree.id)).persons.single.id;

    await repo.replacePersonLifeEvents(
      treeId: tree.id,
      personId: personId,
      items: [
        (
          id: null,
          type: BejelujorEventType.graduation,
          title: 'SD Negeri 1',
          dateText: null,
          dateKind: 'exact',
          dateFrom: '2000',
          dateTo: null,
          place: null,
          placeId: null,
        ),
        (
          id: null,
          type: BejelujorEventType.graduation,
          title: 'SMA 2',
          dateText: null,
          dateKind: 'exact',
          dateFrom: '2006',
          dateTo: null,
          place: null,
          placeId: null,
        ),
        (
          id: null,
          type: BejelujorEventType.even,
          title: 'Award',
          dateText: null,
          dateKind: null,
          dateFrom: '2010',
          dateTo: null,
          place: null,
          placeId: null,
        ),
      ],
    );

    final life = (await repo.loadGraph(tree.id)).lifeEventsOf(personId);
    expect(life.length, 3);
    expect(
      life.where((e) => e.type == BejelujorEventType.graduation).length,
      2,
    );

    expect(
      () => repo.replacePersonLifeEvents(
        treeId: tree.id,
        personId: personId,
        items: [
          (
            id: null,
            type: BejelujorEventType.even,
            title: '  ',
            dateText: null,
            dateKind: null,
            dateFrom: null,
            dateTo: null,
            place: null,
            placeId: null,
          ),
        ],
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}
