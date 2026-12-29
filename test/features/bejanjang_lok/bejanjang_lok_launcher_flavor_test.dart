import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_launcher.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  late Flavor previous;

  setUp(() => previous = F.appFlavor);
  tearDown(() => F.appFlavor = previous);

  test('flavor prod menyembunyikan Bejanjang Lok dari hub', () {
    F.appFlavor = Flavor.production;
    expect(BejanjangLokLauncher.listedInHub, isFalse);
  });

  test(
    'flavor staging menampilkan Bejanjang Lok hanya jika platform didukung',
    () {
      F.appFlavor = Flavor.staging;
      expect(
        BejanjangLokLauncher.listedInHub,
        BejanjangLokLauncher.isSupported,
      );
    },
  );

  test('flavor prod menolak buka game', () async {
    F.appFlavor = Flavor.production;
    expect(await BejanjangLokLauncher.open(), isFalse);
  });
}
