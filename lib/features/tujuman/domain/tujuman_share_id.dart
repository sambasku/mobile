/// Id share Tujuman = ULID event `activity_events`.
///
/// Feed beranda memakai wire `tujuman:<ulid>` (#512). Strip satu prefix itu.
/// Id profil / deep link sudah polos - no-op. `daily` / `practice` tetap utuh
/// (bukan id share; nav game memakai field mode terpisah).
String tujumanShareEventId(String raw) {
  final s = raw.trim();
  if (s.startsWith('tujuman:')) {
    return s.substring('tujuman:'.length);
  }
  return s;
}
