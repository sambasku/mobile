import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../../shared/domain/word_type_options.dart';
import '../../dictionary/domain/entities/word_detail.dart';
import '../../dictionary/domain/pronunciation_format.dart';
import '../../dictionary/presentation/dictionary_labels.dart';
import '../../review/domain/review_access.dart';
import '../domain/suggest_category.dart';

/// Label kategori usulan (enum domain bebas l10n) -> teks locale aktif.
String suggestCategoryLabel(SuggestCategory c, AppLocalizations l10n) =>
    switch (c) {
      SuggestCategory.changeMeaning => l10n.suggestCategoryChangeMeaning,
      SuggestCategory.changeWordClass => l10n.suggestCategoryChangeWordClass,
      SuggestCategory.changeWordType => l10n.suggestCategoryChangeWordType,
      SuggestCategory.addMeaning => l10n.suggestCategoryAddMeaning,
      SuggestCategory.addExample => l10n.suggestCategoryAddExample,
      SuggestCategory.addPhoto => l10n.suggestCategoryAddPhoto,
      SuggestCategory.changePhoto => l10n.suggestCategoryChangePhoto,
      SuggestCategory.changeExample => l10n.suggestCategoryChangeExample,
      SuggestCategory.changePronunciation =>
        l10n.suggestCategoryChangePronunciation,
      SuggestCategory.synonym => l10n.suggestCategorySynonym,
      SuggestCategory.antonym => l10n.suggestCategoryAntonym,
      SuggestCategory.variantOf => l10n.suggestCategoryVariantOf,
      SuggestCategory.nonstandardOf => l10n.suggestCategoryNonstandardOf,
      SuggestCategory.derivedFrom => l10n.suggestCategoryDerivedFrom,
      SuggestCategory.meaningGroup => l10n.suggestCategoryMeaningGroup,
      SuggestCategory.spellingVariant => l10n.suggestCategorySpellingVariant,
      SuggestCategory.changeCategories => l10n.suggestCategoryChangeCategories,
      SuggestCategory.changeUsageLabels =>
        l10n.suggestCategoryChangeUsageLabels,
      SuggestCategory.lemmaNotes => l10n.suggestCategoryLemmaNotes,
    };

String suggestCategoryDescription(
  SuggestCategory c,
  AppLocalizations l10n,
) => switch (c) {
  SuggestCategory.changeMeaning => l10n.suggestCategoryChangeMeaningDesc,
  SuggestCategory.changeWordClass => l10n.suggestCategoryChangeWordClassDesc,
  SuggestCategory.changeWordType => l10n.suggestCategoryChangeWordTypeDesc,
  SuggestCategory.addMeaning => l10n.suggestCategoryAddMeaningDesc,
  SuggestCategory.addExample => l10n.suggestCategoryAddExampleDesc,
  SuggestCategory.addPhoto => l10n.suggestCategoryAddPhotoDesc,
  SuggestCategory.changePhoto => l10n.suggestCategoryChangePhotoDesc,
  SuggestCategory.changeExample => l10n.suggestCategoryChangeExampleDesc,
  SuggestCategory.changePronunciation =>
    l10n.suggestCategoryChangePronunciationDesc,
  SuggestCategory.synonym => l10n.suggestCategorySynonymDesc,
  SuggestCategory.antonym => l10n.suggestCategoryAntonymDesc,
  SuggestCategory.variantOf => l10n.suggestCategoryVariantOfDesc,
  SuggestCategory.nonstandardOf => l10n.suggestCategoryNonstandardOfDesc,
  SuggestCategory.derivedFrom => l10n.suggestCategoryDerivedFromDesc,
  SuggestCategory.meaningGroup => l10n.suggestCategoryMeaningGroupDesc,
  SuggestCategory.spellingVariant => l10n.suggestCategorySpellingVariantDesc,
  SuggestCategory.changeCategories => l10n.suggestCategoryChangeCategoriesDesc,
  SuggestCategory.changeUsageLabels =>
    l10n.suggestCategoryChangeUsageLabelsDesc,
  SuggestCategory.lemmaNotes => l10n.suggestCategoryLemmaNotesDesc,
};

String suggestCategoryGroupLabel(
  SuggestCategoryGroup group,
  AppLocalizations l10n,
) => switch (group) {
  SuggestCategoryGroup.word => l10n.suggestGroupWord,
  SuggestCategoryGroup.meaning => l10n.suggestGroupMeaning,
  SuggestCategoryGroup.media => l10n.suggestGroupMedia,
  SuggestCategoryGroup.relation => l10n.suggestGroupRelation,
  SuggestCategoryGroup.label => l10n.suggestGroupLabel,
};

/// Kategori yang punya sasaran di kata ini.
List<SuggestCategory> suggestCategoriesFor(WordDetail detail) =>
    availableSuggestCategories(
      hasMeaning: detail.meanings.isNotEmpty,
      hasImage: detail.images.isNotEmpty,
      hasExample: detail.meanings.any((m) => m.examples.isNotEmpty),
      hasPronunciation: detail.pronunciations.isNotEmpty,
    );

