# Implementasi kolom nama kontributor di SQLite mobile

Catatan kerja untuk menyesuaikan app Flutter setelah dataset publik
`sambasku/database` mengekspor `contributor_name`.

Status saat catatan ini ditulis: **app belum membaca kolom itu**.
Detail offline tidak mengisi `createdBy`. Detail online tetap dari API
(`username` + `display_name` + `role`). Jangan ubah mapper sebelum
rilis sqlite yang punya kolom, atau buat mapper tahan kolom absen.

Catatan saudara di PDF: `kamus-sambas-pdf/IMPLEMENT-CONTRIB-NAME.md`.

## Apa yang berubah di dataset

Repo [sambasku/database](https://github.com/sambasku/database) menambah
kolom nullable `contributor_name TEXT`. `schema_version` tetap **1**.

Ada di tabel:

- `words`
- `meanings`
- `meaning_translations`
- `examples`
- `word_variants`
- `lexical_relations`
- `pronunciations`
- `word_images`
- `word_audios`

Isi kolom = **nama tampilan saja**. Tidak ada user id, username, email,
avatar, atau role. Tabel `users` dan kolom `created_by` tetap tidak ada
di sqlite publik.

| Kondisi | `contributor_name` |
| --- | --- |
| User login | `display_name` (fallback `username` jika kosong) |
| Tamu + nama di form | `guest_display_name` |
| Impor massal Anonim + `support_name` | nama dukungan sesi |
| Tamu tanpa nama | `Anonim` |
| Impor CSV | `Pengimpor Data CSV` |
| `created_by` kosong | `NULL` |
| Akun terhapus | nama terakhir tetap |

Nama verifikator **tidak** diekspor. Lisensi data: CC BY-SA 4.0.

Rilis aktif dataset saat catatan: **v8**. Bundle app:
`assets/data/bundle_meta.json` masih `release_version: 7`,
`schema_version: 1`. Kolom nama baru muncul di rilis dataset
**berikutnya**. Runtime unduh rilis baru dari
`metadata/active.json` setelah `release_version` naik.

## Dampak ke mobile hari ini

App **tidak crash** pada sqlite lama maupun baru:

- [`lemma_dataset_updater.dart`](lib/features/dictionary/data/dataset/lemma_dataset_updater.dart)
  menolak dataset hanya jika `schemaVersion != 1`. Kolom nullable =
  non-breaking. `supportedSchemaVersion` **jangan** dinaikkan.
- Query lokal: kolom eksplisit, atau `SELECT w.*` / `SELECT m.*` /
  `db.query()`. Mapper hanya baca key yang dikenal. `contributor_name`
  ekstra diabaikan.
- [`_mapDetail`](lib/features/dictionary/data/datasources/dictionary_local_datasource.dart)
  tidak mengisi `createdBy`. [`_loadMeanings`](lib/features/dictionary/data/datasources/dictionary_local_datasource.dart)
  tidak mengisi `WordMeaning.createdBy`.
- Tes FFI [`dictionary_local_datasource_ffi_test.dart`](test/features/dictionary/dictionary_local_datasource_ffi_test.dart)
  buka sqlite bundle lama. Tetap hijau tanpa ganti asset, selama mapper
  tahan kolom absen.

Yang **tidak** terjadi: app lama menolak dataset baru, search/detail
rusak, wajib naik `min_app_version`.

## Kenapa UI online tidak bisa dipakai mentah

Kredit detail kata memakai [`WordVerifier`](lib/features/dictionary/domain/entities/word_detail.dart):

- `username` wajib
- `displayName`
- `role`
- `avatarUrl` opsional

[`_attributionName`](lib/features/dictionary/presentation/dictionary_labels.dart)
mengembalikan `null` jika `username` kosong. Sheet atribusi dan taut
profil memakai `isLinkablePublicUsername(username)`.

Baris "oleh …" per makna di
[`word_detail_page.dart`](lib/features/dictionary/presentation/pages/word_detail_page.dart)
hanya tampil jika `isLinkablePublicUsername(contributor.username)`.

Dataset **tidak** bawa username. Jangan isi `username` palsu dari
`contributor_name` (bisa tabrakan handle orang lain, taut profil salah).

Arah yang aman:

1. Tambah field opsional nama offline, misalnya `contributorName` di
   `WordDetail` / `WordMeaning` / media, **atau**
2. Longgarkan label atribusi: tampilkan `displayName` meski `username`
   kosong, tanpa taut profil.

Online tetap pakai payload API. Offline pakai `contributor_name`.
Jangan campur: jangan panggil API hanya untuk isi nama jika sedang
fallback lokal, kecuali memang online.

`verifiedBy` offline tetap kosong. Dataset tidak bawa nama verifikator.

## Syarat mulai coding

1. Boleh mulai mapper **tahan kolom absen** sebelum rilis dataset
   (bundle v7 / unduhan v8 tetap jalan).
2. Untuk uji nama nyata: unduh sqlite rilis yang punya kolom, lalu:

```bash
sqlite3 path/database.sqlite "PRAGMA table_info(words);"
```

Harus ada `contributor_name`.

3. Jangan naikkan `LemmaDatasetConstants.supportedSchemaVersion`.
4. Jangan query `created_by` / tabel `users`.

## Perubahan yang disarankan

### 1. Datasource lokal

File: [`dictionary_local_datasource.dart`](lib/features/dictionary/data/datasources/dictionary_local_datasource.dart)

- `_mapDetail`: baca `w['contributor_name']` jika key ada dan teks
  tidak kosong.
- `_loadMeanings`: baca `m['contributor_name']`.
- Opsional: translations, examples, variants, pronunciations, images,
  audios. Default cukup **lemma + makna** untuk label atribusi detail.
- Key absen (sqlite lama) = `null`, jangan throw.

`SELECT w.*` / `SELECT m.*` sudah membawa kolom baru tanpa ubah SQL.
Cukup mapping.

### 2. Entity + label

- Simpan nama offline tanpa memaksa `WordVerifier.username`.
- [`creatorAttributionLabel`](lib/features/dictionary/presentation/dictionary_labels.dart):
  jika `createdBy` null tapi `contributorName` terisi, pakai
  `l10n.dictAttributionCreatedBy(name)` (key ARB sudah ada).
- Nama tampil = data, bukan chrome. Tidak perlu key ARB baru kecuali
  ada kalimat UI baru.
- Jangan taut profil tanpa username.
- Per makna: tampilkan nama meski username kosong; taut hanya jika
  username publik ada (jalur online).

`speaker_name` di audio/pelafalan tetap nama penutur, bukan
`contributor_name`.

### 3. Hybrid online / lokal

[`dictionary_repository_impl.dart`](lib/features/dictionary/data/repositories/dictionary_repository_impl.dart)
sudah remote dulu, lokal jika remote gagal. Setelah mapper lokal isi
nama, fallback offline menampilkan "Diusulkan oleh …" tanpa profil.

Jangan timpa detail online yang sudah punya `createdBy` lengkap.

### 4. Bundle asset (opsional, terpisah)

Salin sqlite rilis baru ke `assets/data/database.sqlite` +
`bundle_meta.json` hanya saat memang update bundle. Slice nama tidak
wajib ganti asset: runtime unduh rilis baru.

### 5. Tes

- FFI / unit datasource: sqlite **tanpa** `contributor_name` → detail
  tetap ter-map, nama null.
- Sqlite **dengan** kolom → `contributorName` terisi.
- Label: nama tanpa username → teks atribusi tampil, tidak navigasi
  profil.
- Online: regresi `createdBy` API tidak berubah.

Gate:

```bash
cd mobile
flutter analyze lib test
flutter test test/features/dictionary/
```

Analyzer 0 issue. String UI baru = key ARB `app_id.arb` +
`app_id_SBS.arb`.

Analytics: jika hanya mengisi label yang sudah ada, event lama cukup.
Layar/CTA baru = event `AnalyticsEvents` di sesi yang sama.

## Yang tidak dikerjakan di catatan ini

- Export / Release dataset (repo `database`)
- Kredit PDF (lihat `IMPLEMENT-CONTRIB-NAME.md`)
- Nama verifikator di sqlite
- Taut profil offline
- Menyalin bundle sqlite ke asset app

## Cek selesai

- [ ] Mapper lokal baca `contributor_name` jika kolom ada
- [ ] Sqlite lama (tanpa kolom) tetap buka detail
- [ ] Label offline tampil nama, tanpa taut profil palsu
- [ ] Online tetap `createdBy` API + taut username
- [ ] `supportedSchemaVersion` tetap 1
- [ ] Tidak ada query `created_by` / tabel `users`
- [ ] `flutter analyze lib test` hijau
