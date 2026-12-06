import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/share/domain/public_web_link.dart';

void main() {
  test('publicWebEntityUrl memakai locale id', () {
    final url = publicWebEntityUrl('wisata', 'air-terjun');
    expect(url, isNotNull);
    expect(url, endsWith('/id/wisata/air-terjun'));
  });

  test('nativeAppPathFromPublicWebUri memetakan entitas eksplorasi', () {
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id/wisata/air-terjun'),
      ),
      '/explore/place/air-terjun?entry=link',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/wisata/air-terjun'),
      ),
      '/explore/place/air-terjun?entry=link',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id/kuliner/sate'),
      ),
      '/explore/cuisine/sate',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id/usaha/toko-abc'),
      ),
      '/usaha/toko-abc',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id/acara/festival'),
      ),
      '/acara/festival',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id-SBS/words/Abad'),
      ),
      '/words/Abad',
    );
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse('https://sambasku.com/id/users/budi'),
      ),
      '/users/budi',
    );
  });

  test('nativeAppPathFromPublicWebUri memetakan undangan bejelujur', () {
    expect(
      nativeAppPathFromPublicWebUri(
        Uri.parse(
          'https://sambasku.com/bejelujur/invite/01M95VN9XXGP3109Q6QDXVH1V1',
        ),
      ),
      '/bejelujor/invite/01M95VN9XXGP3109Q6QDXVH1V1',
    );
  });
}