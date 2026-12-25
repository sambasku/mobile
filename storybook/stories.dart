/// Satu layar di storybook: rute asli aplikasi yang dibuka dengan data contoh.
class Story {
  const Story(this.id, this.title, this.route, {this.loggedIn = true, this.query});

  /// Nama berkas PNG dan nilai `--dart-define=STORY=`.
  final String id;
  final String title;
  final String route;
  final bool loggedIn;

  /// Teks yang diketik otomatis di kolom pertama saat ekspor PNG.
  final String? query;
}

/// Tambah layar baru cukup satu baris di sini. Kalau layarnya kosong, ekspor
/// menyebut endpoint yang belum punya data di `sample_api.dart`.
const stories = <Story>[
  Story('beranda', 'Beranda', '/'),
  Story('cari-kata', 'Cari Kata', '/words', query: 'a'),
  Story('detail-kata', 'Detail kata', '/words/w-misai'),
  Story('eksplorasi', 'Eksplorasi', '/explore'),
  Story('tutur-adat', 'Tutur Adat', '/tutur-adat'),
  Story('pantun', 'Pantun', '/entertainment/pantun'),
  Story('acara', 'Acara', '/acara'),
  Story('periksa-kata', 'Periksa Kata', '/periksa-kata'),
  Story('tujuman', 'Tujuman', '/entertainment/tujuman'),
  Story('pencapaian', 'Pencapaian', '/achievements'),
  Story('profil', 'Profil', '/profile'),
  Story('masuk', 'Masuk', '/login', loggedIn: false),
];
