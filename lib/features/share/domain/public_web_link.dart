import '../../../core/constants/env.dart';

/// Locale kanonik URL share web (sinkron dengan web `AppLocale`).
const publicWebShareLocales = {'id', 'id-SBS'};

const _publicEntitySegments = {
  'words',
  'wisata',
  'kuliner',
  'usaha',
  'acara',
  'users',
};

/// `https://sambasku.com/{locale}/{entity}/{slug}` untuk share caption.
String? placePublicWebUrl(String slug) => publicWebEntityUrl('wisata', slug);

String? cuisinePublicWebUrl(String slug) => publicWebEntityUrl('kuliner', slug);

String? usahaPublicWebUrl(String slug) => publicWebEntityUrl('usaha', slug);

String? eventPublicWebUrl(String slug) => publicWebEntityUrl('acara', slug);

String? publicWebEntityUrl(String entitySegment, String slugOrName) {
  final base = Env.webAppUrl;
  if (base == null || base.isEmpty) return null;
  final slug = slugOrName.trim();
  if (slug.isEmpty) return null;
  final trimmed = base.endsWith('/')
      ? base.substring(0, base.length - 1)
      : base;
  return '$trimmed/id/$entitySegment/${Uri.encodeComponent(slug)}';
}

String? _nativePathForEntity(String entity, String slug) {
  final id = slug.trim();
  if (id.isEmpty) return null;
  final encoded = Uri.encodeComponent(id);
  return switch (entity) {
    'words' => '/words/$encoded',
    'wisata' => '/explore/place/$encoded?entry=link',
    'kuliner' => '/explore/cuisine/$encoded',
    'usaha' => '/usaha/$encoded',
    'acara' => '/acara/$encoded',
    'users' => '/users/$encoded',
    _ => null,
  };
}

/// HTTPS publik (legacy atau ber-locale) → path rute GoRouter di app.
String? nativeAppPathFromPublicWebUri(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return null;
  final segments = uri.pathSegments;
  if (segments.isEmpty) return null;

  // Undangan silsilah: URL web `bejelujur`, rute app `bejelujor`.
  // API emit `https://sambasku.com/bejelujur/invite/:token` (tanpa locale).
  if (segments.length == 3 &&
      segments[0] == 'bejelujur' &&
      segments[1] == 'invite' &&
      segments[2].isNotEmpty) {
    return '/bejelujor/invite/${Uri.encodeComponent(segments[2])}';
  }

  if (segments.length == 2 &&
      _publicEntitySegments.contains(segments[0])) {
    return _nativePathForEntity(segments[0], segments[1]);
  }

  if (segments.length == 3 &&
      publicWebShareLocales.contains(segments[0]) &&
      _publicEntitySegments.contains(segments[1])) {
    return _nativePathForEntity(segments[1], segments[2]);
  }

  return null;
}