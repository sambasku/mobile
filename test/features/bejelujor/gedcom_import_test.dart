import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_exporter.dart';
import 'package:sambasku_mobile/features/bejelujor/data/gedcom_parser.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('parser', () {
    test('nama GEDCOM, CONT, dan tag asing', () {
      final draft = GedcomParser().parse('''
0 HEAD
1 CHAR UTF-8
0 @I1@ INDI
1 NAME Ayu /Binti/
2 CONT Sambas
1 SEX F
1 NOTE rahasia
1 OBJE
2 FILE C:\\\\foto.jpg
1 BIRT
2 DATE 1 JAN 1990
2 PLAC Sambas
1 PHON 0812
0 TRLR
''');
      final person = draft.persons.single;
      expect(person.name, 'Ayu Binti Sambas');
      expect(person.sex, BejelujorSex.female);
      expect(person.birthDate, '1 JAN 1990');
      expect(person.birthPlace, 'Sambas');
      expect(person.contacts.single.value, '0812');
    });

    test('_MSTAT former menandai perkawinan selesai', () {
      final draft = GedcomParser().parse('''
0 HEAD
1 CHAR UTF-8
0 @I1@ INDI
1 NAME Sukarni
1 SEX M
0 @I2@ INDI
1 NAME Nurjanah
1 SEX F
0 @F@ FAM
1 HUSB @I1@
1 WIFE @I2@
1 MARR
1 _MSTAT former
0 TRLR
''');
      expect(draft.families.single.divorced, isTrue);

      final current = GedcomParser().parse('''
0 HEAD
1 CHAR UTF-8
0 @I1@ INDI
1 NAME Komar
1 SEX M
0 @I2@ INDI
1 NAME Nurjanah
1 SEX F
0 @F@ FAM
1 HUSB @I1@
1 WIFE @I2@
1 _MSTAT current
0 TRLR
''');
      expect(current.families.single.divorced, isFalse);
    });

    test('Unknown dan BOM jadi nama kosong', () {
      final draft = GedcomParser().parse(
        '\uFEFF0 @I1@ INDI\r\n1 NAME Unknown\r\n1 SEX U\r\n',
      );
      expect(draft.persons.single.name, isNull);
    });

    test('CHAR ANSI dari Family Tree Maker diterima', () {
      final draft = GedcomParser().parse('''
0 HEAD
1 CHAR ANSI
0 @I1@ INDI
1 NAME Harry /Potter/
1 SEX M
1 ALIA The Boy Who Lived
1 EVEN A Squib
2 TYPE Note
0 TRLR
''');
      final person = draft.persons.single;
      expect(person.name, 'Harry Potter');
      expect(person.notes, contains('The Boy Who Lived'));
      expect(person.notes, contains('Note: A Squib'));
    });

    test('CHAR ANSEL ditolak', () {
      expect(
        () => GedcomParser().parse(
          '0 HEAD\n1 CHAR ANSEL\n0 @I1@ INDI\n1 NAME A\n',
        ),
        throwsA(
          isA<GedcomImportException>().having((e) => e.code, 'code', 'charset'),
        ),
      );
    });

    test('tanpa orang ditolak', () {
      expect(
        () => GedcomParser().parse('0 HEAD\n1 CHAR UTF-8\n0 TRLR\n'),
        throwsA(
          isA<GedcomImportException>().having((e) => e.code, 'code', 'empty'),
        ),
      );
    });

    test('lebih dari 2000 orang ditolak', () {
      final buf = StringBuffer('0 HEAD\n1 CHAR UTF-8\n');
      for (var i = 0; i < kGedcomImportMaxIndividuals + 1; i++) {
        buf
          ..writeln('0 @I$i@ INDI')
          ..writeln('1 NAME Orang $i')
          ..writeln('1 SEX U');
      }
      expect(
        () => GedcomParser().parse(buf.toString()),
        throwsA(
          isA<GedcomImportException>().having(
            (e) => e.code,
            'code',
            'too_large',
          ),
        ),
      );
    });
  });

  group('impor ke database', () {
    late BejelujorDatabase db;
    late BejelujorRepository repo;

    setUp(() async {
      db = await BejelujorDatabase.openInMemoryForTest();
      repo = BejelujorRepository(db);
    });

    tearDown(() async {
      await db.raw.close();
    });

    test('putaran export lalu impor', () async {
      final source = await repo.createTree(
        title: 'Asal',
        ownerUserId: null,
        firstPersonName: 'Randi',
        firstPersonSex: BejelujorSex.male,
      );
      final graph = await repo.loadGraph(source.id);
      final husband = graph.persons.single;
      await repo.upsertPersonEvent(
        treeId: source.id,
        personId: husband.id,
        type: BejelujorEventType.birth,
        dateText: '2 FEB 1980',
        place: 'Sambas',
      );
      final wife = (await repo.addRelation(
        treeId: source.id,
        fromPersonId: husband.id,
        role: BejelujorRelationRole.wife,
        newPersonName: 'Ani',
        newPersonSex: BejelujorSex.female,
      )).person;
      await repo.setCoupleMarriage(
        treeId: source.id,
        personA: husband.id,
        personB: wife.id,
        dateText: '3 MAR 2005',
        place: 'Singkawang',
      );
      await repo.addRelation(
        treeId: source.id,
        fromPersonId: husband.id,
        role: BejelujorRelationRole.son,
        newPersonName: 'Budi',
        newPersonSex: BejelujorSex.male,
        coParentId: wife.id,
      );
      await repo.replacePersonContacts(
        treeId: source.id,
        personId: husband.id,
        contacts: [(kind: BejelujorContactKind.phone, value: '0812')],
      );
      final exported = GedcomExporter().export(await repo.loadGraph(source.id));

      final result = await repo.importGedcom(
        gedcom: exported,
        ownerUserId: null,
        title: 'Salinan',
      );
      final copy = await repo.loadGraph(result.treeId);
      expect(result.personsAdded, 3);
      expect(copy.persons.map((p) => p.name).toSet(), {'Randi', 'Ani', 'Budi'});
      final randi = copy.persons.firstWhere((p) => p.name == 'Randi');
      final budi = copy.persons.firstWhere((p) => p.name == 'Budi');
      final parents = copy.families.where(
        (f) => f.partner1Id == randi.id || f.partner2Id == randi.id,
      );
      expect(parents, isNotEmpty);
      expect(copy.children.any((c) => c.personId == budi.id), isTrue);
      expect(
        copy.events.any(
          (e) =>
              e.type == BejelujorEventType.marriage &&
              e.dateText == '3 MAR 2005',
        ),
        isTrue,
      );
      expect(copy.contactsOf(randi.id).single.value, '0812');
      expect(copy.tree.focalPersonId, isNotNull);
    });

    test('nama dan tanggal lahir sama digabung, nama saja tidak', () async {
      const ged = '''
0 HEAD
1 CHAR UTF-8
0 @A@ INDI
1 NAME Ali
1 SEX M
1 BIRT
2 DATE 1 JAN 2000
0 @B@ INDI
1 NAME Ali
1 SEX M
1 BIRT
2 DATE 1 JAN 2000
0 @C@ INDI
1 NAME Ali
1 SEX M
0 TRLR
''';
      final result = await repo.importGedcom(
        gedcom: ged,
        ownerUserId: null,
        title: 'Ali',
      );
      final graph = await repo.loadGraph(result.treeId);
      expect(result.personsAdded, 2);
      expect(result.personsMerged, 1);
      expect(graph.persons.where((p) => p.name == 'Ali'), hasLength(2));
    });

    test('siklus dan anak di dua pasangan dilewati', () async {
      const ged = '''
0 HEAD
1 CHAR UTF-8
0 @A@ INDI
1 NAME Ayah
1 SEX M
0 @B@ INDI
1 NAME Anak
1 SEX M
0 @C@ INDI
1 NAME Ibu
1 SEX F
0 @D@ INDI
1 NAME Ibu Lain
1 SEX F
0 @F1@ FAM
1 HUSB @A@
1 WIFE @C@
1 CHIL @B@
0 @F2@ FAM
1 HUSB @B@
1 CHIL @A@
0 @F3@ FAM
1 HUSB @A@
1 WIFE @D@
1 CHIL @B@
0 TRLR
''';
      final result = await repo.importGedcom(gedcom: ged, ownerUserId: null);
      final graph = await repo.loadGraph(result.treeId);
      final ayah = graph.persons.firstWhere((p) => p.name == 'Ayah');
      final anak = graph.persons.firstWhere((p) => p.name == 'Anak');
      final childLinks = graph.children.where((c) => c.personId == anak.id);
      expect(childLinks, hasLength(1));
      expect(graph.children.any((c) => c.personId == ayah.id), isFalse);
      expect(result.linksSkipped, greaterThan(0));
    });

    test(
      'DIV menandai bercerai dan tidak menimpa nikah yang sudah ada',
      () async {
        const first = '''
0 HEAD
1 CHAR UTF-8
0 @A@ INDI
1 NAME Dedi
1 SEX M
1 BIRT
2 DATE 1 JAN 1970
0 @B@ INDI
1 NAME Dina
1 SEX F
1 BIRT
2 DATE 2 FEB 1972
0 @F@ FAM
1 HUSB @A@
1 WIFE @B@
1 MARR
2 DATE 3 MAR 1995
2 PLAC Sambas
0 TRLR
''';
        final created = await repo.importGedcom(
          gedcom: first,
          ownerUserId: null,
          title: 'Dedi',
        );
        const again = '''
0 HEAD
1 CHAR UTF-8
0 @A@ INDI
1 NAME Dedi
1 SEX M
1 BIRT
2 DATE 1 JAN 1970
0 @B@ INDI
1 NAME Dina
1 SEX F
1 BIRT
2 DATE 2 FEB 1972
0 @F@ FAM
1 HUSB @A@
1 WIFE @B@
1 MARR
2 DATE 9 SEP 2001
1 DIV Y
0 TRLR
''';
        final againResult = await repo.importGedcom(
          gedcom: again,
          ownerUserId: null,
          intoTreeId: created.treeId,
        );
        final graph = await repo.loadGraph(created.treeId);
        expect(againResult.personsAdded, 0);
        expect(againResult.personsMerged, 2);
        expect(graph.persons, hasLength(2));
        expect(graph.families.single.divorced, isTrue);
        expect(
          graph.events
              .singleWhere((e) => e.type == BejelujorEventType.marriage)
              .dateText,
          '3 MAR 1995',
        );
      },
    );

    test('export bercerai lalu impor tetap bercerai', () async {
      final source = await repo.createTree(
        title: 'Asal',
        ownerUserId: null,
        firstPersonName: 'Randi',
        firstPersonSex: BejelujorSex.male,
      );
      final husband = (await repo.loadGraph(source.id)).persons.single;
      final wife = (await repo.addRelation(
        treeId: source.id,
        fromPersonId: husband.id,
        role: BejelujorRelationRole.wife,
        newPersonName: 'Ani',
        newPersonSex: BejelujorSex.female,
      )).person;
      await repo.setCoupleDivorced(
        treeId: source.id,
        personA: husband.id,
        personB: wife.id,
        divorced: true,
      );
      final ged = GedcomExporter().export(await repo.loadGraph(source.id));
      expect(ged, contains('1 DIV'));

      final imported = await repo.importGedcom(
        gedcom: ged,
        ownerUserId: null,
        title: 'Salinan',
      );
      final copy = await repo.loadGraph(imported.treeId);
      final couple = copy.families.where(
        (f) => f.partner1Id != null && f.partner2Id != null,
      );
      expect(couple.single.divorced, isTrue);
    });

    test('file Harry Potter.ged masuk utuh', () async {
      final file = File('test/features/bejelujor/fixtures/harry_potter.ged');
      final ged = file.readAsStringSync();
      final result = await repo.importGedcom(
        gedcom: ged,
        ownerUserId: null,
        title: 'Harry Potter',
      );
      final graph = await repo.loadGraph(result.treeId);
      expect(result.personsAdded, 114);
      expect(result.personsMerged, 0);
      expect(result.linksSkipped, 0);
      expect(graph.families, hasLength(42));

      final harry = graph.persons.singleWhere((p) => p.name == 'Harry Potter');
      expect(harry.sex, BejelujorSex.male);
      final link = graph.children.singleWhere((c) => c.personId == harry.id);
      final family = graph.families.singleWhere((f) => f.id == link.familyId);
      final parentNames = {
        for (final id in [family.partner1Id, family.partner2Id])
          if (id != null) graph.persons.singleWhere((p) => p.id == id).name,
      };
      expect(parentNames, {'James Potter', 'Lilly Evan'});
      expect(
        graph.events.any(
          (e) => e.type == BejelujorEventType.birth && e.dateText == '1884',
        ),
        isTrue,
      );
      expect(
        graph.persons.any((p) => p.notes?.contains('Cissy') ?? false),
        isTrue,
      );
      expect(
        graph.persons.any((p) => p.notes?.contains('A Squib') ?? false),
        isTrue,
      );
    });

    test('PEDI adopted tersimpan', () async {
      const ged = '''
0 HEAD
1 CHAR UTF-8
0 @A@ INDI
1 NAME Wati
1 SEX F
0 @B@ INDI
1 NAME Raka
1 SEX M
0 @F@ FAM
1 WIFE @A@
1 CHIL @B@
2 PEDI adopted
0 TRLR
''';
      final result = await repo.importGedcom(gedcom: ged, ownerUserId: null);
      final graph = await repo.loadGraph(result.treeId);
      expect(graph.children.single.pedigree, BejelujorPedigree.adopted);
    });
  });
}
