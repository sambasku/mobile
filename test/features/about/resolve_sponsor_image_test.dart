import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/about/data/datasources/about_api_datasource.dart';

void main() {
  group('resolveSponsorImageUrl', () {
    test('logo menang atas avatar dan usaha', () {
      expect(
        resolveSponsorImageUrl(
          logoUrl: 'https://cdn.example/logo.png',
          avatarUrl: 'https://cdn.example/avatar.png',
          usahaImageUrl: 'https://cdn.example/usaha.png',
        ),
        'https://cdn.example/logo.png',
      );
    });

    test('tanpa logo pakai avatar', () {
      expect(
        resolveSponsorImageUrl(
          avatarUrl: 'https://cdn.example/avatar.png',
          usahaImageUrl: 'https://cdn.example/usaha.png',
        ),
        'https://cdn.example/avatar.png',
      );
    });

    test('tanpa logo dan avatar pakai usaha', () {
      expect(
        resolveSponsorImageUrl(
          usahaImageUrl: 'https://cdn.example/usaha.png',
        ),
        'https://cdn.example/usaha.png',
      );
    });

    test('semua kosong → null', () {
      expect(resolveSponsorImageUrl(), isNull);
      expect(resolveSponsorImageUrl(logoUrl: '  '), isNull);
    });
  });

  group('resolveSponsorImageSource', () {
    test('avatar hanya bila logo kosong', () {
      expect(
        resolveSponsorImageSource(avatarUrl: 'https://a'),
        SponsorImageSource.avatar,
      );
      expect(
        resolveSponsorImageSource(
          logoUrl: 'https://l',
          avatarUrl: 'https://a',
        ),
        SponsorImageSource.logo,
      );
    });
  });
}
