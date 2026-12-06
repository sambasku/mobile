import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tutur_adat/domain/tutur_adat.entity.dart';
import 'package:sambasku_mobile/features/tutur_adat/presentation/utils/tutur_adat_category_order.dart';

void main() {
  test('Lainnya selalu terakhir meski sort_order acak', () {
    final sorted = sortTuturAdatCategories([
      const TuturAdatCategory(id: 'lainnya', name: 'Lainnya', sortOrder: 1),
      const TuturAdatCategory(id: 'syair', name: 'Syair', sortOrder: 40),
      const TuturAdatCategory(id: 'serapah', name: 'Serapah', sortOrder: 10),
    ]);
    expect(sorted.map((c) => c.id).toList(), ['serapah', 'syair', 'lainnya']);
  });
}
