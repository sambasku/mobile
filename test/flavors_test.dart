import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  test('staging dan production memakai logo.png v2', () {
    F.appFlavor = Flavor.staging;
    expect(F.logoAsset, 'assets/icons/logo.png');

    F.appFlavor = Flavor.production;
    expect(F.logoAsset, 'assets/icons/logo.png');
  });
}
