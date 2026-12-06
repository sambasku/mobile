import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_share_filename.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_transfer_format.dart';

void main() {
  test('header mengikuti susunan MyFamilyTree', () {
    const snapshot = BejelujorGraphSnapshot(
      tree: BejelujorTree(
        id: 't1',
        title: 'Keluarga',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ),
      persons: [],
      families: [],
      children: [],
      events: [],
    );

    final ged = GedcomExporter(
      now: DateTime(2026, 12, 2, 15, 50, 11, 42),
      fileName: 'Keluarga_ibnu_ab12cd34.ged',
    ).export(snapshot);

    expect(
      ged,
      startsWith(
        '0 HEAD\n'
        '1 GEDC\n'
        '2 VERS 5.5.1\n'
        '2 FORM LINEAGE-LINKED\n'
        '1 CHAR UTF-8\n'
        '1 DEST SambasKu\n'
        '1 SOUR SambasKu\n'
        '2 VERS 1.0.0\n'
        '2 NAME SambasKu\n'
        '2 CORP SambasKu\n'
        '1 SUBM @U@\n'
        '1 DATE 2 DEC 2026\n'
        '2 TIME 15:50:11.042\n'
        '1 LANG Indonesia\n'
        '1 FILE Keluarga_ibnu_ab12cd34.ged\n'
        '0 @U@ SUBM\n'
        '1 NAME SambasKu\n',
      ),
    );
  });

  test('export nama kosong jadi Unknown', () {
    const snapshot = BejelujorGraphSnapshot(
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
          name: null,
          sex: BejelujorSex.unknown,
          updatedAt: '2026-01-01',
        ),
      ],
      families: [],
      children: [],
      events: [],
    );

    final ged = GedcomExporter().export(snapshot);
    expect(ged, contains('1 NAME Unknown'));
    expect(ged, contains('1 CHAR UTF-8'));
  });

  test('export kontak standar, sosmed dilewati', () {
    const snapshot = BejelujorGraphSnapshot(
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
          name: 'Ayu',
          sex: BejelujorSex.female,
          updatedAt: '2026-01-01',
        ),
      ],
      families: [],
      children: [],
      events: [],
      contacts: [
        BejelujorContact(
          id: 'c1',
          treeId: 't1',
          personId: 'p1',
          kind: BejelujorContactKind.phone,
          value: '0812',
          sortOrder: 0,
          updatedAt: '2026-01-01',
        ),
        BejelujorContact(
          id: 'c2',
          treeId: 't1',
          personId: 'p1',
          kind: BejelujorContactKind.email,
          value: 'ayu@example.com',
          sortOrder: 1,
          updatedAt: '2026-01-01',
        ),
        BejelujorContact(
          id: 'c3',
          treeId: 't1',
          personId: 'p1',
          kind: BejelujorContactKind.instagram,
          value: '@ayu',
          sortOrder: 2,
          updatedAt: '2026-01-01',
        ),
      ],
    );

    final ged = GedcomExporter().export(snapshot);
    expect(ged, contains('1 PHON 0812'));
    expect(ged, contains('1 EMAIL ayu@example.com'));
    expect(ged, isNot(contains('@ayu')));
  });

  test('pasangan bercerai menulis DIV, yang masih menikah tidak', () {
    const snapshot = BejelujorGraphSnapshot(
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
          name: 'Randi',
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
        BejelujorPerson(
          id: 'p3',
          treeId: 't1',
          name: 'Budi',
          sex: BejelujorSex.male,
          updatedAt: '2026-01-01',
        ),
      ],
      families: [
        BejelujorFamily(
          id: 'f_divorced',
          treeId: 't1',
          partner1Id: 'p1',
          partner2Id: 'p2',
          relationStatus: 'divorced',
          updatedAt: '2026-01-01',
        ),
        BejelujorFamily(
          id: 'f_married',
          treeId: 't1',
          partner1Id: 'p1',
          partner2Id: 'p3',
          updatedAt: '2026-01-01',
        ),
      ],
      children: [],
      events: [],
    );

    final ged = GedcomExporter().export(snapshot);
    final divorced = ged.split('0 @f_married@ FAM').first;
    final married = ged.split('0 @f_married@ FAM').last;
    expect(divorced, contains('1 DIV'));
    expect(married, isNot(contains('1 DIV')));
  });

  test('nama file share: silsilah, username, hash', () {
    expect(
      bejelujorGedcomShareFileName(
        treeTitle: 'Keluarga Potter',
        username: 'ibnu',
        hash: 'ab12cd34',
      ),
      'Keluarga_Potter_ibnu_ab12cd34.ged',
    );
    expect(
      bejelujorGedcomShareFileName(
        treeTitle: '  ',
        username: null,
        hash: 'ab12cd34',
      ),
      'silsilah_tamu_ab12cd34.ged',
    );
    expect(
      bejelujorGedcomShareFileName(
        treeTitle: r'A/B:C',
        username: 'ana',
        hash: 'ff00',
      ),
      'A_B_C_ana_ff00.ged',
    );
    expect(
      bejelujorGedcomShareFileName(
        treeTitle: 'Keluarga',
        username: 'ibnu',
        hash: 'ab12cd34',
        format: BejelujorTransferFormat.gedjson,
      ),
      'Keluarga_ibnu_ab12cd34.json',
    );
  });
}
