import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tutur_adat/tutur_adat_router.dart';

void main() {
  test('isPhraseType hanya peribahasa dan idiom', () {
    expect(TuturAdatRouter.isPhraseType('peribahasa'), isTrue);
    expect(TuturAdatRouter.isPhraseType('idiom'), isTrue);
    expect(TuturAdatRouter.isPhraseType('word'), isFalse);
    expect(TuturAdatRouter.isPhraseType('jenis'), isFalse);
  });

  test('phrase paths encode type', () {
    expect(
      TuturAdatRouter.phraseTypePath('peribahasa'),
      '/tutur-adat/jenis/peribahasa',
    );
    expect(
      TuturAdatRouter.phraseContributePath('idiom'),
      '/tutur-adat/jenis/idiom/usul',
    );
  });
}
