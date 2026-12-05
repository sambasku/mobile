import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom7_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_parser.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  BejelujorGraphSnapshot richGraph() {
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

  test('parser baca ekstensi dari Gedcom7Exporter', () {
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
    final ged = Gedcom7Exporter().export(richGraph(), media: media);
    final draft = GedcomParser().parse(ged);
    final raden = draft.persons.firstWhere((p) => p.name == 'Raden');
    expect(raden.titles.single.title, 'Raden');
    expect(raden.titles.single.grantedBy, 'Sultan');
    expect(raden.clans.single.name, 'Sambas');
    expect(raden.clans.single.acquiredKind, BejelujorClanAcquiredKind.birth);
    expect(raden.media.single.remoteUrl, 'bejelujor/t1/m1');
    expect(draft.families.single.marriageKind, BejelujorMarriageKind.adat);
  });

  test('import round-trip tulis title clan marriage media metadata', () async {
    final db = await BejelujorDatabase.openInMemoryForTest();
    addTearDown(() => db.raw.close());
    final repo = BejelujorRepository(db);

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
    final ged = Gedcom7Exporter().export(richGraph(), media: media);
    final result = await repo.importGedcom(
      gedcom: ged,
      ownerUserId: null,
      title: 'Impor 7',
    );

    final graph = await repo.loadGraph(result.treeId);
    final raden = graph.persons.firstWhere((p) => p.name == 'Raden');
    expect(graph.personTitlesOf(raden.id).single.title, 'Raden');
    expect(graph.personTitlesOf(raden.id).single.grantedBy, 'Sultan');
    expect(graph.clansOf(raden.id).single.name, 'Sambas');
    final fam = graph.families.single;
    expect(fam.marriageKind, BejelujorMarriageKind.adat);

    final rows = await db.raw.query(
      'media',
      where: 'tree_id = ? AND remote_url = ?',
      whereArgs: [result.treeId, 'bejelujor/t1/m1'],
    );
    expect(rows, hasLength(1));
    expect(rows.first['upload_state'], 'uploaded');
  });
}
