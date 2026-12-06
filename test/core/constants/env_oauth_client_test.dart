import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/constants/env.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  final savedFlavor = F.appFlavor;

  tearDown(() {
    F.appFlavor = savedFlavor;
  });

  test('production flavor memakai suffix client iOS production', () {
    F.appFlavor = Flavor.production;
    final iosId = Env.googleIosClientId;
    expect(iosId, isNotNull);
    expect(iosId, contains('ll24s7q1h84jhi8b0bf9s7jsesf7ca1e'));
  });

  test('staging flavor memakai suffix client iOS staging', () {
    F.appFlavor = Flavor.staging;
    final iosId = Env.googleIosClientId;
    expect(iosId, isNotNull);
    expect(iosId, contains('irkhbpsceva3imn6bss7qobdflehdrhc'));
  });
}