/// Lucuti sintaks Markdown menjadi teks biasa untuk snippet kartu, share text,
/// preview ringkas di form, dan pemeriksaan panjang teks murni.
String stripMarkdownToPlainText(
  String markdown, {
  bool singleLine = true,
}) {
  if (markdown.trim().isEmpty) return '';

  var out = markdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

  // Fenced code blocks: buang pagar ```, pertahankan isi bila ada.
  out = out.replaceAllMapped(
    RegExp(r'```[^\n]*\n([\s\S]*?)```', multiLine: true),
    (m) => (m.group(1) ?? '').trim(),
  );
  // Inline code.
  out = out.replaceAllMapped(RegExp(r'`([^`]+)`'), (m) => m.group(1) ?? '');
  // Gambar `![alt](url)` -> ambil alt (abaikan jika kosong/placeholder).
  out = out.replaceAllMapped(
    RegExp(r'!\[([^\]]*)\]\([^)\s]+(?:\s+"[^"]*")?\)'),
    (m) => (m.group(1) ?? '').trim(),
  );
  // Tautan `[label](url)` -> ambil label.
  out = out.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\([^)\s]+(?:\s+"[^"]*")?\)'),
    (m) => m.group(1) ?? '',
  );
  // Baris separator tabel `| --- | --- |`.
  out = out.replaceAll(
    RegExp(r'^\s*\|?(?:\s*:?-{3,}:?\s*\|)+\s*:?-{3,}:?\s*\|?\s*$',
        multiLine: true),
    '',
  );
  // Garis horizontal `---`, `***`, `___`.
  out = out.replaceAll(
    RegExp(r'^\s*([-*_])(?:\s*\1){2,}\s*$', multiLine: true),
    '',
  );
  // Heading `# ...`.
  out = out.replaceAll(RegExp(r'^\s{0,3}#{1,6}\s+', multiLine: true), '');
  // Blockquote `> `.
  out = out.replaceAll(RegExp(r'^\s{0,3}>\s?', multiLine: true), '');
  // Prefix daftar bullet & bernomor (hanya saat singleLine agar teks mengalir).
  if (singleLine) {
    out = out.replaceAll(
      RegExp(r'^\s*(?:[-*+]|\d+\.)\s+', multiLine: true),
      '',
    );
  }
  // Pipe tabel.
  out = out.replaceAllMapped(
    RegExp(r'^\s*\|.*\|\s*$', multiLine: true),
    (m) => (m.group(0) ?? '').replaceAll('|', ' '),
  );
  // Bold, italic, strikethrough.
  out = out.replaceAllMapped(
    RegExp(r'(\*\*|__)(.+?)\1'),
    (m) => m.group(2) ?? '',
  );
  out = out.replaceAllMapped(
    RegExp(r'~~(.+?)~~'),
    (m) => m.group(1) ?? '',
  );
  out = out.replaceAllMapped(
    RegExp(r'(?<!\w)(\*|_)([^*_\n]+?)\1(?!\w)'),
    (m) => m.group(2) ?? '',
  );

  if (singleLine) {
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
  return out
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trimRight())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
