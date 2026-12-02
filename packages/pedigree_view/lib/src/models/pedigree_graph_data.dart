import 'pedigree_node_data.dart';

/// Unit pasangan / orang tua (partner opsional).
class PedigreeFamilyData {
  const PedigreeFamilyData({
    required this.id,
    this.partner1Id,
    this.partner2Id,
    this.dissolved = false,
  });

  final String id;
  final String? partner1Id;
  final String? partner2Id;

  /// Pasangan sudah bercerai. Garis pasangan ditampilkan dengan warna lain.
  final bool dissolved;
}

/// Anak terhubung ke satu record keluarga.
class PedigreeChildLinkData {
  const PedigreeChildLinkData({required this.familyId, required this.personId});

  final String familyId;
  final String personId;
}

/// Input graph pedigree untuk layout + kanvas (tanpa storage / GEDCOM).
class PedigreeGraphData {
  const PedigreeGraphData({
    required this.nodes,
    required this.families,
    required this.childLinks,
  });

  final Map<String, PedigreeNodeData> nodes;
  final List<PedigreeFamilyData> families;
  final List<PedigreeChildLinkData> childLinks;

  PedigreeNodeData? nodeById(String id) => nodes[id];

  List<String> get personIds => nodes.keys.toList();

  bool containsPerson(String id) => nodes.containsKey(id);
}
