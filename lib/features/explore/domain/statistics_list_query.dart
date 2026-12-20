import 'package:flutter/foundation.dart';

/// Kunci family provider daftar statistik: filter scope + kata cari.
@immutable
class StatisticsListQuery {
  const StatisticsListQuery({this.geoScope, this.categorySlug, this.q = ''});

  /// `kabupaten` | `kecamatan` | `desa`; null = tanpa filter scope.
  final String? geoScope;

  /// Slug kategori kurasi; null = semua.
  final String? categorySlug;

  final String q;

  @override
  bool operator ==(Object other) =>
      other is StatisticsListQuery &&
      other.geoScope == geoScope &&
      other.categorySlug == categorySlug &&
      other.q == q;

  @override
  int get hashCode => Object.hash(geoScope, categorySlug, q);
}