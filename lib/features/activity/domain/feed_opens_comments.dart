import 'entities/feed_activity_item.dart';

/// Item feed yang layak membuka sheet komentar di halaman target.
///
/// - `kind == comment` (komentar lemma; foto tanpa tautan ikut false lewat path)
/// - copy "Mengomentari …" (usaha/wisata/acara/artikel/…)
/// - "Membalas Jinye" / "Menyapa …" (balasan Jinye / sapaan welcome)
bool feedItemOpensComments(FeedActivityItem item) {
  if (item.kind == FeedActivityKind.comment) return true;
  final body = item.body.trimLeft();
  return body.startsWith('Mengomentari') ||
      body.startsWith('Membalas Jinye') ||
      body.startsWith('Menyapa');
}
