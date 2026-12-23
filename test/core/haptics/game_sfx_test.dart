import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/haptics/game_sfx.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('suara dimatikan: tidak berbunyi dan pilihannya tersimpan', () async {
    SharedPreferences.setMockInitialValues({});
    final played = <String>[];
    GameSfx.debugOnPlay = played.add;
    addTearDown(() => GameSfx.debugOnPlay = null);

    await GameSfx.step(1);
    expect(played, hasLength(1));

    await GameSfx.setSoundOn(false);
    await GameSfx.step(2);
    await GameSfx.win();
    expect(played, hasLength(1));

    await GameSfx.acquire();
    addTearDown(GameSfx.release);
    expect(GameSfx.soundOn.value, isFalse);

    await GameSfx.setSoundOn(true);
    await GameSfx.step(99);
    expect(played.last, 'assets/sounds/merangkai_step_8.wav');
  });
}
