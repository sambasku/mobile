import 'bejelujor_graph_rules.dart';
import 'bejelujor_models.dart';

/// Satu pasangan ortu (family) yang bisa jadi rumah anak di pohon poligami.
class BejelujorParentCoupleOption {
  const BejelujorParentCoupleOption({
    required this.familyId,
    required this.anchorParentId,
    required this.coParentId,
    required this.isCurrent,
  });

  final String familyId;
  final String anchorParentId;
  final String coParentId;
  final bool isCurrent;
}

bool _isCoupleFamily(BejelujorFamily f) =>
    f.partner1Id != null && f.partner2Id != null;

String? _otherPartner(BejelujorFamily f, String parentId) {
  if (f.partner1Id == parentId) return f.partner2Id;
  if (f.partner2Id == parentId) return f.partner1Id;
  return null;
}

/// Ortu yang punya 2+ perkawinan resmi (pasangan), dipakai anchor pindah anak.
String? bejelujorPolygamyAnchorParentId(
  String childId,
  List<BejelujorFamily> families,
  List<BejelujorFamilyChild> children,
) {
  final parentIds = parentIdsForChild(childId, children, families);
  String? best;
  var bestCount = 0;
  for (final pid in parentIds) {
    var count = 0;
    for (final f in families) {
      if (!_isCoupleFamily(f)) continue;
      if (f.partner1Id == pid || f.partner2Id == pid) count++;
    }
    if (count >= 2 && count > bestCount) {
      bestCount = count;
      best = pid;
    }
  }
  return best;
}

Set<String> _childFamilyIds(String childId, List<BejelujorFamilyChild> children) {
  return {
    for (final c in children)
      if (c.personId == childId) c.familyId,
  };
}

/// Daftar pasangan ortu untuk anchor; kosong bila bukan kasus poligami.
List<BejelujorParentCoupleOption> bejelujorParentCoupleOptionsForChild(
  String childId,
  List<BejelujorFamily> families,
  List<BejelujorFamilyChild> children,
) {
  final anchor = bejelujorPolygamyAnchorParentId(childId, families, children);
  if (anchor == null) return const [];

  final linked = _childFamilyIds(childId, children);
  final options = <BejelujorParentCoupleOption>[];
  for (final f in families) {
    if (!_isCoupleFamily(f)) continue;
    final co = _otherPartner(f, anchor);
    if (co == null) continue;
    if (f.partner1Id != anchor && f.partner2Id != anchor) continue;
    options.add(
      BejelujorParentCoupleOption(
        familyId: f.id,
        anchorParentId: anchor,
        coParentId: co,
        isCurrent: linked.contains(f.id),
      ),
    );
  }
  options.sort((a, b) {
    if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
    return a.familyId.compareTo(b.familyId);
  });
  return options.length >= 2 ? options : const [];
}

/// Anak sudah di bawah [anchorParentId] tapi pasangan bukan [targetCoParentId].
bool bejelujorChildOnWrongCouple({
  required String childId,
  required String anchorParentId,
  required String targetCoParentId,
  required List<BejelujorFamily> families,
  required List<BejelujorFamilyChild> children,
}) {
  final famById = {for (final f in families) f.id: f};
  final linked = _childFamilyIds(childId, children);
  for (final famId in linked) {
    final f = famById[famId];
    if (f == null) continue;
    if (f.partner1Id != anchorParentId && f.partner2Id != anchorParentId) {
      continue;
    }
    final co = _otherPartner(f, anchorParentId);
    if (co != null && co != targetCoParentId) return true;
  }
  return false;
}