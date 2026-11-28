import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../data/layanan_api.dart';
import '../domain/layanan.dart';

final layananApiProvider = Provider<LayananApi>(
  (ref) => LayananApi(ref.watch(dioProvider)),
);

/// Kunci daftar: ganti chip/filter = fetch baru.
class LayananBrowseQuery {
  const LayananBrowseQuery({this.regionId, this.category, this.q});

  final String? regionId;

  /// Slug kategori dari master | null = semua.
  final String? category;

  final String? q;

  @override
  bool operator ==(Object other) =>
      other is LayananBrowseQuery &&
      other.regionId == regionId &&
      other.category == category &&
      other.q == q;

  @override
  int get hashCode => Object.hash(regionId, category, q);
}

final layananBrowseProvider = FutureProvider.autoDispose
    .family<List<LayananEntry>, LayananBrowseQuery>((ref, query) {
      return ref.watch(layananApiProvider).list(
            regionId: query.regionId,
            category: query.category,
            q: query.q,
          );
    });

/// Master kategori. Tidak autoDispose: chip & label dipakai lintas halaman.
final layananCategoriesProvider =
    FutureProvider<List<LayananCategoryOption>>((ref) {
  return ref.watch(layananApiProvider).categories();
});

/// Kategori by id; null bila master belum termuat atau slug tidak dikenal.
LayananCategoryOption? layananCategoryById(
  List<LayananCategoryOption>? categories,
  String slug,
) {
  if (categories == null) return null;
  for (final c in categories) {
    if (c.id == slug) return c;
  }
  return null;
}

final layananBySlugProvider = FutureProvider.autoDispose
    .family<LayananEntry?, String>((ref, slug) {
  return ref.watch(layananApiProvider).bySlug(slug);
});

final layananMineProvider =
    FutureProvider.autoDispose<List<LayananProposal>>((ref) {
  return ref.watch(layananApiProvider).mine();
});
