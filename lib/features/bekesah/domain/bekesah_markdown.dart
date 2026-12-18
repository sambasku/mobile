/// Validasi draft Bekesah, cermin `assertBekesahMarkdown` +
/// `assertBekesahHasContent` di API (Slice B).
library;

const bekesahBodyMax = 4000;
const bekesahLabelMax = 80;

const bekesahImageHosts = <String>{
  'ik.imagekit.io',
  'cdn.jsdelivr.net',
  'raw.githubusercontent.com',
  'images.unsplash.com',
};

abstract final class BekesahDraftCodes {
  static const bodyMax = 'body_max';
  static const labelMax = 'label_max';
  static const latLngPair = 'lat_lng_pair';
  static const coords = 'coords';
  static const labelNeedsPin = 'label_needs_pin';
  static const html = 'html';
  static const heading = 'heading';
  static const imageHost = 'image_host';
  static const empty = 'empty';
}

final _heading = RegExp(r'^[ \t]{0,3}#{1,6}[ \t]+\S', multiLine: true);
final _table = RegExp(
  r'^[ \t]*\|?[ \t]*:?-{3,}:?[ \t]*(\|[ \t]*:?-{3,}:?[ \t]*)+\|?[ \t]*$',
  multiLine: true,
);
final _rawHtml = RegExp(r'</?[a-zA-Z][^>\n]*>');
final _js = RegExp(r'javascript\s*:', caseSensitive: false);
final _image = RegExp(r'!\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)');

/// Kode masalah, atau null kalau draft boleh dikirim.
String? validateBekesahDraft({
  required String body,
  double? lat,
  double? lng,
  String? locationLabel,
}) {
  final text = body.trim();
  if (text.length > bekesahBodyMax) return BekesahDraftCodes.bodyMax;

  final hasLat = lat != null;
  final hasLng = lng != null;
  if (hasLat != hasLng) return BekesahDraftCodes.latLngPair;
  if (lat != null &&
      lng != null &&
      (lat < -90 || lat > 90 || lng < -180 || lng > 180)) {
    return BekesahDraftCodes.coords;
  }

  final label = locationLabel?.trim() ?? '';
  if (label.length > bekesahLabelMax) return BekesahDraftCodes.labelMax;
  if (label.isNotEmpty && !hasLat) return BekesahDraftCodes.labelNeedsPin;

  if (_js.hasMatch(text) || _rawHtml.hasMatch(text)) {
    return BekesahDraftCodes.html;
  }
  if (_heading.hasMatch(text) || _table.hasMatch(text)) {
    return BekesahDraftCodes.heading;
  }
  for (final url in extractBekesahImageUrls(text)) {
    if (!isAllowedBekesahImageUrl(url)) return BekesahDraftCodes.imageHost;
  }

  final plain = stripBekesahMarkdown(text);
  final imageCount = extractBekesahImageUrls(text).length;
  if (plain.isEmpty && imageCount == 0 && !hasLat) {
    return BekesahDraftCodes.empty;
  }
  return null;
}

List<String> extractBekesahImageUrls(String md) {
  return [for (final match in _image.allMatches(md)) ?match.group(1)];
}

bool isAllowedBekesahImageUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return false;
  return bekesahImageHosts.contains(uri.host);
}

/// Lucuti markdown jadi teks biasa (urutan sama dengan `stripMarkdown` API).
String stripBekesahMarkdown(String md) {
  var out = md;
  out = out.replaceAll(RegExp(r'```[\s\S]*?```'), ' ');
  out = out.replaceAllMapped(RegExp(r'`([^`]*)`'), (m) => m[1] ?? '');
  out = out.replaceAllMapped(
    RegExp(r'!\[([^\]]*)\]\(([^)\s]+)(?:\s+"[^"]*")?\)'),
    (m) => m[1] ?? '',
  );
  out = out.replaceAllMapped(
    RegExp(r'\[([^\]]*)\]\(([^)\s]+)(?:\s+"[^"]*")?\)'),
    (m) => m[1] ?? '',
  );
  out = out.replaceAll(RegExp(r'^\s{0,3}#{1,6}\s+', multiLine: true), '');
  out = out.replaceAll(RegExp(r'^\s{0,3}>\s?', multiLine: true), '');
  out = out.replaceAll(
    RegExp(r'^\s{0,3}([-*_])\s*\1\s*\1[\s\S]*?$', multiLine: true),
    '',
  );
  out = out.replaceAllMapped(RegExp(r'^\s*\|.*\|\s*$', multiLine: true), (m) {
    return (m[0] ?? '').replaceAll('|', ' ');
  });
  out = out.replaceAllMapped(RegExp(r'(\*\*|__)(.*?)\1'), (m) => m[2] ?? '');
  out = out.replaceAllMapped(RegExp(r'(\*|_)(.*?)\1'), (m) => m[2] ?? '');
  out = out.replaceAllMapped(RegExp(r'~~(.*?)~~'), (m) => m[1] ?? '');
  out = out.replaceAll(RegExp(r'\r?\n{2,}'), '\n');
  return out.trim();
}
