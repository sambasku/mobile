import '../../../../l10n/app_localizations.dart';

/// Kolom yang boleh lewat `POST .../ops`, selaras `OP_FIELDS` di API.
const bejelujorSyncFieldsByEntity = <String, List<String>>{
  'tree': ['title'],
  'person': [
    'name',
    'given',
    'surname',
    'prefix',
    'suffix',
    'nickname',
    'sex',
    'is_living',
    'notes',
  ],
  'family': ['partner1_id', 'partner2_id', 'relation_status', 'marriage_kind'],
  'family_child': ['pedigree', 'sort_order'],
  'event': [
    'person_id',
    'family_id',
    'type',
    'title',
    'date_text',
    'date_kind',
    'date_from',
    'date_to',
    'place',
  ],
  'appellation': ['person_id', 'value', 'sort_order'],
  'person_title': [
    'person_id',
    'title',
    'granted_by',
    'note',
    'sort_order',
    'date_text',
    'date_kind',
    'date_from',
    'date_to',
  ],
  'clan': ['name'],
  'person_clan': ['person_id', 'clan_id', 'acquired_kind', 'sort_order'],
};

Map<String, Object?> filterBejelujorSyncFields(
  String entity,
  Map<String, Object?> fields,
) {
  final allowed = bejelujorSyncFieldsByEntity[entity];
  if (allowed == null) return {};
  return Map.fromEntries(
    fields.entries.where((e) => allowed.contains(e.key)),
  );
}

String bejelujorSyncFieldLabel(AppLocalizations l10n, String fieldKey) {
  return switch (fieldKey) {
    'title' => l10n.bejelujorSyncFieldTitle,
    'name' => l10n.bejelujorSyncFieldName,
    'given' => l10n.bejelujorSyncFieldGiven,
    'surname' => l10n.bejelujorSyncFieldSurname,
    'prefix' => l10n.bejelujorSyncFieldPrefix,
    'suffix' => l10n.bejelujorSyncFieldSuffix,
    'nickname' => l10n.bejelujorSyncFieldNickname,
    'sex' => l10n.bejelujorSyncFieldSex,
    'is_living' => l10n.bejelujorSyncFieldIsLiving,
    'notes' => l10n.bejelujorSyncFieldNotes,
    'partner1_id' => l10n.bejelujorSyncFieldPartner1,
    'partner2_id' => l10n.bejelujorSyncFieldPartner2,
    'relation_status' => l10n.bejelujorSyncFieldRelationStatus,
    'marriage_kind' => l10n.bejelujorSyncFieldMarriageKind,
    'pedigree' => l10n.bejelujorSyncFieldPedigree,
    'sort_order' => l10n.bejelujorSyncFieldSortOrder,
    'person_id' => l10n.bejelujorSyncFieldPersonId,
    'family_id' => l10n.bejelujorSyncFieldFamilyId,
    'type' => l10n.bejelujorSyncFieldEventType,
    'date_text' => l10n.bejelujorSyncFieldDateText,
    'date_kind' => l10n.bejelujorSyncFieldDateKind,
    'date_from' => l10n.bejelujorSyncFieldDateFrom,
    'date_to' => l10n.bejelujorSyncFieldDateTo,
    'place' => l10n.bejelujorSyncFieldPlace,
    'value' => l10n.bejelujorSyncFieldValue,
    'granted_by' => l10n.bejelujorSyncFieldGrantedBy,
    'note' => l10n.bejelujorSyncFieldNote,
    'clan_id' => l10n.bejelujorSyncFieldClanId,
    'acquired_kind' => l10n.bejelujorSyncFieldAcquiredKind,
    _ => fieldKey,
  };
}

String bejelujorSyncFieldDisplayValue(AppLocalizations l10n, String key, Object? v) {
  if (v == null) return l10n.bejelujorSyncFieldEmpty;
  if (key == 'is_living') {
    return switch (v) {
      1 || '1' => l10n.bejelujorSyncFieldLivingYes,
      0 || '0' => l10n.bejelujorSyncFieldLivingNo,
      _ => '$v',
    };
  }
  return '$v';
}