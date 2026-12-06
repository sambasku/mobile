import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_parent_couple.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_relation_infer.dart';

void main() {
  group('inferSexForRelationRole', () {
    test('ibu dan ayah', () {
      expect(
        inferSexForRelationRole(BejelujorRelationRole.mother),
        BejelujorSex.female,
      );
      expect(
        inferSexForRelationRole(BejelujorRelationRole.father),
        BejelujorSex.male,
      );
    });

    test('role ambigu null', () {
      expect(inferSexForRelationRole(BejelujorRelationRole.spouse), isNull);
      expect(inferSexForRelationRole(BejelujorRelationRole.child), isNull);
    });

    test('resolveSexForNewRelation', () {
      expect(
        resolveSexForNewRelation(role: BejelujorRelationRole.mother),
        BejelujorSex.female,
      );
      expect(
        resolveSexForNewRelation(
          role: BejelujorRelationRole.spouse,
          chosenSex: BejelujorSex.male,
        ),
        BejelujorSex.male,
      );
    });

    test('spouseRelationRolesForPicker', () {
      expect(
        spouseRelationRolesForPicker(BejelujorSex.male),
        [BejelujorRelationRole.wife],
      );
      expect(
        spouseRelationRolesForPicker(BejelujorSex.female),
        [BejelujorRelationRole.husband],
      );
      expect(
        spouseRelationRolesForPicker(BejelujorSex.unknown),
        hasLength(2),
      );
    });

    test('effectiveSexForSpousePicker dari pasangan', () {
      expect(
        effectiveSexForSpousePicker(
          BejelujorSex.unknown,
          const [BejelujorSex.female, BejelujorSex.female],
        ),
        BejelujorSex.male,
      );
      expect(
        effectiveSexForSpousePicker(BejelujorSex.male, const []),
        BejelujorSex.male,
      );
    });

    test('sexConflictsWithRole', () {
      expect(
        sexConflictsWithRole(
          BejelujorSex.male,
          BejelujorRelationRole.mother,
        ),
        isTrue,
      );
      expect(
        sexConflictsWithRole(
          BejelujorSex.unknown,
          BejelujorRelationRole.mother,
        ),
        isFalse,
      );
    });
  });

  group('bejelujorParentCoupleOptionsForChild', () {
    test('poligami: dua pasangan untuk anchor', () {
      const treeId = 't1';
      final father = BejelujorFamily(
        id: 'f1',
        treeId: treeId,
        partner1Id: 'dad',
        partner2Id: 'w1',
        updatedAt: '2020-01-01',
      );
      final father2 = BejelujorFamily(
        id: 'f2',
        treeId: treeId,
        partner1Id: 'dad',
        partner2Id: 'w2',
        updatedAt: '2020-01-01',
      );
      final kidLinkB = BejelujorFamilyChild(
        familyId: 'f2',
        personId: 'kid',
        pedigree: BejelujorPedigree.birth,
        sortOrder: 0,
      );
      final options = bejelujorParentCoupleOptionsForChild(
        'kid',
        [father, father2],
        [kidLinkB],
      );
      expect(options, hasLength(2));
      expect(options.where((o) => o.isCurrent), hasLength(1));
      expect(options.singleWhere((o) => o.isCurrent).coParentId, 'w2');
    });

    test('bejelujorChildOnWrongCouple', () {
      const treeId = 't1';
      final famA = BejelujorFamily(
        id: 'f1',
        treeId: treeId,
        partner1Id: 'dad',
        partner2Id: 'w1',
        updatedAt: '2020-01-01',
      );
      final famB = BejelujorFamily(
        id: 'f2',
        treeId: treeId,
        partner1Id: 'dad',
        partner2Id: 'w2',
        updatedAt: '2020-01-01',
      );
      final link = BejelujorFamilyChild(
        familyId: 'f2',
        personId: 'kid',
        pedigree: BejelujorPedigree.birth,
        sortOrder: 0,
      );
      expect(
        bejelujorChildOnWrongCouple(
          childId: 'kid',
          anchorParentId: 'dad',
          targetCoParentId: 'w1',
          families: [famA, famB],
          children: [link],
        ),
        isTrue,
      );
      expect(
        bejelujorChildOnWrongCouple(
          childId: 'kid',
          anchorParentId: 'dad',
          targetCoParentId: 'w2',
          families: [famA, famB],
          children: [link],
        ),
        isFalse,
      );
    });
  });
}