import 'package:ulid/ulid.dart';

import '../data/bejelujor_sync_api.dart';

class BejelujorHistoryItem {
  const BejelujorHistoryItem({
    required this.id,
    required this.entity,
    required this.entityId,
    required this.rev,
    required this.op,
    required this.before,
    required this.after,
    required this.actorUserId,
    required this.at,
  });

  final String id;
  final String entity;
  final String entityId;
  final int rev;
  final String op;
  final Map<String, Object?>? before;
  final Map<String, Object?>? after;
  final String actorUserId;
  final String at;

  factory BejelujorHistoryItem.fromJson(Map<String, dynamic> json) {
    Map<String, Object?>? mapOf(Object? raw) {
      if (raw is! Map) return null;
      return Map<String, Object?>.from(raw);
    }

    return BejelujorHistoryItem(
      id: json['id'] as String,
      entity: json['entity'] as String,
      entityId: json['entity_id'] as String,
      rev: (json['rev'] as num).toInt(),
      op: json['op'] as String,
      before: mapOf(json['before']),
      after: mapOf(json['after']),
      actorUserId: json['actor_user_id'] as String,
      at: json['at'] as String,
    );
  }
}

const _personFields = [
  'name',
  'given',
  'surname',
  'prefix',
  'suffix',
  'nickname',
  'sex',
  'is_living',
  'notes',
];

Map<String, Object?> _pick(String entity, Map<String, Object?>? row) {
  if (row == null) return {};
  final allowed = switch (entity) {
    'tree' => const ['title'],
    'person' => _personFields,
    'family' => const [
      'partner1_id',
      'partner2_id',
      'relation_status',
      'marriage_kind',
    ],
    'family_child' => const ['pedigree', 'sort_order'],
    'event' => const [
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
    'appellation' => const ['person_id', 'value', 'sort_order'],
    'person_title' => const [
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
    'clan' => const ['name'],
    'person_clan' => const [
      'person_id',
      'clan_id',
      'acquired_kind',
      'sort_order',
    ],
    _ => const <String>[],
  };
  return {
    for (final key in allowed)
      if (row.containsKey(key)) key: row[key],
  };
}

/// Op reverse dari entri history (mirror API `history-rollback.ts`).
BejelujorSyncOp? reverseOpFromHistory(
  BejelujorHistoryItem item, {
  required int baseRev,
}) {
  final opId = Ulid().toString();
  if (item.op == 'create') {
    if (item.entity == 'family_child') {
      final parts = item.entityId.split('|');
      if (parts.length != 2) return null;
      return BejelujorSyncOp(
        opId: opId,
        entity: item.entity,
        action: 'delete',
        familyId: parts[0],
        personId: parts[1],
        baseRev: baseRev,
      );
    }
    return BejelujorSyncOp(
      opId: opId,
      entity: item.entity,
      action: 'delete',
      id: item.entityId,
      baseRev: baseRev,
    );
  }

  final fields = _pick(item.entity, item.before);
  if (item.entity == 'tree' && fields['title'] is! String) return null;
  if (item.entity != 'tree' && fields.isEmpty && item.op == 'update') {
    return null;
  }

  if (item.entity == 'family_child') {
    final parts = item.entityId.split('|');
    if (parts.length != 2) return null;
    return BejelujorSyncOp(
      opId: opId,
      entity: item.entity,
      action: 'upsert',
      familyId: parts[0],
      personId: parts[1],
      baseRev: baseRev,
      fields: fields,
    );
  }

  return BejelujorSyncOp(
    opId: opId,
    entity: item.entity,
    action: 'upsert',
    id: item.entityId,
    baseRev: baseRev,
    fields: fields,
  );
}
