import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/baleho/baleho_router.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('pemesanan Baleho tertutup di iOS, terbuka di Android (App Store 3.1.1)', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(BalehoRouter.bookingAvailable, isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(BalehoRouter.bookingAvailable, isTrue);
  });
}
