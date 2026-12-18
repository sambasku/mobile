import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../l10n/app_localizations.dart';

/// Kategori curated tab Eksplorasi (v1 statis; konten API belakangan).
///
/// [title] dan [subtitle] sengaja TIDAK disimpan di sini - label tinggal di
/// ARB lewat [titleOf] / [subtitleOf] supaya domain bebas bahasa.
class ExploreCategory {
  const ExploreCategory({
    required this.id,
    required this.icon,
    this.comingSoon = true,
  });

  final String id;
  final IconData icon;

  /// Konten API belum ada - kartu tetap tampil sebagai sasaran app.
  final bool comingSoon;

  /// Ikon ilustrasi SVG di `assets/images/explore_icons/` (null = Lucide saja).
  String? get iconAsset => switch (id) {
    'wilayah' => 'assets/images/explore_icons/wilayah.svg',
    'wisata' => 'assets/images/explore_icons/wisata.svg',
    'kuliner' => 'assets/images/explore_icons/kuliner.svg',
    'usaha' => 'assets/images/explore_icons/usaha.svg',
    'acara' => 'assets/images/explore_icons/acara.svg',
    'pantun' => 'assets/images/explore_icons/pantun.svg',
    'hiburan' => 'assets/images/explore_icons/hiburan.svg',
    'ensiklopedia' => 'assets/images/explore_icons/ensiklopedia.svg',
    'layanan' => 'assets/images/explore_icons/layanan.svg',
    'karya' => 'assets/images/explore_icons/karya.svg',
    'komunitas' => 'assets/images/explore_icons/komunitas.svg',
    'bejelujor' => 'assets/images/explore_icons/bejelujor.svg',
    'statistik' => 'assets/images/explore_icons/statistik.svg',
    'bekesah' => 'assets/images/explore_icons/bekesah.svg',
    _ => null,
  };

  /// Judul kategori sesuai bahasa aktif.
  String titleOf(AppLocalizations l10n) => switch (id) {
    'wilayah' => l10n.exploreCategoryWilayah,
    'wisata' => l10n.exploreCategoryWisata,
    'kuliner' => l10n.exploreCategoryKuliner,
    'usaha' => l10n.usahaTitle,
    'layanan' => l10n.exploreCategoryLayanan,
    'karya' => l10n.exploreCategoryKarya,
    'acara' => l10n.exploreCategoryAcara,
    'pantun' => l10n.exploreCategoryPantun,
    'hiburan' => l10n.exploreCategoryPermainan,
    'ensiklopedia' => l10n.exploreCategoryEnsiklopedia,
    'komunitas' => l10n.exploreCategoryKomunitas,
    'bejelujor' => l10n.exploreCategoryBejelujor,
    'statistik' => l10n.exploreCategoryDataStatistik,
    'bekesah' => l10n.exploreCategoryBekesah,
    _ => id,
  };

  /// Subjudul kategori sesuai bahasa aktif.
  String subtitleOf(AppLocalizations l10n) => switch (id) {
    'wilayah' => l10n.exploreCategoryWilayahSubtitle,
    'wisata' => l10n.exploreCategoryWisataSubtitle,
    'kuliner' => l10n.exploreCategoryKulinerSubtitle,
    'usaha' => l10n.exploreCategoryUsahaSubtitle,
    'layanan' => l10n.exploreCategoryLayananSubtitle,
    'karya' => l10n.exploreCategoryKaryaSubtitle,
    'acara' => l10n.exploreCategoryAcaraSubtitle,
    'pantun' => l10n.exploreCategoryPantunSubtitle,
    'hiburan' => l10n.exploreCategoryPermainanSubtitle,
    'ensiklopedia' => l10n.exploreCategoryEnsiklopediaSubtitle,
    'komunitas' => l10n.exploreCategoryKomunitasSubtitle,
    'bejelujor' => l10n.exploreCategoryBejelujorSubtitle,
    'statistik' => l10n.exploreCategoryDataStatistikSubtitle,
    'bekesah' => l10n.exploreCategoryBekesahSubtitle,
    _ => '',
  };

  static const List<ExploreCategory> all = [
    // Aktif
    ExploreCategory(
      id: 'wilayah',
      icon: FLucideIcons.signpost,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'wisata',
      icon: FLucideIcons.mapPinned,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'kuliner',
      icon: FLucideIcons.utensilsCrossed,
      comingSoon: false,
    ),
    ExploreCategory(id: 'usaha', icon: FLucideIcons.store, comingSoon: false),
    ExploreCategory(
      id: 'acara',
      icon: FLucideIcons.calendarDays,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'pantun',
      icon: FLucideIcons.feather,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'hiburan',
      icon: FLucideIcons.gamepad2,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'ensiklopedia',
      icon: FLucideIcons.bookOpen,
      comingSoon: false,
    ),
    ExploreCategory(id: 'layanan', icon: FLucideIcons.phone, comingSoon: false),
    ExploreCategory(
      id: 'karya',
      icon: FLucideIcons.clapperboard,
      comingSoon: false,
    ),
    // Komunitas - direktori organisasi / perkumpulan di Kabupaten Sambas.
    ExploreCategory(
      id: 'komunitas',
      icon: FLucideIcons.users,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'bejelujor',
      icon: FLucideIcons.gitBranch,
      comingSoon: false,
    ),
    ExploreCategory(
      id: 'bekesah',
      icon: FLucideIcons.scrollText,
      comingSoon: false,
    ),
    // Segera hadir: tile tampil lewat toggle "Lihat yang segera hadir".
    ExploreCategory(
      id: 'statistik',
      icon: FLucideIcons.chartColumn,
      comingSoon: true,
    ),
  ];

  static ExploreCategory? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
