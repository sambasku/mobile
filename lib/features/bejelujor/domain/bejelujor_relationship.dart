import 'bejelujor_models.dart';

/// Jenis hubungan setelah LCA ditemukan.
enum BejelujorKinshipKind {
  /// A dan B orang yang sama.
  self,

  /// A leluhur B (jarak generasi = [BejelujorKinship.upFromB]).
  ancestor,

  /// A keturunan B (jarak = [BejelujorKinship.upFromA]).
  descendant,

  /// Saudara (dua ortu sama, atau satu family).
  sibling,

  /// Saudara seayah/seibu (satu ortu sama).
  halfSibling,

  /// Sepupu: degree = min(upA, upB) - 1; removed = |upA - upB|.
  cousin,

  /// Tidak ada leluhur bersama di graf.
  unrelated,
}

/// Hasil kalkulator relasi A ↔ B.
class BejelujorKinship {
  const BejelujorKinship({
    required this.kind,
    this.lcaId,
    this.upFromA = 0,
    this.upFromB = 0,
    this.cousinDegree = 0,
    this.removed = 0,
  });

  final BejelujorKinshipKind kind;
  final String? lcaId;

  /// Generasi dari A naik ke LCA (0 = A adalah LCA).
  final int upFromA;

  /// Generasi dari B naik ke LCA.
  final int upFromB;

  /// 1 = misan, 2 = mindoan, dst. 0 bila bukan sepupu.
  final int cousinDegree;

  /// Selisih generasi ("X kali dihilangkan").
  final int removed;
}

Map<String, List<String>> bejelujorChildToParents(
  List<BejelujorFamily> families,
  List<BejelujorFamilyChild> children,
) {
  final familyById = {for (final f in families) f.id: f};
  final map = <String, List<String>>{};
  for (final c in children) {
    final fam = familyById[c.familyId];
    if (fam == null) continue;
    final parents = <String>[
      if (fam.partner1Id != null) fam.partner1Id!,
      if (fam.partner2Id != null) fam.partner2Id!,
    ];
    if (parents.isEmpty) continue;
    map.putIfAbsent(c.personId, () => []);
    for (final p in parents) {
      if (!map[c.personId]!.contains(p)) map[c.personId]!.add(p);
    }
  }
  return map;
}

/// Jarak naik ke tiap leluhur (termasuk diri = 0). BFS; edge multi-ortu OK.
Map<String, int> bejelujorAncestorDistances(
  String personId,
  Map<String, List<String>> childToParents,
) {
  final dist = <String, int>{personId: 0};
  final queue = <String>[personId];
  while (queue.isNotEmpty) {
    final id = queue.removeAt(0);
    final d = dist[id]!;
    for (final parent in childToParents[id] ?? const <String>[]) {
      if (dist.containsKey(parent)) continue;
      dist[parent] = d + 1;
      queue.add(parent);
    }
  }
  return dist;
}

/// Hitung hubungan A ke B lewat lowest common ancestor.
BejelujorKinship bejelujorKinship({
  required String personA,
  required String personB,
  required List<BejelujorFamily> families,
  required List<BejelujorFamilyChild> children,
}) {
  if (personA == personB) {
    return const BejelujorKinship(kind: BejelujorKinshipKind.self, lcaId: null);
  }

  final childToParents = bejelujorChildToParents(families, children);
  final distA = bejelujorAncestorDistances(personA, childToParents);
  final distB = bejelujorAncestorDistances(personB, childToParents);

  String? lcaId;
  var bestSum = 1 << 30;
  for (final entry in distA.entries) {
    final upB = distB[entry.key];
    if (upB == null) continue;
    final sum = entry.value + upB;
    if (sum < bestSum) {
      bestSum = sum;
      lcaId = entry.key;
    }
  }

  if (lcaId == null) {
    return const BejelujorKinship(kind: BejelujorKinshipKind.unrelated);
  }

  final upA = distA[lcaId]!;
  final upB = distB[lcaId]!;

  if (upA == 0) {
    return BejelujorKinship(
      kind: BejelujorKinshipKind.ancestor,
      lcaId: lcaId,
      upFromA: 0,
      upFromB: upB,
    );
  }
  if (upB == 0) {
    return BejelujorKinship(
      kind: BejelujorKinshipKind.descendant,
      lcaId: lcaId,
      upFromA: upA,
      upFromB: 0,
    );
  }

  if (upA == 1 && upB == 1) {
    final parentsA = {...(childToParents[personA] ?? const <String>[])};
    final parentsB = {...(childToParents[personB] ?? const <String>[])};
    final shared = parentsA.intersection(parentsB).length;
    final kind = shared >= 2
        ? BejelujorKinshipKind.sibling
        : BejelujorKinshipKind.halfSibling;
    return BejelujorKinship(
      kind: kind,
      lcaId: lcaId,
      upFromA: 1,
      upFromB: 1,
    );
  }

  final degree = (upA < upB ? upA : upB) - 1;
  final removed = (upA - upB).abs();
  return BejelujorKinship(
    kind: BejelujorKinshipKind.cousin,
    lcaId: lcaId,
    upFromA: upA,
    upFromB: upB,
    cousinDegree: degree,
    removed: removed,
  );
}

/// Label ringkas untuk uji/debug (bukan copy UI). UI pakai ARB.
String bejelujorKinshipDebugLabel(BejelujorKinship k) {
  switch (k.kind) {
    case BejelujorKinshipKind.self:
      return 'diri sendiri';
    case BejelujorKinshipKind.ancestor:
      return 'leluhur ${k.upFromB} gen';
    case BejelujorKinshipKind.descendant:
      return 'keturunan ${k.upFromA} gen';
    case BejelujorKinshipKind.sibling:
      return 'saudara kandung';
    case BejelujorKinshipKind.halfSibling:
      return 'saudara seayah/seibu';
    case BejelujorKinshipKind.cousin:
      final base = k.cousinDegree <= 1
          ? 'sepupu 1x (misan)'
          : k.cousinDegree == 2
          ? 'sepupu 2x (mindoan)'
          : 'sepupu ${k.cousinDegree}x';
      if (k.removed == 0) return base;
      return '$base, ${k.removed}x dihilangkan';
    case BejelujorKinshipKind.unrelated:
      return 'tidak berkerabat di silsilah';
  }
}
