import '../../domain/meaning_source.dart';

/// Satu makna di form usul. Terjemahan dan penjelasan arti berdiri sendiri:
/// cukup salah satu yang terisi.
class ContributeMeaning {
  const ContributeMeaning({
    this.translation = '',
    this.definition = '',
    this.wordClassId,
    this.kbbi,
  });

  final String translation;
  final String definition;

  /// Null = kelas kata bawaan (`umum`).
  final String? wordClassId;

  /// Pilihan KBBI terakhir. Null = ditulis sendiri.
  final KbbiMeaningSnapshot? kbbi;

  bool get hasTranslation => translation.trim().isNotEmpty;

  /// `-` = penanda API untuk penjelasan arti yang kosong.
  bool get hasDefinition => !const {'', '-'}.contains(definition.trim());

  /// Belum bisa dikirim: terjemahan dan penjelasan arti sama-sama kosong.
  bool get isEmpty => !hasTranslation && !hasDefinition;

  ContributeMeaning withDefinition(String value) => ContributeMeaning(
    translation: translation,
    definition: value,
    wordClassId: wordClassId,
    kbbi: kbbi,
  );

  ContributeMeaning withWordClass(String? id) => ContributeMeaning(
    translation: translation,
    definition: definition,
    wordClassId: id,
    kbbi: kbbi,
  );

  /// Terjemahan diganti ke kata lain: isian yang masih persis dari KBBI ikut
  /// dibuang. Isian yang sudah diubah pengguna tetap. Terjemahan yang
  /// dikosongkan tidak membuang apa pun.
  ContributeMeaning withTranslation(String value) {
    final snap = kbbi;
    final text = value.trim();
    final stale =
        snap != null && text.isNotEmpty && text != snap.padanan.trim();
    return ContributeMeaning(
      translation: value,
      definition: stale && definition.trim() == snap.definition.trim()
          ? ''
          : definition,
      wordClassId: stale && wordClassId == snap.wordClassId
          ? null
          : wordClassId,
      kbbi: kbbi,
    );
  }

  /// Isi dari satu pilihan KBBI. [wordClassId] null = kelasnya tidak dikenal,
  /// jadi kelas yang sudah dipilih tetap.
  ContributeMeaning withKbbi({
    required String lemma,
    required String definition,
    String? wordClassId,
  }) {
    final padanan = lemma.trim();
    return ContributeMeaning(
      translation: padanan.isEmpty ? translation : padanan,
      definition: definition.trim(),
      wordClassId: wordClassId ?? this.wordClassId,
      kbbi: KbbiMeaningSnapshot(
        padanan: padanan,
        definition: definition.trim(),
        wordClassId: wordClassId,
      ),
    );
  }

  MeaningSource get source => resolveMeaningSource(
    snapshot: kbbi,
    padanan: translation,
    definition: definition,
    wordClassId: wordClassId,
  );
}
