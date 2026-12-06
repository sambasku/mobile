import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_descendant_book.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

BejelujorPerson person(String id, String name) => BejelujorPerson(
  id: id,
  treeId: 't',
  name: name,
  sex: BejelujorSex.unknown,
  updatedAt: '2026-01-01T00:00:00Z',
);

BejelujorFamily fam(String id, String? p1, String? p2) => BejelujorFamily(
  id: id,
  treeId: 't',
  partner1Id: p1,
  partner2Id: p2,
  updatedAt: '2026-01-01T00:00:00Z',
);

BejelujorFamilyChild kid(String familyId, String personId) =>
    BejelujorFamilyChild(
      familyId: familyId,
      personId: personId,
      pedigree: BejelujorPedigree.birth,
      sortOrder: 0,
    );

BejelujorEvent birth(String id, String personId, String year) => BejelujorEvent(
  id: id,
  treeId: 't',
  personId: personId,
  type: BejelujorEventType.birth,
  dateKind: BejelujorDateKind.exact,
  dateFrom: '$year-01-01',
  updatedAt: '2026-01-01T00:00:00Z',
);

void main() {
  test('Modified Register: fokus + anak bernomor; daun tanpa section sendiri', () {
    // Udin + Siti → Ana, Budi; Ana → Cici (daun)
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'Tes',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [
        person('udin', 'Udin'),
        person('siti', 'Siti'),
        person('ana', 'Ana'),
        person('budi', 'Budi'),
        person('cici', 'Cici'),
      ],
      families: [
        fam('f1', 'udin', 'siti'),
        fam('f2', 'ana', null),
      ],
      children: [
        kid('f1', 'ana'),
        kid('f1', 'budi'),
        kid('f2', 'cici'),
      ],
      events: [
        birth('b1', 'udin', '1920'),
        birth('b2', 'ana', '1950'),
        birth('b3', 'budi', '1952'),
        birth('b4', 'cici', '1975'),
        BejelujorEvent(
          id: 'm1',
          treeId: 't',
          familyId: 'f1',
          type: BejelujorEventType.marriage,
          dateKind: BejelujorDateKind.exact,
          dateFrom: '1945-06-01',
          place: 'Sambas',
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
    );

    final md = BejelujorDescendantBook.toMarkdown(
      focusId: 'udin',
      graph: graph,
    );

    expect(md, contains('# Keturunan Udin'));
    expect(md, contains('## 1. Udin (1920-)'));
    expect(md, contains('Menikah dengan Siti'));
    expect(md, contains('di Sambas'));
    expect(md, contains('- 2. Ana (1950-)'));
    expect(md, contains('- 3. Budi (1952-)'));
    expect(md, contains('## 2. Ana (1950-)'));
    expect(md, contains('- 4. Cici (1975-)'));
    expect(md, isNot(contains('## 4. Cici')));
    // Budi daun → hanya di daftar Udin, tanpa section sendiri.
    expect(md, isNot(contains('## 3. Budi')));
  });

  test('roman helper melewati xx', () {
    expect(BejelujorRegisterNumber.romanLower(1), 'i');
    expect(BejelujorRegisterNumber.romanLower(4), 'iv');
    expect(BejelujorRegisterNumber.romanLower(21), '21');
  });
}
