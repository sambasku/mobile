import 'bejelujor_models.dart';

Map<String, List<String>> bejelujorParentToChildren(
  List<BejelujorFamily> families,
  List<BejelujorFamilyChild> children,
) {
  final childIdsByFamily = <String, List<String>>{};
  for (final c in children) {
    childIdsByFamily.putIfAbsent(c.familyId, () => []).add(c.personId);
  }
  final map = <String, List<String>>{};
  void addEdge(String? parentId, String childId) {
    if (parentId == null) return;
    map.putIfAbsent(parentId, () => []);
    if (!map[parentId]!.contains(childId)) {
      map[parentId]!.add(childId);
    }
  }

  for (final fam in families) {
    final kids = childIdsByFamily[fam.id] ?? const <String>[];
    for (final kid in kids) {
      addEdge(fam.partner1Id, kid);
      addEdge(fam.partner2Id, kid);
    }
  }
  return map;
}

Set<String> bejelujorDescendants(
  String personId,
  Map<String, List<String>> parentToChildren,
) {
  final seen = <String>{};
  void walk(String id) {
    if (!seen.add(id)) return;
    for (final child in parentToChildren[id] ?? const []) {
      walk(child);
    }
  }

  for (final child in parentToChildren[personId] ?? const []) {
    walk(child);
  }
  return seen;
}

/// Tolak jika [proposedParentId] sudah keturunan dari [childId].
bool bejelujorWouldCreateParentCycle({
  required String childId,
  required String proposedParentId,
  required List<BejelujorFamily> families,
  required List<BejelujorFamilyChild> childrenLinks,
}) {
  if (childId == proposedParentId) return true;
  final parentToChildren = bejelujorParentToChildren(families, childrenLinks);
  final descendants = bejelujorDescendants(childId, parentToChildren);
  return descendants.contains(proposedParentId);
}

List<String> parentIdsForChild(
  String personId,
  List<BejelujorFamilyChild> children,
  List<BejelujorFamily> families,
) {
  final famIds = <String>{};
  for (final c in children) {
    if (c.personId == personId) famIds.add(c.familyId);
  }
  final parents = <String>{};
  for (final fam in families) {
    if (!famIds.contains(fam.id)) continue;
    if (fam.partner1Id != null) parents.add(fam.partner1Id!);
    if (fam.partner2Id != null) parents.add(fam.partner2Id!);
  }
  return parents.toList();
}

/// Hasil konsolidasi link anak -> family. Sumber tunggal untuk repair DB
/// dan graf kanvas supaya keduanya tidak beda.
class BejelujorChildLinkPlan {
  const BejelujorChildLinkPlan({
    required this.keep,
    required this.add,
    required this.drop,
  });

  /// Link final per anak (termasuk yang baru di [add]).
  final List<BejelujorFamilyChild> keep;

  /// Link yang harus ditulis ke DB.
  final List<BejelujorFamilyChild> add;

  /// Link yang harus dihapus dari DB.
  final List<BejelujorFamilyChild> drop;
}

