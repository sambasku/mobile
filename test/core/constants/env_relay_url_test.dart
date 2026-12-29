import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/constants/env.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  test('flavor staging memakai relay staging dari Env', () {
    F.appFlavor = Flavor.staging;
    expect(Env.relayUrl, 'wss://relay-sambasku.iamutaki.com');
  });

  test('flavor produksi memakai relay produksi dari Env', () {
    F.appFlavor = Flavor.production;
    expect(Env.relayUrl, 'wss://relay.sambasku.com');
  });

  test('staging kosong berarti offline', () {
    expect(
      Env.relayUrlForFlavor(
        staging: true,
        stagingUrl: '  ',
        productionUrl: 'wss://relay.sambasku.com',
      ),
      '',
    );
  });

  test('produksi kosong tidak memakai relay staging', () {
    expect(
      Env.relayUrlForFlavor(
        staging: false,
        stagingUrl: 'wss://relay-sambasku.iamutaki.com',
        productionUrl: null,
      ),
      '',
    );
  });
}
