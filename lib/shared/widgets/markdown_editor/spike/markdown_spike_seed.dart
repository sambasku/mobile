/// Seed markdown untuk uji spike editor (GFM: heading, list, tabel, gambar).
const kMarkdownSpikeSeedBody = '''
# Judul contoh

Paragraf pembuka dengan **tebal**, *miring*, dan ~~coret~~.

## Daftar

- Satu
- Dua
- Tiga

## Tabel

| Kolom 1 | Kolom 2 |
| --- | --- |
| A | B |
| C | D |

> Kutipan singkat untuk uji blockquote.

`kode inline` dan fenced:

```
blok kode
```

---

Tautan: [SambasKu](https://sambasku.com)
''';

const kMarkdownSpikeSeedTitle = 'Artikel uji spike editor';
const kMarkdownSpikeSeedExcerpt =
    'Ringkasan singkat untuk preview hero seperti halaman detail.';
