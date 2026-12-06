import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom7_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

BejelujorGraphSnapshot _richSnapshot() {
  return const BejelujorGraphSnapshot(
    tree: BejelujorTree(
      id: 't1',
      title: 'Keluarga',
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
        marriageKind: BejelujorMarriageKind.adat,
        updatedAt: '2026-01-01',
      ),
    ],
    children: [],
    events: [],
    personTitles: [
      BejelujorPersonTitle(
        id: 'tt1',
        treeId: 't1',
        personId: 'p1',
        title: 'Raden',
        grantedBy: 'Sultan',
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
}

void main() {
  test('header VERS 7.0', () {
    final ged = Gedcom7Exporter(
      now: DateTime(2026, 12, 5, 8, 0, 0),
      fileName: 'x.ged',
    ).export(_richSnapshot());
    expect(ged, contains('2 VERS 7.0'));
    expect(ged, isNot(contains('2 VERS 5.5.1')));
  });

  test('ekstensi title clan marriage_kind hanya di 7', () {
    final snapshot = _richSnapshot();
    final ged7 = Gedcom7Exporter().export(snapshot);
    expect(ged7, contains('1 _SAMBASKU_TITLE Raden'));
    expect(ged7, contains('granted_by=Sultan'));
    expect(ged7, contains('1 _SAMBASKU_CLAN Sambas'));
    expect(ged7, contains('2 TYPE birth'));
    expect(ged7, contains('1 _SAMBASKU_MARRIAGE_KIND adat'));

    final ged551 = GedcomExporter().export(snapshot);
    expect(ged551, isNot(contains('_SAMBASKU_')));
  });

  test('media public_id vs http FILE', () {
    final snapshot = _richSnapshot();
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
      BejelujorMedia(
        id: 'm2',
        treeId: 't1',
        personId: 'p1',
        localPath: '/tmp/b.jpg',
        isPrimary: false,
        uploadState: BejelujorMediaUploadState.uploaded,
        remoteUrl: 'https://cdn.example.com/b.jpg',
        mime: 'image/jpeg',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      BejelujorMedia(
        id: 'm3',
        treeId: 't1',
        personId: 'p1',
        localPath: '/tmp/c.jpg',
        isPrimary: false,
        uploadState: BejelujorMediaUploadState.local,
        remoteUrl: null,
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
    ];
    final ged = Gedcom7Exporter().export(snapshot, media: media);
    expect(ged, contains('1 _SAMBASKU_PUBLIC_ID bejelujor/t1/m1'));
    expect(ged, contains('1 OBJE'));
    expect(ged, contains('2 FILE https://cdn.example.com/b.jpg'));
    expect(ged, contains('2 FORM jpg'));
    expect(ged, isNot(contains('/tmp/c.jpg')));
  });
}
