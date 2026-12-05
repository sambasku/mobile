import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_db_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('getOrCreatePassphrase stabil across calls', () async {
    final keys = BejelujorDbKey();
    await keys.clearForTest();
    final a = await keys.getOrCreatePassphrase();
    final b = await keys.getOrCreatePassphrase();
    expect(a, isNotEmpty);
    expect(a, b);
    expect(await keys.isCipherReady(), isFalse);
    await keys.markCipherReady();
    expect(await keys.isCipherReady(), isTrue);
  });
}
