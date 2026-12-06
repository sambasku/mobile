import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_living.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  final now = DateTime(2026, 12, 5);

  group('resolveBejelujorLiving', () {
    test('manual true/false wins', () {
      expect(
        resolveBejelujorLiving(
          isLiving: true,
          hasDeathEvent: true,
          birthYear: 1800,
          now: now,
        ),
        BejelujorLivingStatus.living,
      );
      expect(
        resolveBejelujorLiving(
          isLiving: false,
          hasDeathEvent: false,
          birthYear: 2000,
          now: now,
        ),
        BejelujorLivingStatus.deceased,
      );
    });

    test('death → deceased', () {
      expect(
        resolveBejelujorLiving(
          isLiving: null,
          hasDeathEvent: true,
          birthYear: 1950,
          now: now,
        ),
        BejelujorLivingStatus.deceased,
      );
    });

    test('no death, birth 30 years ago → living', () {
      expect(
        resolveBejelujorLiving(
          isLiving: null,
          hasDeathEvent: false,
          birthYear: now.year - 30,
          now: now,
        ),
        BejelujorLivingStatus.living,
      );
    });

    test('no death, birth 120 years ago → unknown', () {
      expect(
        resolveBejelujorLiving(
          isLiving: null,
          hasDeathEvent: false,
          birthYear: now.year - 120,
          now: now,
        ),
        BejelujorLivingStatus.unknown,
      );
    });

    test('no death, no birth → living (privacy-safe)', () {
      expect(
        resolveBejelujorLiving(
          isLiving: null,
          hasDeathEvent: false,
          birthYear: null,
          now: now,
        ),
        BejelujorLivingStatus.living,
      );
    });
  });

  group('maskBejelujorGraphForExport', () {
    BejelujorGraphSnapshot snapshot({
      required List<BejelujorPerson> persons,
      List<BejelujorEvent> events = const [],
      List<BejelujorFamily> families = const [],
      List<BejelujorFamilyChild> children = const [],
    }) {
      return BejelujorGraphSnapshot(
        tree: const BejelujorTree(
          id: 't1',
          title: 'Keluarga',
          createdAt: '2026-01-01',
          updatedAt: '2026-01-01',
        ),
        persons: persons,
        families: families,
        children: children,
        events: events,
      );
    }

    BejelujorPerson person(
      String id, {
      bool? isLiving,
      String name = 'X',
    }) {
      return BejelujorPerson(
        id: id,
        treeId: 't1',
        name: name,
        sex: BejelujorSex.unknown,
        isLiving: isLiving,
        updatedAt: '2026-01-01',
      );
    }

    test('living person absent when includeLiving false; present when true', () {
      final graph = snapshot(
        persons: [
          person('alive', name: 'Hidup'),
          person('dead', isLiving: false, name: 'Wafat'),
        ],
        events: [
          BejelujorEvent(
            id: 'e1',
            treeId: 't1',
            personId: 'alive',
            type: BejelujorEventType.birth,
            dateFrom: '${now.year - 30}-01-01',
            dateKind: BejelujorDateKind.exact,
            updatedAt: '2026-01-01',
          ),
        ],
      );

      final masked = maskBejelujorGraphForExport(
        graph,
        includeLiving: false,
        now: now,
      );
      expect(masked.persons.map((p) => p.id), ['dead']);

      final full = maskBejelujorGraphForExport(
        graph,
        includeLiving: true,
        now: now,
      );
      expect(full.persons.map((p) => p.id).toSet(), {'alive', 'dead'});
    });

    test('drops living person events and keeps family with remaining partner', () {
      final graph = snapshot(
        persons: [
          person('alive', name: 'Hidup'),
          person('dead', isLiving: false, name: 'Wafat'),
        ],
        families: const [
          BejelujorFamily(
            id: 'f1',
            treeId: 't1',
            partner1Id: 'alive',
            partner2Id: 'dead',
            updatedAt: '2026-01-01',
          ),
        ],
        events: [
          BejelujorEvent(
            id: 'e-alive',
            treeId: 't1',
            personId: 'alive',
            type: BejelujorEventType.birth,
            dateFrom: '${now.year - 40}-01-01',
            dateKind: BejelujorDateKind.exact,
            updatedAt: '2026-01-01',
          ),
          BejelujorEvent(
            id: 'e-dead',
            treeId: 't1',
            personId: 'dead',
            type: BejelujorEventType.death,
            dateFrom: '2020-01-01',
            dateKind: BejelujorDateKind.exact,
            updatedAt: '2026-01-01',
          ),
        ],
      );

      final masked = maskBejelujorGraphForExport(
        graph,
        includeLiving: false,
        now: now,
      );
      expect(masked.persons.map((p) => p.id), ['dead']);
      expect(masked.families, hasLength(1));
      expect(masked.families.single.partner1Id, isNull);
      expect(masked.families.single.partner2Id, 'dead');
      expect(masked.events.map((e) => e.id), ['e-dead']);
    });
  });
}
