# Storybook layar

Membuka layar asli SambasKu dengan data contoh, tanpa server dan tanpa login.
Dipakai untuk screenshot konten dan simulasi. Folder ini di luar `lib/`, jadi
tidak ikut ke build staging maupun production.

## Ekspor PNG (tanpa simulator)

```bash
flutter test --dart-define=SCREENSHOT_MODE=true storybook/export.dart
```

Hasilnya `build/storybook/<layar>-<light|dark>.png`, ukuran 1179 x 2556.

Satu layar atau satu tema saja:

```bash
flutter test --dart-define=SCREENSHOT_MODE=true \
  --dart-define=STORY=beranda --dart-define=THEME=light storybook/export.dart
```

## Coba di simulator atau HP

```bash
flutter run --flavor staging --dart-define=SCREENSHOT_MODE=true -t storybook/main.dart
```

Pilih layar dari daftar. Ketuk dua kali di status bar untuk kembali ke daftar.
Sesi login di perangkat tidak dibaca dan tidak ditimpa.

## Menambah atau mengubah

- Layar baru: satu baris di `stories.dart`.
- Isi layar: `sample_api.dart`. Kalau ada endpoint yang belum punya data,
  ekspor mencetak `belum ada data contoh untuk ...`.

## Batasan

Peta dan foto dari internet tidak tampil di PNG. Peta tetap dimuat oleh
komponen native saat dibuka di simulator atau HP.
