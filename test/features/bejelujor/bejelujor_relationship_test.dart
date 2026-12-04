import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_relationship.dart';

BejelujorFamily fam({
  required String id,
  String? p1,
  String? p2,
}) => BejelujorFamily(
  id: id,
  treeId: 't',
  partner1Id: p1,
  partner2Id: p2,
  updatedAt: '2026-01-01T00:00:00Z',
);

BejelujorFamilyChild kid({
  required String familyId,
  required String personId,
  BejelujorPedigree pedigree = BejelujorPedigree.birth,
}) => BejelujorFamilyChild(
  familyId: familyId,
  personId: personId,
  pedigree: pedigree,
  sortOrder: 0,
);

void main() {
  // Kakek G -- pasangan -- Nenek N
  //           \
  //     Ayah A -- pasangan -- Ibu I
  //          /                \
  //        X                   Y   (saudara)
  //                            \
  //                             C  (anak Y = keponakan X)
  //
  // Sepupu: X dan Z, Z anak saudara A (Paman P).
  group('bejelujorKinship', () {
    late List<BejelujorFamily> families;
    late List<BejelujorFamilyChild> children;

    setUp(() {
      families = [
        fam(id: 'f-gn', p1: 'G', p2: 'N'),
        fam(id: 'f-ai', p1: 'A', p2: 'I'),
        fam(id: 'f-pz', p1: 'P', p2: 'Q'),
        fam(id: 'f-y', p1: 'Y', p2: 'S'),
      ];
      children = [
        kid(familyId: 'f-gn', personId: 'A'),
        kid(familyId: 'f-gn', personId: 'P'),
        kid(familyId: 'f-ai', personId: 'X'),
        kid(familyId: 'f-ai', personId: 'Y'),
        kid(familyId: 'f-pz', personId: 'Z'),
        kid(familyId: 'f-y', personId: 'C'),
      ];
    });

    BejelujorKinship kin(String a, String b) => bejelujorKinship(
      personA: a,
      personB: b,
      families: families,
      children: children,
    );

    test('diri sendiri', () {
      final k = kin('X', 'X');
      expect(k.kind, BejelujorKinshipKind.self);
      expect(bejelujorKinshipDebugLabel(k), 'diri sendiri');
    });

    test('saudara kandung (dua ortu sama)', () {
      final k = kin('X', 'Y');
      expect(k.kind, BejelujorKinshipKind.sibling);
      expect(k.lcaId, anyOf('A', 'I'));
      expect(bejelujorKinshipDebugLabel(k), 'saudara kandung');
    });

    test('saudara seayah/seibu', () {
      // X dan H hanya berbagi A.
      families = [
        fam(id: 'f-a1', p1: 'A', p2: 'I'),
        fam(id: 'f-a2', p1: 'A', p2: 'J'),
      ];
      children = [
        kid(familyId: 'f-a1', personId: 'X'),
        kid(familyId: 'f-a2', personId: 'H'),
      ];
      final k = kin('X', 'H');
      expect(k.kind, BejelujorKinshipKind.halfSibling);
      expect(bejelujorKinshipDebugLabel(k), 'saudara seayah/seibu');
    });

    test('ayah-anak', () {
      final k = kin('A', 'X');
      expect(k.kind, BejelujorKinshipKind.ancestor);
      expect(k.upFromB, 1);
      expect(bejelujorKinshipDebugLabel(k), 'leluhur 1 gen');
    });

    test('anak-ayah (arah descendant)', () {
      final k = kin('X', 'A');
      expect(k.kind, BejelujorKinshipKind.descendant);
      expect(k.upFromA, 1);
    });

    test('sepupu 1x (misan)', () {
      final k = kin('X', 'Z');
      expect(k.kind, BejelujorKinshipKind.cousin);
      expect(k.cousinDegree, 1);
      expect(k.removed, 0);
      expect(k.lcaId, anyOf('G', 'N'));
      expect(bejelujorKinshipDebugLabel(k), 'sepupu 1x (misan)');
    });

    test('sepupu 1x sekali dihilangkan (keponakan sepupu)', () {
      // C = anak Y; Z = sepupu Y → C ke Z = cousin 1 removed 1
      final k = kin('C', 'Z');
      expect(k.kind, BejelujorKinshipKind.cousin);
      expect(k.cousinDegree, 1);
      expect(k.removed, 1);
      expect(
        bejelujorKinshipDebugLabel(k),
        'sepupu 1x (misan), 1x dihilangkan',
      );
    });

    test('tidak berkerabat', () {
      final k = kin('X', 'stranger');
      expect(k.kind, BejelujorKinshipKind.unrelated);
    });
  });
}
