/// Normalisasi URL https untuk form usulan & editor.
///
/// - `kompas.com` / `www.x.com/path` -> prepend `https://`
/// - `http://...` -> upgrade ke `https://`
/// - `https://...` valid -> biarkan
/// - `mailto:` / `tel:` / `javascript:` / path relatif -> null
library;

final RegExp _hasSchemeRe = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');

String? normalizeHttpsUrl(String raw) {
  final s = raw.trim();
  if (s.isEmpty || s.contains(RegExp(r'\s'))) return null;

  final lower = s.toLowerCase();
  if (lower.startsWith('mailto:') ||
      lower.startsWith('tel:') ||
      lower.startsWith('javascript:') ||
      lower.startsWith('data:') ||
      s.startsWith('#') ||
      s.startsWith('/')) {
    return null;
  }

  final String candidate;
  if (_hasSchemeRe.hasMatch(s)) {
    final uri = Uri.tryParse(s);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.isScheme('https')) {
      candidate = uri.toString();
    } else if (uri.isScheme('http')) {
      candidate = uri.replace(scheme: 'https').toString();
    } else {
      return null;
    }
  } else {
    // Bare host: wajib ada titik (tld) di segmen host sebelum path.
    final hostPart = s.split(RegExp(r'[/?#]')).first;
    if (!hostPart.contains('.') ||
        hostPart.startsWith('.') ||
        hostPart.endsWith('.')) {
      return null;
    }
    candidate = 'https://$s';
  }

  final uri = Uri.tryParse(candidate);
  if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) return null;
  if (!uri.host.contains('.')) return null;
  return uri.toString();
}

/// `true` bila [raw] bisa jadi URL https valid (termasuk bare host).
bool isHttpsUrl(String raw) => normalizeHttpsUrl(raw) != null;
