/// Kunci komentar foto (#387): `<kind>/<ref>`, sama dengan path `/api/v1/photos/:kind/:ref`.
/// Null bila ref kosong (foto belum punya id, mis. data lama).
String? photoCommentKey(String kind, String? ref) {
  final r = ref?.trim() ?? '';
  return r.isEmpty ? null : '$kind/$r';
}
