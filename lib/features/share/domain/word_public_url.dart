import 'public_web_link.dart';

/// URL publik HTTPS untuk detail kata (share caption + deep link).
/// Kanonik web: `/{locale}/words/<lemma>`, locale default `id`.
String? wordPublicUrl(String lemma) =>
    publicWebEntityUrl('words', lemma);

/// Pesan teks untuk share tautan (WhatsApp, grup, aplikasi lain).
String wordShareLinkMessage(String lemma) {
  final clean = lemma.trim();
  final url = wordPublicUrl(clean);
  if (url == null) return clean;
  return '$clean\n$url';
}

/// `/{locale}/words/<lemma>` (link publik web) → `/words/<lemma>` (route app).
/// Null kalau path bukan detail kata ber-locale.
String? nativeWordPathFromPublicLink(Uri uri) {
  final mapped = nativeAppPathFromPublicWebUri(uri);
  if (mapped == null || !mapped.startsWith('/words/')) return null;
  return mapped;
}