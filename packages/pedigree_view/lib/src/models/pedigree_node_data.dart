import 'package:flutter/widgets.dart';

/// Satu baris fakta di kartu (mis. lahir, wafat): label kiri, nilai kanan,
/// detail opsional di bawah.
class PedigreeNodeFact {
  const PedigreeNodeFact({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;
}

/// Tampilan satu orang di node kanvas (bebas dari domain aplikasi).
class PedigreeNodeData {
  const PedigreeNodeData({
    required this.id,
    required this.primaryLabel,
    this.secondaryLabel,
    this.sortKey,
    this.facts = const [],
    this.accentColor,
    this.ageLabel,
    this.birthDateLabel,
  });

  final String id;
  final String primaryLabel;
  final String? secondaryLabel;

  /// Urutan dalam kelompok orangtua yang sama (kiri = lebih kecil).
  /// Default [primaryLabel] huruf kecil. App isi dari tanggal lahir.
  final String? sortKey;

  /// Baris fakta lama. Kartu kanvas sekarang memakai [ageLabel] dan [birthDateLabel].
  final List<PedigreeNodeFact> facts;

  /// Garis warna di dasar kartu (mis. jenis kelamin). `null` = warna border.
  final Color? accentColor;

  /// Usia singkat di kiri baris meta. Kosong bila tahun lahir tidak terbaca.
  final String? ageLabel;

  /// Tanggal lahir di kanan baris meta.
  final String? birthDateLabel;

  String get effectiveSortKey => sortKey ?? primaryLabel.toLowerCase();
}
