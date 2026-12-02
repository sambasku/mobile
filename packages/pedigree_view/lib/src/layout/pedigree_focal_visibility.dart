import '../models/pedigree_graph_data.dart';
import '../models/pedigree_node_data.dart';
import 'pedigree_graph_topology.dart';

/// Cabang orang tua yang disembunyikan (sudut pandang lain).
class PedigreeCollapsedBranch {
  const PedigreeCollapsedBranch({
    required this.pivotPersonId,
    required this.hiddenParentCount,
  });

  /// Set focal ke orang ini untuk menampilkan orang tuanya.
  final String pivotPersonId;
  final int hiddenParentCount;
}

class PedigreeFocalView {
  const PedigreeFocalView({
    required this.visiblePersonIds,
    required this.collapsedBranchesByPersonId,
    this.hiddenDescendantsByPersonId = const {},
  });

  final Set<String> visiblePersonIds;
  final Map<String, PedigreeCollapsedBranch> collapsedBranchesByPersonId;

  /// Leluhur yang keturunan lainnya (paman, sepupu, dst) dilipat. Nilai =
  /// jumlah orang yang tersembunyi; set focal ke leluhur itu untuk membukanya.
  final Map<String, int> hiddenDescendantsByPersonId;
}

class PedigreeFocalVisibility {
  PedigreeFocalVisibility._();

  static PedigreeFocalView compute({
    required PedigreeGraphData graph,
    required String focalPersonId,
  }) {
    if (!graph.containsPerson(focalPersonId)) {
      return PedigreeFocalView(
        visiblePersonIds: graph.personIds.toSet(),
        collapsedBranchesByPersonId: const {},
      );
    }

    final parentToChildren = pedigreeParentToChildren(graph);
    final childToParents = pedigreeChildToParents(graph);
    final visible = <String>{};

    void addAncestors(String id) {
      if (!graph.containsPerson(id)) return;
      if (!visible.add(id)) return;
      for (final parentId in childToParents[id] ?? const <String>[]) {
        addAncestors(parentId);
      }
    }

    final visitedDesc = <String>{};
    void addDescendants(String id) {
      if (!graph.containsPerson(id)) return;
      visible.add(id);
      if (!visitedDesc.add(id)) return;
      for (final childId in parentToChildren[id] ?? const <String>[]) {
        addDescendants(childId);
      }
    }

    addAncestors(focalPersonId);
    addDescendants(focalPersonId);

    // Saudara kandung/tiri focal, plus anak mereka. Saudara pasangan (ipar)
    // tidak ditarik: orang tua pasangan tidak masuk, jadi anaknya tidak ketemu.
    for (final parentId in childToParents[focalPersonId] ?? const <String>[]) {
      for (final sib in parentToChildren[parentId] ?? const <String>[]) {
        addDescendants(sib);
      }
    }

    // Pasangan leluhur sudah leluhur juga. Keturunan mereka yang lain
    // (paman, sepupu, dst) dilipat jadi chip supaya jalur utama terbaca.
    final ancestors = <String>{};
    void collectAncestors(String id) {
      for (final parentId in childToParents[id] ?? const <String>[]) {
        if (graph.containsPerson(parentId) && ancestors.add(parentId)) {
          collectAncestors(parentId);
        }
      }
    }

    collectAncestors(focalPersonId);

    final blood = Set<String>.from(visible)..removeAll(ancestors);
    final spousesOf = _spousesOf(graph.families);
    var changed = true;
    while (changed) {
      changed = false;
      for (final id in blood) {
        for (final spouse in spousesOf[id] ?? const <String>[]) {
          final before = visible.length;
          addDescendants(spouse);
          if (visible.length != before) changed = true;
        }
      }
      // Pasangan lain dari orang yang baru masuk (istri kedua, dst).
      // Anak perkawinan itu sudah ikut lewat addDescendants pasangannya.
      for (final id in visible.toList()) {
        if (blood.contains(id) || ancestors.contains(id)) continue;
        for (final spouse in spousesOf[id] ?? const <String>[]) {
          if (visible.add(spouse)) changed = true;
        }
      }
    }

    final collapsed = <String, PedigreeCollapsedBranch>{};
    for (final id in visible) {
      final parents = childToParents[id] ?? const <String>[];
      if (parents.isEmpty) continue;
      final hidden = parents.where((p) => !visible.contains(p)).length;
      if (hidden == 0) continue;
      collapsed[id] = PedigreeCollapsedBranch(
        pivotPersonId: id,
        hiddenParentCount: parents.length,
      );
    }

    final hiddenDescendants = <String, int>{};
    for (final id in ancestors) {
      final seen = <String>{};
      void walk(String person) {
        for (final childId in parentToChildren[person] ?? const <String>[]) {
          if (graph.containsPerson(childId) && seen.add(childId)) {
            walk(childId);
          }
        }
      }

      walk(id);
      final hidden = seen.where((p) => !visible.contains(p)).length;
      if (hidden > 0) hiddenDescendants[id] = hidden;
    }

    return PedigreeFocalView(
      visiblePersonIds: visible,
      collapsedBranchesByPersonId: collapsed,
      hiddenDescendantsByPersonId: hiddenDescendants,
    );
  }

  /// Graph hanya berisi orang yang tampil di sudut pandang focal.
  static PedigreeGraphData subgraph({
    required PedigreeGraphData graph,
    required Set<String> visiblePersonIds,
  }) {
    if (visiblePersonIds.length == graph.nodes.length) return graph;

    final nodes = <String, PedigreeNodeData>{};
    for (final id in visiblePersonIds) {
      final n = graph.nodeById(id);
      if (n != null) nodes[id] = n;
    }

    final families = <PedigreeFamilyData>[];
    for (final f in graph.families) {
      final p1 = f.partner1Id;
      final p2 = f.partner2Id;
      final p1Vis = p1 != null && visiblePersonIds.contains(p1);
      final p2Vis = p2 != null && visiblePersonIds.contains(p2);
      if (!p1Vis && !p2Vis) continue;
      if (p1Vis || p2Vis) {
        families.add(f);
      }
    }

    final childToParents = pedigreeChildToParents(graph);
    final childLinks = <PedigreeChildLinkData>[];
    for (final c in graph.childLinks) {
      if (!visiblePersonIds.contains(c.personId)) continue;
      final parents = childToParents[c.personId] ?? const <String>[];
      if (parents.any(visiblePersonIds.contains)) {
        childLinks.add(c);
      }
    }

    return PedigreeGraphData(
      nodes: nodes,
      families: families,
      childLinks: childLinks,
    );
  }

  static Map<String, List<String>> _spousesOf(
    List<PedigreeFamilyData> families,
  ) {
    final map = <String, List<String>>{};
    void add(String a, String b) {
      final list = map.putIfAbsent(a, () => []);
      if (!list.contains(b)) list.add(b);
    }

    for (final f in families) {
      final p1 = f.partner1Id;
      final p2 = f.partner2Id;
      if (p1 == null || p2 == null) continue;
      add(p1, p2);
      add(p2, p1);
    }
    return map;
  }
}
