import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/widgets/attachment_images_field.dart';

/// Isi form usul perubahan yang disimpan di perangkat.
class SuggestEditDraft {
  const SuggestEditDraft({
    required this.categoryCode,
    required this.meaningId,
    required this.wordClassId,
    required this.wordType,
    required this.addDefinition,
    required this.addPadanan,
    required this.addWordClassId,
    required this.sentence,
    required this.sentenceTranslation,
    required this.exampleId,
    required this.pronunciation,
    required this.pronunciationId,
    required this.synonym,
    required this.antonym,
    required this.relation,
    required this.variant,
    required this.groupName,
    required this.groupMembers,
    required this.lemma,
    required this.notes,
    required this.reasonText,
    required this.topicCategoryIds,
    required this.usageLabels,
    required this.removeImageIds,
    required this.setPrimaryImageId,
    required this.removeRelationIds,
    required this.removeVariants,
    required this.leaveGroupIds,
    required this.addImages,
    required this.replacementImages,
    required this.meaningDrafts,
  });

  final String? categoryCode;
  final String? meaningId;
  final String? wordClassId;
  final String wordType;
  final String addDefinition;
  final String addPadanan;
  final String? addWordClassId;
  final String sentence;
  final String sentenceTranslation;
  final String? exampleId;
  final String pronunciation;
  final String? pronunciationId;
  final String synonym;
  final String antonym;
  final String relation;
  final String variant;
  final String groupName;
  final String groupMembers;
  final String lemma;
  final String notes;
  final String reasonText;
  final List<String> topicCategoryIds;
  final List<String> usageLabels;
  final List<String> removeImageIds;
  final String? setPrimaryImageId;
  final List<String> removeRelationIds;
  final Map<String, String> removeVariants;
  final List<String> leaveGroupIds;
  final List<AttachmentImageSlot> addImages;
  final List<AttachmentImageSlot> replacementImages;
  final Map<String, ({String definition, String padanan})> meaningDrafts;

  bool get hasContent {
    // lemma/notes selalu terisi dari detail - bukan sinyal draft.
    if (categoryCode != null ||
        reasonText.trim().isNotEmpty ||
        addDefinition.trim().isNotEmpty ||
        addPadanan.trim().isNotEmpty ||
        sentence.trim().isNotEmpty ||
        sentenceTranslation.trim().isNotEmpty ||
        pronunciation.trim().isNotEmpty ||
        synonym.trim().isNotEmpty ||
        antonym.trim().isNotEmpty ||
        relation.trim().isNotEmpty ||
        variant.trim().isNotEmpty ||
        groupName.trim().isNotEmpty ||
        groupMembers.trim().isNotEmpty ||
        removeImageIds.isNotEmpty ||
        removeRelationIds.isNotEmpty ||
        removeVariants.isNotEmpty ||
        leaveGroupIds.isNotEmpty ||
        addImages.isNotEmpty ||
        replacementImages.isNotEmpty ||
        setPrimaryImageId != null) {
      return true;
    }
    for (final m in meaningDrafts.values) {
      if (m.definition.trim().isNotEmpty || m.padanan.trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    'categoryCode': categoryCode,
    'meaningId': meaningId,
    'wordClassId': wordClassId,
    'wordType': wordType,
    'addDefinition': addDefinition,
    'addPadanan': addPadanan,
    'addWordClassId': addWordClassId,
    'sentence': sentence,
    'sentenceTranslation': sentenceTranslation,
    'exampleId': exampleId,
    'pronunciation': pronunciation,
    'pronunciationId': pronunciationId,
    'synonym': synonym,
    'antonym': antonym,
    'relation': relation,
    'variant': variant,
    'groupName': groupName,
    'groupMembers': groupMembers,
    'lemma': lemma,
    'notes': notes,
    'reasonText': reasonText,
    'topicCategoryIds': topicCategoryIds,
    'usageLabels': usageLabels,
    'removeImageIds': removeImageIds,
    'setPrimaryImageId': setPrimaryImageId,
    'removeRelationIds': removeRelationIds,
    'removeVariants': removeVariants,
    'leaveGroupIds': leaveGroupIds,
    'addImages': encodeAttachmentSlotsForDraft(addImages),
    'replacementImages': encodeAttachmentSlotsForDraft(replacementImages),
    'meaningDrafts': {
      for (final e in meaningDrafts.entries)
        e.key: {'definition': e.value.definition, 'padanan': e.value.padanan},
    },
  };

  static SuggestEditDraft fromJson(Map<String, dynamic> map) {
    List<String> strList(Object? raw) {
      if (raw is! List) return const [];
      return [
        for (final item in raw)
          if (item is String && item.isNotEmpty) item,
      ];
    }

    final meaningDrafts = <String, ({String definition, String padanan})>{};
    final mdRaw = map['meaningDrafts'];
    if (mdRaw is Map) {
      for (final e in mdRaw.entries) {
        final v = e.value;
        if (v is! Map) continue;
        meaningDrafts['${e.key}'] = (
          definition: v['definition']?.toString() ?? '',
          padanan: v['padanan']?.toString() ?? '',
        );
      }
    }
    final removeVariants = <String, String>{};
    final rvRaw = map['removeVariants'];
    if (rvRaw is Map) {
      for (final e in rvRaw.entries) {
        removeVariants['${e.key}'] = '${e.value}';
      }
    }
    return SuggestEditDraft(
      categoryCode: map['categoryCode']?.toString(),
      meaningId: map['meaningId']?.toString(),
      wordClassId: map['wordClassId']?.toString(),
      wordType: map['wordType']?.toString() ?? 'word',
      addDefinition: map['addDefinition']?.toString() ?? '',
      addPadanan: map['addPadanan']?.toString() ?? '',
      addWordClassId: map['addWordClassId']?.toString(),
      sentence: map['sentence']?.toString() ?? '',
      sentenceTranslation: map['sentenceTranslation']?.toString() ?? '',
      exampleId: map['exampleId']?.toString(),
      pronunciation: map['pronunciation']?.toString() ?? '',
      pronunciationId: map['pronunciationId']?.toString(),
      synonym: map['synonym']?.toString() ?? '',
      antonym: map['antonym']?.toString() ?? '',
      relation: map['relation']?.toString() ?? '',
      variant: map['variant']?.toString() ?? '',
      groupName: map['groupName']?.toString() ?? '',
      groupMembers: map['groupMembers']?.toString() ?? '',
      lemma: map['lemma']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      reasonText: map['reasonText']?.toString() ?? '',
      topicCategoryIds: strList(map['topicCategoryIds']),
      usageLabels: strList(map['usageLabels']),
      removeImageIds: strList(map['removeImageIds']),
      setPrimaryImageId: map['setPrimaryImageId']?.toString(),
      removeRelationIds: strList(map['removeRelationIds']),
      removeVariants: removeVariants,
      leaveGroupIds: strList(map['leaveGroupIds']),
      addImages: decodeAttachmentSlotsFromDraft(map['addImages']),
      replacementImages: decodeAttachmentSlotsFromDraft(
        map['replacementImages'],
      ),
      meaningDrafts: meaningDrafts,
    );
  }
}
