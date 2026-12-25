import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../suggest_edit/domain/suggest_category.dart';
import '../../suggest_edit/presentation/suggest_edit_labels.dart';
import '../domain/entities/review_contribution.dart';
import '../domain/entities/word_suggestion_review.dart';

/// Label tipe entity review (domain cuma simpan kode stabil).
String reviewEntityLabel(String entityType, AppLocalizations l10n) =>
    switch (entityType) {
      'word' => l10n.reviewEntityWord,
      'pronunciation' => l10n.reviewEntityPronunciation,
      'word_image' => l10n.reviewEntityWordImage,
      'word_audio' => l10n.reviewEntityWordAudio,
      'example' => l10n.reviewEntityExample,
      'meaning' => l10n.reviewEntityMeaning,
      _ => l10n.reviewEntityOther,
    };

String reviewStatusLabel(String status, AppLocalizations l10n) =>
    switch (status) {
      'pending' => l10n.reviewStatusPending,
      'approved' => l10n.reviewStatusApproved,
      'rejected' => l10n.reviewStatusRejected,
      'corrected' => l10n.reviewStatusCorrected,
      _ => status,
    };

/// Judul baris: lemma, atau label entity bila lemma kosong.
String reviewTitle(ReviewItem item, AppLocalizations l10n) {
  final lemma = item.wordLemma?.trim();
  if (lemma != null && lemma.isNotEmpty) return lemma;
  return reviewEntityLabel(item.entityType, l10n);
}

/// Judul kartu detail: lemma kontribusi, fallback lemma di entity, baru label tipe.
/// Jangan tampilkan kode mentah seperti "meaning" di UI.
String reviewDetailTitle(ReviewDetail detail, AppLocalizations l10n) {
  final fromContribution = detail.contribution.wordLemma?.trim();
  if (fromContribution != null && fromContribution.isNotEmpty) {
    return fromContribution;
  }
  final entity = detail.entity;
  for (final key in const ['wordLemma', 'word_lemma', 'lemma']) {
    final raw = entity[key]?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
  }
  return reviewEntityLabel(detail.contribution.entityType, l10n);
}

/// Entity anak gagal dimuat (API null → map kosong) - preview kosong menyesatkan.
bool reviewEntityPayloadMissing(ReviewDetail detail) {
  final entity = detail.entity;
  if (entity['payload_missing'] == true || entity['payloadMissing'] == true) {
    return true;
  }
  if (detail.contribution.entityType == 'word') {
    final lemma = entity['lemma']?.toString().trim();
    return entity.isEmpty || lemma == null || lemma.isEmpty;
  }
  if (entity.isEmpty) return true;
  final data = entity['data'];
  final hasData = data is Map && data.isNotEmpty;
  final hasId = entity['id'] != null;
  return !hasData && !hasId;
}

/// Nama tampilan kontributor; fallback username lalu label netral.
String reviewContributorLabel(ReviewItem item, AppLocalizations l10n) =>
    item.contributorLabel ?? l10n.reviewContributorFallback;

String reviewSuggestionContributorLabel(
  WordSuggestionSummary item,
  AppLocalizations l10n,
) =>
    item.contributorLabel ?? l10n.reviewContributorFallback;

/// Jenis usulan edit ("Ubah makna"). Kode lama tanpa kategori memakai
/// `reason` dari server, yang isinya label dari kode itu.
String reviewSuggestionKindLabel(
  String reasonCode,
  String reason,
  AppLocalizations l10n,
) {
  for (final category in SuggestCategory.values) {
    if (category.code == reasonCode) return suggestCategoryLabel(category, l10n);
  }
  return reason.trim().isEmpty ? l10n.reviewChangeHintFallback : reason.trim();
}

/// Ringkasan isi usulan edit ("lemma, makna (2)").
String reviewSuggestionChangeHint(
  WordSuggestionSummary item,
  AppLocalizations l10n,
) {
  final parts = <String>[
    if (item.summaryLemma?.isNotEmpty == true) l10n.reviewChangeHintLemma,
    if (item.summaryNotes?.isNotEmpty == true) l10n.reviewChangeHintNotes,
    if (item.meaningsCount > 0) l10n.reviewChangeHintMeanings(item.meaningsCount),
    if (item.examplesCount > 0) l10n.reviewChangeHintExamples(item.examplesCount),
    if (item.imagesCount > 0) l10n.reviewChangeHintImages(item.imagesCount),
  ];
  return parts.isEmpty ? l10n.reviewChangeHintFallback : parts.join(', ');
}

/// Filter riwayat verifikasi (value API + label locale aktif).
List<({String? value, String label})> reviewHistoryStatusFilters(
  AppLocalizations l10n,
) =>
    [
      (value: null, label: l10n.reviewStatusAll),
      (value: 'approved', label: l10n.reviewStatusApproved),
      (value: 'rejected', label: l10n.reviewStatusRejected),
      (value: 'corrected', label: l10n.reviewStatusCorrected),
      (value: 'pending', label: l10n.reviewStatusReopened),
    ];

/// Satu baris meta "status · kontributor".
String reviewStatusContributorLine(
  ReviewItem item,
  AppLocalizations l10n,
) =>
    '${reviewStatusLabel(item.status, l10n)} · '
    '${reviewContributorLabel(item, l10n)}';