String suggestPadananOf(WordMeaning m) =>
    m.translations.firstOrNull?.text ?? '';

/// Satu makna dalam satu baris: "n. makan", atau definisi kalau belum ada
/// terjemahan.
String suggestMeaningLabel(WordMeaning m) {
  final code = m.wordClassCode?.trim() ?? '';
  final padanan = suggestPadananOf(m);
  final text = padanan.isNotEmpty ? padanan : (m.definition ?? '-');
  return code.isEmpty ? text : '$code. $text';
}

/// Isi kata sekarang untuk satu kategori. `null` = belum ada isinya, atau
/// kategori ini hanya menambah.
String? suggestCurrentSummary(
  SuggestCategory category,
  WordDetail detail,
  AppLocalizations l10n,
) {
  String? join(Iterable<String?> parts, [String separator = ', ']) {
    final filled = {
      for (final p in parts)
        if (p != null && p.trim().isNotEmpty) p.trim(),
    };
    return filled.isEmpty ? null : filled.join(separator);
  }

  return switch (category) {
    SuggestCategory.addMeaning ||
    SuggestCategory.addExample ||
    SuggestCategory.addPhoto => null,
    SuggestCategory.lemmaNotes => join([detail.lemma, detail.notes], ' · '),
    SuggestCategory.changePronunciation => join(
      detail.pronunciations.map((p) => pronunciationDisplay(p.value)),
    ),
    SuggestCategory.changeMeaning => join(
      detail.meanings.map(suggestMeaningLabel),
    ),
    SuggestCategory.changeWordClass => join(
      detail.meanings.map((m) => m.wordClassName),
    ),
    SuggestCategory.changeExample => join([
      for (final m in detail.meanings)
        for (final e in m.examples) e.sourceSentence,
    ], ' · '),
    SuggestCategory.changePhoto => l10n.suggestPhotoCount(detail.images.length),
    SuggestCategory.synonym ||
    SuggestCategory.antonym ||
    SuggestCategory.variantOf ||
    SuggestCategory.nonstandardOf ||
    SuggestCategory.derivedFrom => join([
      for (final r in detail.relatedWords)
        if (r.relationType == category.code) r.lemma,
    ]),
    SuggestCategory.spellingVariant => join(detail.variants.map((v) => v.form)),
    SuggestCategory.meaningGroup => join(
      detail.meaningGroups.map((g) => g.name),
    ),
    SuggestCategory.changeCategories => join(
      detail.categories.map((c) => c.name),
    ),
    SuggestCategory.changeUsageLabels => join(
      detail.usageLabels.map((code) => usageLabelLabel(code, l10n)),
    ),
    SuggestCategory.changeWordType => wordTypeOptionLabel(detail.wordType),
  };
}

/// Copy tile "Perbaiki/lengkapi kata" vs "Usulkan perubahan" di detail kata.
({String title, String subtitle}) suggestEditEntryTileCopy(
  String? role,
  AppLocalizations l10n,
) {
  if (isVerifierRole(role)) {
    return (
      title: l10n.suggestEntryTileVerifierTitle,
      subtitle: l10n.suggestEntryTileVerifierSubtitle,
    );
  }
  return (
    title: l10n.suggestEntryTileContributorTitle,
    subtitle: l10n.suggestEntryTileContributorSubtitle,
  );
}

/// Label tombol kirim - berdasarkan role lokal.
({String cta, String ctaBusy}) suggestEditPreSubmitCopy(
  String? role,
  AppLocalizations l10n,
) {
  if (isVerifierRole(role)) {
    return (
      cta: l10n.suggestPreSubmitVerifierCta,
      ctaBusy: l10n.suggestPreSubmitVerifierCtaBusy,
    );
  }
  return (
    cta: l10n.suggestPreSubmitContributorCta,
    ctaBusy: l10n.suggestPreSubmitContributorCtaBusy,
  );
}

/// Apa yang terjadi setelah dikirim, tampil di atas tombol kirim.
String suggestAfterSubmitNote({
  required String? role,
  required SuggestCategory category,
  required bool wordVerified,
  required AppLocalizations l10n,
}) {
  if (isVerifierRole(role)) return l10n.suggestAfterSubmitApplied;
  if (!wordVerified && category.publishesBeforeReview) {
    return l10n.suggestAfterSubmitPublishedFirst;
  }
  return l10n.suggestAfterSubmitQueued;
}

/// Toast setelah submit sukses. [publishedFirst] = tayang dulu, dicek nanti.
String suggestEditSuccessToast({
  required bool selfApplied,
  required bool publishedFirst,
  required String lemma,
  required AppLocalizations l10n,
}) {
  final label = lemma.isEmpty ? l10n.suggestSuccessThisWord : lemma;
  if (selfApplied) return l10n.suggestSuccessApplied(label);
  if (publishedFirst) return l10n.suggestSuccessPublishedPending(label);
  return l10n.suggestSuccessQueued(label);
}
