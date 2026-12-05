import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcomx_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_event_date.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  test('GEDCOM-X JSON persons relationships sambasku extensions', () {
    const snapshot = BejelujorGraphSnapshot(
      tree: BejelujorTree(
        id: 't1',
        title: 'Keluarga Sambas',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      persons: [
        BejelujorPerson(
          id: 'p1',
          treeId: 't1',
          name: 'Raden',
          sex: BejelujorSex.male,
          updatedAt: '2026-01-01',
        ),
        BejelujorPerson(
          id: 'p2',
          treeId: 't1',
          name: 'Ani',
          sex: BejelujorSex.female,
          updatedAt: '2026-01-01',
        ),
      ],
      families: [
        BejelujorFamily(
          id: 'f1',
          treeId: 't1',
          partner1Id: 'p1',
          partner2Id: 'p2',
          marriageKind: BejelujorMarriageKind.resmi,
          updatedAt: '2026-01-01',
        ),
      ],
      children: [],
      events: [
        BejelujorEvent(
          id: 'e1',
          treeId: 't1',
          personId: 'p1',
          type: BejelujorEventType.birth,
          dateKind: BejelujorDateKind.exact,
          dateFrom: '1990-01-02',
          updatedAt: '2026-01-01',
        ),
      ],
      personTitles: [
        BejelujorPersonTitle(
          id: 'tt1',
          treeId: 't1',
          personId: 'p1',
          title: 'Raden',
          sortOrder: 0,
          updatedAt: '2026-01-01',
        ),
      ],
      clans: [
        BejelujorClan(
          id: 'c1',
          treeId: 't1',
          name: 'Sambas',
          updatedAt: '2026-01-01',
        ),
      ],
      personClans: [
        BejelujorPersonClan(
          id: 'pc1',
          treeId: 't1',
          personId: 'p1',
          clanId: 'c1',
          acquiredKind: BejelujorClanAcquiredKind.birth,
          sortOrder: 0,
          updatedAt: '2026-01-01',
        ),
      ],
    );

    final media = [
      BejelujorMedia(
        id: 'm1',
        treeId: 't1',
        personId: 'p1',
        localPath: '/tmp/a.jpg',
        isPrimary: true,
        uploadState: BejelujorMediaUploadState.uploaded,
        remoteUrl: 'bejelujor/t1/m1',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
    ];

    final raw = GedcomXExporter().export(snapshot, media: media);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    expect(json['description'], 'Keluarga Sambas');
    final persons = json['persons'] as List<dynamic>;
    expect(persons, hasLength(2));
    expect(persons.first['id'], 'p1');
    final facts = persons.first['facts'] as List<dynamic>;
    expect(facts.first['type'], 'http://gedcomx.org/Birth');

    final rels = json['relationships'] as List<dynamic>;
    expect(
      rels.any((r) => (r as Map)['type'] == 'http://gedcomx.org/Couple'),
      isTrue,
    );

    final sambasku = json['sambasku'] as Map<String, dynamic>;
    expect((sambasku['titles'] as List).first['title'], 'Raden');
    expect((sambasku['clans'] as List).first['name'], 'Sambas');
    expect((sambasku['marriageKinds'] as List).first['marriageKind'], 'resmi');
    expect((sambasku['media'] as List).first['publicId'], 'bejelujor/t1/m1');
  });
}
