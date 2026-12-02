/// Tampilan satu orang di node kanvas (bebas dari domain aplikasi).
class PedigreeNodeData {
  const PedigreeNodeData({
    required this.id,
    required this.primaryLabel,
    this.secondaryLabel,
    this.sortKey,
  });

  final String id;
  final String primaryLabel;
  final String? secondaryLabel;

  /// Urutan baris generasi; default [primaryLabel] huruf kecil.
  final String? sortKey;

  String get effectiveSortKey => sortKey ?? primaryLabel.toLowerCase();
}
