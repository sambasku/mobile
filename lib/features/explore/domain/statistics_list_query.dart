import 'package:flutter/foundation.dart';

/// Kunci family provider daftar statistik: filter scope + kata cari.
@immutable
class StatisticsListQuery {
  const StatisticsListQuery({this.geoScope, this.q = ''});

  /// `kabupaten` | `kecamatan` | `desa`; null = tanpa filter scope.
  final String? geoScope;

  final String q;

  @override
  bool operator ==(Object other) =>
      other is StatisticsListQuery &&
      other.geoScope == geoScope &&
      other.q == q;

  @override
  int get hashCode => Object.hash(geoScope, q);
}