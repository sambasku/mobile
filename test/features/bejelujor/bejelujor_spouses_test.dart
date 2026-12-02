import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

BejelujorPerson _person(String id) => BejelujorPerson(
  id: id,
  treeId: 't1',
  name: id,
  sex: BejelujorSex.unknown,
  updatedAt: '2026-01-01T00:00:00Z',
);

void main() {
  final snapshot = BejelujorGraphSnapshot(
    tree: BejelujorTree(
      id: 't1',
      title: 'Test',
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
    persons: [_person('ibnul'), _person('ayu'), _person('budi')],
    families: const [
      BejelujorFamily(
        id: 'f_divorced',
        treeId: 't1',
        partner1Id: 'ibnul',
        partner2Id: 'ayu',
        relationStatus: 'divorced',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      BejelujorFamily(
        id: 'f_married',
        treeId: 't1',
        partner1Id: 'budi',
        partner2Id: 'ibnul',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
    ],
    children: const [],
    events: const [],
  );

  test('divorced flag only for relation_status divorced', () {
    expect(snapshot.families[0].divorced, isTrue);
    expect(snapshot.families[1].divorced, isFalse);
  });

  test('spousesOf lists partners on both sides of each family', () {
    final spouses = snapshot.spousesOf('ibnul');
    expect(spouses.map((s) => s.person.id), ['ayu', 'budi']);
    expect(spouses.map((s) => s.divorced), [true, false]);
    expect(snapshot.spousesOf('ayu').single.person.id, 'ibnul');
  });
}
