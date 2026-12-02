import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_graph_rules.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

BejelujorFamily _fam(String id, String? p1, String? p2) => BejelujorFamily(
  id: id,
  treeId: 't',
  partner1Id: p1,
  partner2Id: p2,
  updatedAt: '',
);

BejelujorFamilyChild _child(String fam, String person) => BejelujorFamilyChild(
  familyId: fam,
  personId: person,
  pedigree: BejelujorPedigree.birth,
  sortOrder: 0,
);

void main() {
  test('solo-father child moves into couple family with sibling', () {
    final plan = bejelujorPlanChildLinks(
      [_fam('solo', 'jokol', null), _fam('couple', 'jokol', 'ibu')],
      [_child('couple', 'badol'), _child('solo', 'bidol')],
    );

    expect(plan.add.map((a) => '${a.familyId}|${a.personId}'), [
      'couple|bidol',
    ]);
    expect(plan.drop.map((d) => '${d.familyId}|${d.personId}'), ['solo|bidol']);
    expect(
      plan.keep.where((k) => k.personId == 'bidol').map((k) => k.familyId),
      ['couple'],
    );
  });

  test('two solo families of same father merge into one', () {
    final plan = bejelujorPlanChildLinks(
      [_fam('a', 'jokol', null), _fam('b', 'jokol', null)],
      [_child('a', 'badol'), _child('a', 'kakak'), _child('b', 'bidol')],
    );

    expect(plan.add.map((a) => '${a.familyId}|${a.personId}'), ['a|bidol']);
    expect(plan.drop.map((d) => '${d.familyId}|${d.personId}'), ['b|bidol']);
  });

  test('different marriage link is kept', () {
    final plan = bejelujorPlanChildLinks(
      [_fam('couple1', 'jokol', 'ibu1'), _fam('couple2', 'jokol', 'ibu2')],
      [
        _child('couple1', 'anak1'),
        _child('couple2', 'anak1'),
        _child('couple2', 'anak2'),
      ],
    );

    expect(plan.drop, isEmpty);
    expect(plan.add, isEmpty);
  });

  test('solo child stays put when the parent has two marriages', () {
    final plan = bejelujorPlanChildLinks(
      [
        _fam('solo', 'candra', null),
        _fam('m1', 'candra', 'rara'),
        _fam('m2', 'candra', 'istri'),
      ],
      [_child('m1', 'a1'), _child('solo', 'anakbaru')],
    );

    expect(plan.add, isEmpty);
    expect(plan.drop, isEmpty);
    expect(
      plan.keep.where((k) => k.personId == 'anakbaru').map((k) => k.familyId),
      ['solo'],
    );
  });
}
