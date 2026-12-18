import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/search_hub/domain/search_hub_models.dart';

void main() {
  group('normalizeHubQuery', () {
    test('strips leading hash and trims', () {
      expect(normalizeHubQuery('  #Gawai  '), 'Gawai');
      expect(normalizeHubQuery('#gawai'), 'gawai');
      expect(normalizeHubQuery('gawai'), 'gawai');
    });

    test('empty after strip stays empty', () {
      expect(normalizeHubQuery('#'), '');
      expect(normalizeHubQuery('   '), '');
    });
  });
}
