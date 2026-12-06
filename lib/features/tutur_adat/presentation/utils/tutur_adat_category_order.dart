import '../../domain/tutur_adat.entity.dart';

/// Urutkan kategori untuk UI: `sort_order` naik, `lainnya` selalu terakhir.
List<TuturAdatCategory> sortTuturAdatCategories(
  List<TuturAdatCategory> categories,
) {
  if (categories.length < 2) return categories;
  final copy = [...categories];
  copy.sort((a, b) {
    final aLainnya = a.id == 'lainnya';
    final bLainnya = b.id == 'lainnya';
    if (aLainnya != bLainnya) return aLainnya ? 1 : -1;
    final ao = a.sortOrder ?? 1 << 30;
    final bo = b.sortOrder ?? 1 << 30;
    if (ao != bo) return ao.compareTo(bo);
    return a.name.compareTo(b.name);
  });
  return copy;
}
