import 'bejelujor_models.dart';
import 'bejelujor_person_lifespan.dart';

enum BejelujorLivingStatus { living, deceased, unknown }

/// Manual [isLiving] menang. Else: death event → deceased;
/// no death + (no birth year OR age < 100 from [now]) → living; else unknown.
BejelujorLivingStatus resolveBejelujorLiving({
  required bool? isLiving,
  required bool hasDeathEvent,
  int? birthYear,
  DateTime? now,
}) {
  if (isLiving == true) return BejelujorLivingStatus.living;
  if (isLiving == false) return BejelujorLivingStatus.deceased;
  if (hasDeathEvent) return BejelujorLivingStatus.deceased;
  if (birthYear == null) return BejelujorLivingStatus.living;
  final clock = now ?? DateTime.now();
  final age = clock.year - birthYear;
  if (age < 100) return BejelujorLivingStatus.living;
  return BejelujorLivingStatus.unknown;
}

bool bejelujorShouldMaskAsLiving(BejelujorLivingStatus s) =>
    s == BejelujorLivingStatus.living;

int? bejelujorBirthYearFromEvent(BejelujorEvent? birth) {
  if (birth == null) return null;
  return bejelujorExtractYear(birth.structuredDate.primaryIso()) ??
      bejelujorExtractYear(birth.dateText);
}

BejelujorLivingStatus resolveBejelujorPersonLiving(
  BejelujorPerson person,
  BejelujorGraphSnapshot graph, {
  DateTime? now,
  Set<String>? deathPersonIds,
}) {
  final deaths =
      deathPersonIds ??
      {
        for (final e in graph.events)
          if (e.type == BejelujorEventType.death && e.personId != null)
            e.personId!,
      };
  final birth = graph.personEvent(person.id, BejelujorEventType.birth);
  return resolveBejelujorLiving(
    isLiving: person.isLiving,
    hasDeathEvent: deaths.contains(person.id),
    birthYear: bejelujorBirthYearFromEvent(birth),
    now: now,
  );
}

/// Drop living persons (+ their person events/contacts/titles/clans links).
/// Keep families if any partner/child remains; drop fam if both partners gone
/// and no children left.
BejelujorGraphSnapshot maskBejelujorGraphForExport(
  BejelujorGraphSnapshot graph, {
  required bool includeLiving,
  DateTime? now,
}) {
  if (includeLiving) return graph;

  final deathPersonIds = {
    for (final e in graph.events)
      if (e.type == BejelujorEventType.death && e.personId != null) e.personId!,
  };

  final keptPersons = <BejelujorPerson>[
    for (final person in graph.persons)
      if (!bejelujorShouldMaskAsLiving(
        resolveBejelujorPersonLiving(
          person,
          graph,
          now: now,
          deathPersonIds: deathPersonIds,
        ),
      ))
        person,
  ];
  final keptIds = {for (final p in keptPersons) p.id};

  var children = <BejelujorFamilyChild>[
    for (final child in graph.children)
      if (keptIds.contains(child.personId)) child,
  ];
  final childFamIds = {for (final c in children) c.familyId};

  final keptFamilies = <BejelujorFamily>[];
  for (final fam in graph.families) {
    final p1 = fam.partner1Id != null && keptIds.contains(fam.partner1Id)
        ? fam.partner1Id
        : null;
    final p2 = fam.partner2Id != null && keptIds.contains(fam.partner2Id)
        ? fam.partner2Id
        : null;
    final hasKids = childFamIds.contains(fam.id);
    if (p1 == null && p2 == null && !hasKids) continue;
    keptFamilies.add(
      BejelujorFamily(
        id: fam.id,
        treeId: fam.treeId,
        partner1Id: p1,
        partner2Id: p2,
        relationStatus: fam.relationStatus,
        marriageKind: fam.marriageKind,
        updatedAt: fam.updatedAt,
      ),
    );
  }
  final keptFamIds = {for (final f in keptFamilies) f.id};
  children = [
    for (final child in children)
      if (keptFamIds.contains(child.familyId)) child,
  ];

  final events = <BejelujorEvent>[
    for (final event in graph.events)
      if ((event.personId == null || keptIds.contains(event.personId)) &&
          (event.familyId == null || keptFamIds.contains(event.familyId)))
        event,
  ];

  return BejelujorGraphSnapshot(
    tree: graph.tree,
    persons: keptPersons,
    families: keptFamilies,
    children: children,
    events: events,
    primaryPhotoByPersonId: {
      for (final entry in graph.primaryPhotoByPersonId.entries)
        if (keptIds.contains(entry.key)) entry.key: entry.value,
    },
    contacts: [
      for (final c in graph.contacts)
        if (keptIds.contains(c.personId)) c,
    ],
    appellations: [
      for (final a in graph.appellations)
        if (keptIds.contains(a.personId)) a,
    ],
    personTitles: [
      for (final t in graph.personTitles)
        if (keptIds.contains(t.personId)) t,
    ],
    clans: graph.clans,
    personClans: [
      for (final link in graph.personClans)
        if (keptIds.contains(link.personId)) link,
    ],
  );
}
