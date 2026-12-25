/// Catatan kata dipisah: nama sumber data vs penjelasan untuk pembaca.
typedef WordNotes = ({String? source, String? note});

final _sourcePrefix = RegExp(
  r'^(diambil dari|dikutip dari|sumber)\s*:?\s+',
  caseSensitive: false,
);

/// Nama sumber yang ditulis impor kata ke kolom `notes` tanpa awalan.
final _knownSource = RegExp(
  r'^(warga tiktok|penutur asli|dataset kamus bahasa sambas( v\d+)?|'
  r'mister pangalayo\b.*)$',
  caseSensitive: false,
);

/// API belum memisahkan sumber dari catatan, jadi tiap baris `notes` dicek:
/// berawalan "Diambil dari" dsb. atau nama sumber yang dikenal = sumber.
/// Baris lain dianggap catatan, supaya penjelasan tidak pernah hilang.
WordNotes splitWordNotes(String? raw) {
  final sources = <String>[];
  final notes = <String>[];
  for (final line in (raw ?? '').split('\n')) {
    final text = line.trim();
    final prefix = _sourcePrefix.firstMatch(text);
    if (prefix != null) {
      sources.add(text.substring(prefix.end));
    } else if (_knownSource.hasMatch(text)) {
      sources.add(text);
    } else {
      notes.add(line.trimRight());
    }
  }
  final note = notes.join('\n').trim();
  return (
    source: sources.isEmpty ? null : sources.join(', '),
    note: note.isEmpty ? null : note,
  );
}
