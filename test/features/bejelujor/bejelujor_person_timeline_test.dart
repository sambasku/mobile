import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_person_timeline.dart';

BejelujorPerson person(String id, String name) => BejelujorPerson(
  id: id,
  treeId: 't',
  name: name,
  sex: BejelujorSex.male,
  updatedAt: '2026-01-01T00:00:00Z',
);

BejelujorEvent ev({
  required String id,
  String? personId,
  String? familyId,
  required BejelujorEventType type,
  String? from,
  String? place,
}) => BejelujorEvent(
  id: id,
  treeId: 't',
  personId: personId,
  familyId: familyId,
  type: type,
  dateKind: from == null ? null : BejelujorDateKind.exact,
  dateFrom: from,
  place: place,
  updatedAt: '2026-01-01T00:00:00Z',
);

BejelujorMedia media({
  required String id,
  required String personId,
  String? takenAt,
  String? caption,
}) => BejelujorMedia(
  id: id,
  treeId: 't',
  personId: personId,
  localPath: '/tmp/$id.jpg',
  isPrimary: false,
  caption: caption,
  takenAt: takenAt,
  takenKind: takenAt == null ? null : BejelujorDateKind.exact,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
);

void main() {
  test('urut kronologis: lahir → nikah → foto → wafat', () {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'Tes',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person('u', 'Udin'), person('s', 'Siti')],
      families: [
        BejelujorFamily(
          id: 'f1',
          treeId: 't',
          partner1Id: 'u',
          partner2Id: 's',
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
      children: const [],
      events: [
        ev(
          id: 'd',
          personId: 'u',
          type: BejelujorEventType.death,
          from: '1980-01-01',
        ),
        ev(
          id: 'b',
          personId: 'u',
          type: BejelujorEventType.birth,
          from: '1920-05-01',
          place: 'Sambas',
        ),
        ev(
          id: 'm',
          familyId: 'f1',
          type: BejelujorEventType.marriage,
          from: '1945-06-01',
          place: 'Pontianak',
        ),
      ],
    );

    final items = bejelujorPersonTimeline(
      personId: 'u',
      graph: graph,
      media: [
        media(id: 'p1', personId: 'u', takenAt: '1960-01-01', caption: 'Resepsi'),
      ],
    );

    expect(items.map((e) => e.kind), [
      BejelujorTimelineKind.birth,
      BejelujorTimelineKind.marriage,
      BejelujorTimelineKind.photo,
      BejelujorTimelineKind.death,
    ]);
    expect(items.first.placeLabel, 'Sambas');
    expect(items[1].relatedPersonId, 's');
    expect(items[2].caption, 'Resepsi');
    expect(items.first.ageAtEventYears, isNull);
  });

  test('usia saat event dihitung dari lahir ISO', () {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'Tes',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person('u', 'Udin'), person('s', 'Siti')],
      families: [
        BejelujorFamily(
          id: 'f1',
          treeId: 't',
          partner1Id: 'u',
          partner2Id: 's',
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
      children: const [],
      events: [
        ev(
          id: 'b',
          personId: 'u',
          type: BejelujorEventType.birth,
          from: '1920-01-01',
        ),
        ev(
          id: 'm',
          familyId: 'f1',
          type: BejelujorEventType.marriage,
          from: '1945-01-01',
        ),
      ],
    );

    final items = bejelujorPersonTimeline(personId: 'u', graph: graph, media: []);
    final marriage = items.singleWhere(
      (e) => e.kind == BejelujorTimelineKind.marriage,
    );
    expect(marriage.ageAtEventYears, 25);
  });

  test('tanpa tanggal tetap muncul di akhir', () {
    final graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't',
        title: 'Tes',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person('u', 'Udin')],
      families: const [],
      children: const [],
      events: [
        ev(id: 'b', personId: 'u', type: BejelujorEventType.birth),
      ],
    );
    final items = bejelujorPersonTimeline(
      personId: 'u',
      graph: graph,
      media: [media(id: 'p1', personId: 'u')],
    );
    expect(items.last.kind, BejelujorTimelineKind.photo);
    expect(items.first.kind, BejelujorTimelineKind.birth);
  });
}
