import 'bejelujor_models.dart';

class BejelujorMergeCandidate {
  const BejelujorMergeCandidate({
    required this.a,
    required this.b,
    required this.score,
  });

  final BejelujorPerson a;
  final BejelujorPerson b;
  final int score;
}

String _normName(BejelujorPerson p) {
  final raw = p.structuredName
      .formatDisplay(unknown: p.name ?? '')
      .trim()
      .toLowerCase();
  return raw.replaceAll(RegExp(r'\s+'), ' ');
}

String? _birthYear(BejelujorGraphSnapshot graph, String personId) {
  final e = graph.personEvent(personId, BejelujorEventType.birth);
  if (e == null) return null;
  final from = e.dateFrom ?? e.dateText;
  if (from == null || from.length < 4) return null;
  return from.substring(0, 4);
}

Set<String> _parentIds(BejelujorGraphSnapshot graph, String personId) {
  final out = <String>{};
  for (final link in graph.children) {
    if (link.personId != personId) continue;
    BejelujorFamily? fam;
    for (final f in graph.families) {
      if (f.id == link.familyId) {
        fam = f;
        break;
      }
    }
    if (fam == null) continue;
    if (fam.partner1Id != null) out.add(fam.partner1Id!);
    if (fam.partner2Id != null) out.add(fam.partner2Id!);
  }
  return out;
}

/// Skor 0–100. Threshold rekomendasi ≥ 70.
int mergeScore(
  BejelujorGraphSnapshot graph,
  BejelujorPerson a,
  BejelujorPerson b,
) {
  var score = 0;
  final na = _normName(a);
  final nb = _normName(b);
  if (na.isNotEmpty && nb.isNotEmpty) {
    if (na == nb) {
      score += 40;
    } else if (na.contains(nb) || nb.contains(na)) {
      score += 25;
    }
  }
  final ya = _birthYear(graph, a.id);
  final yb = _birthYear(graph, b.id);
  if (ya != null && ya == yb) score += 30;
  final pa = _parentIds(graph, a.id);
  final pb = _parentIds(graph, b.id);
  if (pa.isNotEmpty && pb.isNotEmpty && pa.intersection(pb).isNotEmpty) {
    score += 30;
  }
  return score;
}

List<BejelujorMergeCandidate> findMergeCandidates(
  BejelujorGraphSnapshot graph, {
  int minScore = 70,
}) {
  final people = graph.persons;
  final out = <BejelujorMergeCandidate>[];
  for (var i = 0; i < people.length; i++) {
    for (var j = i + 1; j < people.length; j++) {
      final a = people[i];
      final b = people[j];
      final score = mergeScore(graph, a, b);
      if (score >= minScore) {
        out.add(BejelujorMergeCandidate(a: a, b: b, score: score));
      }
    }
  }
  out.sort((x, y) => y.score.compareTo(x.score));
  return out;
}

Map<String, Object?> personFieldsMap(BejelujorPerson p) => {
  'name': p.name,
  'given': p.given,
  'surname': p.surname,
  'prefix': p.prefix,
  'suffix': p.suffix,
  'nickname': p.nickname,
  'sex': p.sex.wire,
  'is_living': p.isLiving == null ? null : (p.isLiving! ? 1 : 0),
  'notes': p.notes,
};
