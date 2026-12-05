import 'bejelujor_living.dart';
import 'bejelujor_models.dart';
import 'bejelujor_person_lifespan.dart';

enum BejelujorDataHealthDim {
  name,
  dates,
  age,
  connectivity,
  privacy,
}

class BejelujorDataHealthDimScore {
  const BejelujorDataHealthDimScore({
    required this.id,
    required this.weight,
    required this.score,
  });

  final BejelujorDataHealthDim id;
  final int weight;
  final int score;
}

class BejelujorDataHealthReport {
  const BejelujorDataHealthReport({
    required this.total,
    required this.dims,
  });

  final int total;
  final List<BejelujorDataHealthDimScore> dims;
}

/// Skor kesehatan data 0–100 (MVP 5 dimensi). Pure; deterministic.
BejelujorDataHealthReport scoreBejelujorDataHealth(
  BejelujorGraphSnapshot graph, {
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  if (graph.persons.isEmpty) {
    return const BejelujorDataHealthReport(
      total: 0,
      dims: [
        BejelujorDataHealthDimScore(
          id: BejelujorDataHealthDim.name,
          weight: 25,
          score: 0,
        ),
        BejelujorDataHealthDimScore(
          id: BejelujorDataHealthDim.dates,
          weight: 25,
          score: 0,
        ),
        BejelujorDataHealthDimScore(
          id: BejelujorDataHealthDim.age,
          weight: 20,
          score: 0,
        ),
        BejelujorDataHealthDimScore(
          id: BejelujorDataHealthDim.connectivity,
          weight: 15,
          score: 0,
        ),
        BejelujorDataHealthDimScore(
          id: BejelujorDataHealthDim.privacy,
          weight: 15,
          score: 0,
        ),
      ],
    );
  }

  final nameScore = _pct(
    graph.persons.length,
    graph.persons.where((p) {
      final g = p.given?.trim() ?? '';
      final s = p.surname?.trim() ?? '';
      return g.isNotEmpty && s.isNotEmpty;
    }).length,
  );

  final dateEvents = [
    for (final e in graph.events)
      if (e.type == BejelujorEventType.birth ||
          e.type == BejelujorEventType.death ||
          e.type == BejelujorEventType.marriage)
        e,
  ];
  final datesScore = dateEvents.isEmpty
      ? 100
      : _pct(
          dateEvents.length,
          dateEvents.where(_eventHasDate).length,
        );

  final ageViolations = _countAgeViolations(graph, clock);
  final ageScore = ageViolations == 0
      ? 100
      : (100 - 25 * ageViolations).clamp(0, 100);

  final linked = <String>{
    for (final f in graph.families) ...[
      if (f.partner1Id != null) f.partner1Id!,
      if (f.partner2Id != null) f.partner2Id!,
    ],
    for (final c in graph.children) c.personId,
  };
  final connectivityScore = graph.persons.length == 1
      ? 100
      : _pct(
          graph.persons.length,
          graph.persons.where((p) => linked.contains(p.id)).length,
        );

  final deathIds = {
    for (final e in graph.events)
      if (e.type == BejelujorEventType.death && e.personId != null) e.personId!,
  };
  final privacyScore = _pct(
    graph.persons.length,
    graph.persons.where((p) {
      final status = resolveBejelujorPersonLiving(
        p,
        graph,
        now: clock,
        deathPersonIds: deathIds,
      );
      return status != BejelujorLivingStatus.unknown;
    }).length,
  );

  final dims = [
    BejelujorDataHealthDimScore(
      id: BejelujorDataHealthDim.name,
      weight: 25,
      score: nameScore,
    ),
    BejelujorDataHealthDimScore(
      id: BejelujorDataHealthDim.dates,
      weight: 25,
      score: datesScore,
    ),
    BejelujorDataHealthDimScore(
      id: BejelujorDataHealthDim.age,
      weight: 20,
      score: ageScore,
    ),
    BejelujorDataHealthDimScore(
      id: BejelujorDataHealthDim.connectivity,
      weight: 15,
      score: connectivityScore,
    ),
    BejelujorDataHealthDimScore(
      id: BejelujorDataHealthDim.privacy,
      weight: 15,
      score: privacyScore,
    ),
  ];

  var weighted = 0.0;
  var weightSum = 0;
  for (final d in dims) {
    weighted += d.score * d.weight;
    weightSum += d.weight;
  }
  final total = weightSum == 0 ? 0 : (weighted / weightSum).round().clamp(0, 100);

  return BejelujorDataHealthReport(total: total, dims: dims);
}

bool _eventHasDate(BejelujorEvent e) {
  final from = e.dateFrom?.trim() ?? '';
  if (from.isNotEmpty) return true;
  final text = e.dateText?.trim() ?? '';
  return text.isNotEmpty;
}

int _pct(int total, int good) {
  if (total <= 0) return 0;
  return ((good * 100) / total).round().clamp(0, 100);
}

int _countAgeViolations(BejelujorGraphSnapshot graph, DateTime now) {
  var count = 0;
  final birthYear = <String, int>{};
  final deathYear = <String, int>{};

  for (final p in graph.persons) {
    final birth = graph.personEvent(p.id, BejelujorEventType.birth);
    final death = graph.personEvent(p.id, BejelujorEventType.death);
    final by = bejelujorBirthYearFromEvent(birth);
    final dy = death == null
        ? null
        : (bejelujorExtractYear(death.structuredDate.primaryIso()) ??
              bejelujorExtractYear(death.dateText));
    if (by != null) birthYear[p.id] = by;
    if (dy != null) deathYear[p.id] = dy;

    if (by != null && dy != null && dy < by) count++;
    if (by != null) {
      final end = dy ?? (p.isLiving == false ? null : now.year);
      if (end != null) {
        final age = end - by;
        if (age > 120) count++;
      }
    }
  }

  for (final f in graph.families) {
    final parentIds = [
      if (f.partner1Id != null) f.partner1Id!,
      if (f.partner2Id != null) f.partner2Id!,
    ];
    for (final link in graph.children.where((c) => c.familyId == f.id)) {
      final childY = birthYear[link.personId];
      if (childY == null) continue;
      for (final parentId in parentIds) {
        final parentY = birthYear[parentId];
        if (parentY != null && parentY > childY) count++;
      }
    }
  }
  return count;
}
