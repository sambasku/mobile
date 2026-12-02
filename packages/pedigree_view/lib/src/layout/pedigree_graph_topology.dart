import '../models/pedigree_graph_data.dart';

Map<String, List<String>> pedigreeParentToChildren(PedigreeGraphData graph) {
  final childIdsByFamily = <String, List<String>>{};
  for (final link in graph.childLinks) {
    childIdsByFamily.putIfAbsent(link.familyId, () => []).add(link.personId);
  }

  final map = <String, List<String>>{};

  void addEdge(String? parentId, String childId) {
    if (parentId == null) return;
    map.putIfAbsent(parentId, () => []);
    if (!map[parentId]!.contains(childId)) {
      map[parentId]!.add(childId);
    }
  }

  for (final fam in graph.families) {
    final kids = childIdsByFamily[fam.id] ?? const <String>[];
    for (final kid in kids) {
      addEdge(fam.partner1Id, kid);
      addEdge(fam.partner2Id, kid);
    }
  }
  return map;
}

/// Indeks `childId -> [parentId]` sekali jalan O(F + C).
Map<String, List<String>> pedigreeChildToParents(PedigreeGraphData graph) {
  final famById = <String, PedigreeFamilyData>{
    for (final f in graph.families) f.id: f,
  };
  final sets = <String, Set<String>>{};
  for (final c in graph.childLinks) {
    final fam = famById[c.familyId];
    if (fam == null) continue;
    final p1 = fam.partner1Id;
    final p2 = fam.partner2Id;
    if (p1 == null && p2 == null) continue;
    final parents = sets.putIfAbsent(c.personId, () => <String>{});
    if (p1 != null) parents.add(p1);
    if (p2 != null) parents.add(p2);
  }
  return {for (final e in sets.entries) e.key: e.value.toList()};
}

List<String> pedigreeParentIdsForChild(
  String personId,
  PedigreeGraphData graph,
) {
  final famIds = <String>{};
  for (final c in graph.childLinks) {
    if (c.personId == personId) famIds.add(c.familyId);
  }

  final parents = <String>{};
  for (final fam in graph.families) {
    if (!famIds.contains(fam.id)) continue;
    if (fam.partner1Id != null) parents.add(fam.partner1Id!);
    if (fam.partner2Id != null) parents.add(fam.partner2Id!);
  }
  return parents.toList();
}

/// [personId] plus everyone above them: parents, grandparents, and further.
Set<String> pedigreeAncestorIds(
  PedigreeGraphData graph,
  String personId, {
  Map<String, List<String>>? childToParents,
}) {
  final parentsOf = childToParents ?? pedigreeChildToParents(graph);
  final out = <String>{personId};
  final queue = <String>[personId];
  var head = 0;
  while (head < queue.length) {
    final id = queue[head++];
    for (final parent in parentsOf[id] ?? const <String>[]) {
      if (out.add(parent)) queue.add(parent);
    }
  }
  return out;
}

/// [personId] plus everyone below them in the bloodline.
Set<String> pedigreeDescendantIds(
  PedigreeGraphData graph,
  String personId, {
  Map<String, List<String>>? parentToChildren,
}) {
  final kidsOf = parentToChildren ?? pedigreeParentToChildren(graph);
  final out = <String>{personId};
  final queue = <String>[personId];
  var head = 0;
  while (head < queue.length) {
    final id = queue[head++];
    for (final child in kidsOf[id] ?? const <String>[]) {
      if (out.add(child)) queue.add(child);
    }
  }
  return out;
}

/// Pasangan yang sama-sama sudah punya orang tua dan leluhur yang sama.
/// Layout tidak menempelkan kartu mereka. Kunci `a|b` dengan a < b.
Set<String> pedigreeKinMarriageKeys(
  PedigreeGraphData graph, {
  Map<String, List<String>>? childToParents,
}) {
  final parentsOf = childToParents ?? pedigreeChildToParents(graph);
  final ancestorCache = <String, Set<String>>{};
  Set<String> ancestorsOf(String id) => ancestorCache.putIfAbsent(
    id,
    () => pedigreeAncestorIds(graph, id, childToParents: parentsOf),
  );

  final keys = <String>{};
  for (final family in graph.families) {
    final a = family.partner1Id;
    final b = family.partner2Id;
    if (a == null || b == null) continue;
    if ((parentsOf[a] ?? const <String>[]).isEmpty) continue;
    if ((parentsOf[b] ?? const <String>[]).isEmpty) continue;
    final ancA = ancestorsOf(a);
    final ancB = ancestorsOf(b);
    var shared = false;
    for (final id in ancA) {
      if (id != a && ancB.contains(id)) {
        shared = true;
        break;
      }
    }
    if (!shared) continue;
    keys.add(a.compareTo(b) < 0 ? '$a|$b' : '$b|$a');
  }
  return keys;
}

/// Id pasangan perkawinan kerabat yang juga ada di POV aktif (`graph`).
/// Dipakai untuk shortcut "pindah POV" di kartu. Bukan garis layout.
Map<String, List<String>> pedigreeKinSpouseIds(
  PedigreeGraphData graph, {
  Map<String, List<String>>? childToParents,
}) {
  final keys = pedigreeKinMarriageKeys(graph, childToParents: childToParents);
  final spouses = <String, List<String>>{};
  final seen = <String>{};
  for (final family in graph.families) {
    final a = family.partner1Id;
    final b = family.partner2Id;
    if (a == null || b == null) continue;
    final key = a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';
    if (!keys.contains(key) || !seen.add(key)) continue;
    if (graph.nodeById(a) == null || graph.nodeById(b) == null) continue;
    spouses.putIfAbsent(a, () => []).add(b);
    spouses.putIfAbsent(b, () => []).add(a);
  }
  return spouses;
}