/// Saudara seayah / sekandung masuk ke SATU family: family pasangan ayah
/// (atau family ayah/ibu tunggal) yang sudah memuat saudaranya.
///
/// Aturan per anak:
/// 1. Pilih family utama: pasangan (2 ortu) dulu, lalu yang anaknya terbanyak.
/// 2. Jika family utama single-parent, pindahkan anak ke family pasangan
///    milik ortu yang sama, selama di sana sudah ada saudaranya.
/// 3. Link lain yang ortunya sudah tercakup family utama dihapus.
///    Link ke pasangan lain (pernikahan berbeda) dibiarkan.
/// 4. Anak di family orang-tua tunggal tidak dipindah kalau ortu itu
///    punya lebih dari satu perkawinan. Tidak ada perkawinan yang ditebak.
BejelujorChildLinkPlan bejelujorPlanChildLinks(
  List<BejelujorFamily> families,
  List<BejelujorFamilyChild> children,
) {
  final famById = {for (final f in families) f.id: f};
  final familiesByPartner = <String, List<BejelujorFamily>>{};
  for (final f in families) {
    if (f.partner1Id != null) {
      familiesByPartner.putIfAbsent(f.partner1Id!, () => []).add(f);
    }
    if (f.partner2Id != null && f.partner2Id != f.partner1Id) {
      familiesByPartner.putIfAbsent(f.partner2Id!, () => []).add(f);
    }
  }

  List<String> parentsOf(String familyId) {
    final f = famById[familyId];
    if (f == null) return const [];
    return [
      if (f.partner1Id != null) f.partner1Id!,
      if (f.partner2Id != null) f.partner2Id!,
    ];
  }

  final cohort = <String, int>{};
  for (final c in children) {
    cohort[c.familyId] = (cohort[c.familyId] ?? 0) + 1;
  }

  final byPerson = <String, List<BejelujorFamilyChild>>{};
  for (final c in children) {
    byPerson.putIfAbsent(c.personId, () => []).add(c);
  }

  int comparePref(String a, String b, int Function(String) countOf) {
    final pa = parentsOf(a).length;
    final pb = parentsOf(b).length;
    if (pa != pb) return pb.compareTo(pa);
    final ca = countOf(a);
    final cb = countOf(b);
    if (ca != cb) return cb.compareTo(ca);
    return a.compareTo(b);
  }

  final keep = <BejelujorFamilyChild>[];
  final add = <BejelujorFamilyChild>[];
  final drop = <BejelujorFamilyChild>[];

  for (final entry in byPerson.entries) {
    final personId = entry.key;
    final links = entry.value;
    final linkedFamIds = links.map((l) => l.familyId).toSet();

    int siblingCount(String familyId) =>
        (cohort[familyId] ?? 0) - (linkedFamIds.contains(familyId) ? 1 : 0);

    final ownSorted = [...links]
      ..sort(
        (a, b) => comparePref(a.familyId, b.familyId, (f) => cohort[f] ?? 0),
      );
    final src = ownSorted.first;
    var targetFamId = src.familyId;

    final ownParents = parentsOf(targetFamId);
    if (ownParents.length == 1) {
      final sole = ownParents.single;
      final soleFamilies = familiesByPartner[sole] ?? const <BejelujorFamily>[];
      final coupleCount = soleFamilies.where((f) {
        return f.partner1Id != null && f.partner2Id != null;
      }).length;
      // Dua perkawinan: jangan menebak anak solo masuk ke yang mana.
      if (coupleCount <= 1) {
        final candidates = [
          for (final f in soleFamilies)
            if (f.id == targetFamId || siblingCount(f.id) > 0) f.id,
        ]..sort((a, b) => comparePref(a, b, siblingCount));
        if (candidates.isNotEmpty) targetFamId = candidates.first;
      }
    }

    final targetParents = parentsOf(targetFamId);
    BejelujorFamilyChild? targetLink;
    for (final l in links) {
      if (l.familyId == targetFamId) {
        targetLink = l;
        break;
      }
    }

    if (targetLink == null) {
      final added = BejelujorFamilyChild(
        familyId: targetFamId,
        personId: personId,
        pedigree: src.pedigree,
        sortOrder: src.sortOrder,
      );
      add.add(added);
      keep.add(added);
    }

    for (final l in links) {
      if (l.familyId == targetFamId) {
        keep.add(l);
        continue;
      }
      final lp = parentsOf(l.familyId);
      final subsumed = lp.isNotEmpty && lp.every(targetParents.contains);
      if (subsumed) {
        drop.add(l);
      } else {
        keep.add(l);
      }
    }
  }

  return BejelujorChildLinkPlan(keep: keep, add: add, drop: drop);
}

extension BejelujorGraphSnapshotDescendants on BejelujorGraphSnapshot {
  int descendantCount(String personId) {
    final parentToChildren = bejelujorParentToChildren(families, children);
    return bejelujorDescendants(personId, parentToChildren).length;
  }
}
