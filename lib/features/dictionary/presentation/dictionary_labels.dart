import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../../shared/utils/public_account_name.dart';
import '../domain/entities/word_detail.dart';
import '../domain/entities/word_summary.dart';

/// Label UI untuk kode `usage_labels` (domain simpan kode stabil saja).
String usageLabelLabel(String code, AppLocalizations l10n) => switch (code) {
  'kasar' => l10n.dictUsageKasar,
  'tabu' => l10n.dictUsageTabu,
  'informal' => l10n.dictUsageInformal,
  'halus' => l10n.dictUsageHalus,
  'seksual' => l10n.dictUsageSeksual,
  'diskriminatif' => l10n.dictUsageDiskriminatif,
  _ => code,
};

String wordTypeLabel(String wordType, AppLocalizations l10n) =>
    switch (wordType) {
      'idiom' => l10n.dictWordTypeIdiom,
      'peribahasa' => l10n.dictWordTypeProverb,
      'ungkapan' => l10n.dictWordTypeExpression,
      _ => l10n.dictWordTypeWord,
    };

String wordDetailTypeLabel(WordDetail detail, AppLocalizations l10n) =>
    wordTypeLabel(detail.wordType, l10n);

String wordSummaryTypeLabel(WordSummary word, AppLocalizations l10n) =>
    wordTypeLabel(word.wordType, l10n);

/// Nama kelas kata yang mudah dipahami. Null = tidak memberi info ke pembaca
/// (`umum`, `dsb`, atau belum diisi), jadi labelnya disembunyikan.
String? wordClassLabel(WordMeaning meaning, AppLocalizations l10n) {
  final name = meaning.wordClassName?.trim();
  return switch (meaning.wordClassCode?.trim().toLowerCase()) {
    'umum' || 'dsb' => null,
    'n' => l10n.dictWordClassNoun,
    'v' => l10n.dictWordClassVerb,
    'adj' => l10n.dictWordClassAdjective,
    'adv' => l10n.dictWordClassAdverb,
    'num' => l10n.dictWordClassNumeral,
    'pron' => l10n.dictWordClassPronoun,
    'prep' => l10n.dictWordClassPreposition,
    'konj' => l10n.dictWordClassConjunction,
    'interj' => l10n.dictWordClassInterjection,
    'art' => l10n.dictWordClassArticle,
    'part' => l10n.dictWordClassParticle,
    _ => name == null || name.isEmpty ? null : name,
  };
}

String relationLabel(String relationType, AppLocalizations l10n) =>
    switch (relationType) {
      'synonym' => l10n.dictRelationSynonym,
      'antonym' => l10n.dictRelationAntonym,
      'has_component' => l10n.dictRelationComponent,
      'see_also' => l10n.dictRelationSeeAlso,
      'derived_from' => l10n.dictRelationDerivedFrom,
      'variant_of' => l10n.dictRelationVariantOf,
      'nonstandard_of' => l10n.dictRelationNonstandardOf,
      _ => relationType,
    };

/// Label untuk `appears_in` (relasi masuk). Arah kebalikan dari
/// [relationLabel]: mis. `derived_from` = kata yang diturunkan DARI lemma ini.
String appearsInRelationLabel(String relationType, AppLocalizations l10n) =>
    switch (relationType) {
      'synonym' => l10n.dictRelationSynonym,
      'antonym' => l10n.dictRelationAntonym,
      'has_component' => l10n.dictAppearsHasComponent,
      'see_also' => l10n.dictRelationSeeAlso,
      'derived_from' => l10n.dictAppearsDerivedFrom,
      'variant_of' => l10n.dictAppearsVariantOf,
      'nonstandard_of' => l10n.dictAppearsNonstandardOf,
      _ => relationType,
    };

String variantTypeLabel(String variantType, AppLocalizations l10n) =>
    switch (variantType) {
      'alternative' => l10n.dictVariantAlternative,
      'inflection' => l10n.dictVariantInflection,
      'derivation' => l10n.dictVariantDerivation,
      'reduplication' => l10n.dictVariantReduplication,
      _ => variantType,
    };

/// Baris atribusi "Diusulkan oleh X" / "Diverifikasi oleh X".
String? creatorAttributionLabel(WordDetail detail, AppLocalizations l10n) {
  final name =
      _attributionName(detail.createdBy) ??
      _offlineContributorName(detail.contributorName);
  return name == null ? null : l10n.dictAttributionCreatedBy(name);
}

String? _offlineContributorName(String? raw) {
  final name = raw?.trim();
  if (name == null || name.isEmpty) return null;
  return name;
}

String? verifierAttributionLabel(WordDetail detail, AppLocalizations l10n) {
  final name = _attributionName(detail.verifiedBy);
  return name == null ? null : l10n.dictAttributionVerifiedBy(name);
}

String? combinedAttributionLabel(WordDetail detail, AppLocalizations l10n) {
  if (!detail.authoredAndVerifiedBySamePerson) return null;
  final name = _attributionName(detail.verifiedBy ?? detail.createdBy);
  return name == null ? null : l10n.dictAttributionCreatedAndVerifiedBy(name);
}

/// Nama penutur; fallback label anonim.
String displaySpeaker(WordAudio audio, AppLocalizations l10n) {
  final name = audio.speakerName?.trim();
  return (name == null || name.isEmpty) ? l10n.dictSpeakerAnonymous : name;
}

String? _attributionName(WordVerifier? person) {
  if (person == null || person.username.isEmpty) return null;
  final name = person.displayName.trim().isNotEmpty
      ? person.displayName.trim()
      : person.username;
  return displayPublicUsername(name);
}
