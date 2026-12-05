// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tutur_adat.entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TuturAdatCategory _$TuturAdatCategoryFromJson(Map<String, dynamic> json) =>
    TuturAdatCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TuturAdatCategoryToJson(TuturAdatCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'sort_order': instance.sortOrder,
    };

TuturAdatTag _$TuturAdatTagFromJson(Map<String, dynamic> json) => TuturAdatTag(
  id: json['id'] as String,
  slug: json['slug'] as String,
  name: json['name'] as String,
);

Map<String, dynamic> _$TuturAdatTagToJson(TuturAdatTag instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
    };

TuturAdatAuthor _$TuturAdatAuthorFromJson(Map<String, dynamic> json) =>
    TuturAdatAuthor(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isVerifier: json['is_verifier'] as bool? ?? false,
    );

Map<String, dynamic> _$TuturAdatAuthorToJson(TuturAdatAuthor instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'avatar_url': instance.avatarUrl,
      'is_verifier': instance.isVerifier,
    };

TuturAdatEntryListItem _$TuturAdatEntryListItemFromJson(
  Map<String, dynamic> json,
) => TuturAdatEntryListItem(
  id: json['id'] as String,
  slug: json['slug'] as String,
  title: json['title'] as String,
  tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
  status: json['status'] as String,
  categoryId: json['category_id'] as String?,
  category: json['category'] == null
      ? null
      : TuturAdatCategory.fromJson(json['category'] as Map<String, dynamic>),
  author: json['author'] == null
      ? null
      : TuturAdatAuthor.fromJson(json['author'] as Map<String, dynamic>),
  publishedAt: json['published_at'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$TuturAdatEntryListItemToJson(
  TuturAdatEntryListItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'title': instance.title,
  'category_id': instance.categoryId,
  'category': instance.category,
  'tags': instance.tags,
  'author': instance.author,
  'status': instance.status,
  'published_at': instance.publishedAt,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

TuturAdatEntry _$TuturAdatEntryFromJson(Map<String, dynamic> json) =>
    TuturAdatEntry(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      bodyMd: json['body_md'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      categoryId: json['category_id'] as String?,
      category: json['category'] == null
          ? null
          : TuturAdatCategory.fromJson(
              json['category'] as Map<String, dynamic>,
            ),
      author: json['author'] == null
          ? null
          : TuturAdatAuthor.fromJson(json['author'] as Map<String, dynamic>),
      publishedAt: json['published_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      clapTotal: (json['clap_total'] as num?)?.toInt() ?? 0,
      myClapCount: (json['my_clap_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TuturAdatEntryToJson(TuturAdatEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'body_md': instance.bodyMd,
      'category_id': instance.categoryId,
      'category': instance.category,
      'tags': instance.tags,
      'author': instance.author,
      'status': instance.status,
      'published_at': instance.publishedAt,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'clap_total': instance.clapTotal,
      'my_clap_count': instance.myClapCount,
    };

TuturAdatClapResult _$TuturAdatClapResultFromJson(Map<String, dynamic> json) =>
    TuturAdatClapResult(
      count: (json['count'] as num).toInt(),
      clapTotal: (json['clap_total'] as num).toInt(),
    );

Map<String, dynamic> _$TuturAdatClapResultToJson(
  TuturAdatClapResult instance,
) => <String, dynamic>{
  'count': instance.count,
  'clap_total': instance.clapTotal,
};

TuturAdatEntryPage _$TuturAdatEntryPageFromJson(Map<String, dynamic> json) =>
    TuturAdatEntryPage(
      items: (json['items'] as List<dynamic>)
          .map(
            (e) => TuturAdatEntryListItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      nextCursor: json['next_cursor'] as String?,
      hasMore: json['has_more'] as bool? ?? false,
    );

Map<String, dynamic> _$TuturAdatEntryPageToJson(TuturAdatEntryPage instance) =>
    <String, dynamic>{
      'items': instance.items,
      'next_cursor': instance.nextCursor,
      'has_more': instance.hasMore,
    };

TuturAdatCategoryList _$TuturAdatCategoryListFromJson(
  Map<String, dynamic> json,
) => TuturAdatCategoryList(
  items: (json['items'] as List<dynamic>)
      .map((e) => TuturAdatCategory.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$TuturAdatCategoryListToJson(
  TuturAdatCategoryList instance,
) => <String, dynamic>{'items': instance.items};

TuturAdatTagList _$TuturAdatTagListFromJson(Map<String, dynamic> json) =>
    TuturAdatTagList(
      items: (json['items'] as List<dynamic>)
          .map((e) => TuturAdatTag.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TuturAdatTagListToJson(TuturAdatTagList instance) =>
    <String, dynamic>{'items': instance.items};

TuturAdatContributionPayload _$TuturAdatContributionPayloadFromJson(
  Map<String, dynamic> json,
) => TuturAdatContributionPayload(
  title: json['title'] as String,
  bodyMd: json['body_md'] as String,
  categoryId: json['category_id'] as String,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$TuturAdatContributionPayloadToJson(
  TuturAdatContributionPayload instance,
) => <String, dynamic>{
  'title': instance.title,
  'body_md': instance.bodyMd,
  'category_id': instance.categoryId,
  'tags': instance.tags,
};

SubmitTuturAdatContributionPayload _$SubmitTuturAdatContributionPayloadFromJson(
  Map<String, dynamic> json,
) => SubmitTuturAdatContributionPayload(
  kind: json['kind'] as String,
  title: json['title'] as String,
  bodyMd: json['body_md'] as String,
  categoryId: json['category_id'] as String,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  entryId: json['entry_id'] as String?,
);

Map<String, dynamic> _$SubmitTuturAdatContributionPayloadToJson(
  SubmitTuturAdatContributionPayload instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'title': instance.title,
  'body_md': instance.bodyMd,
  'category_id': instance.categoryId,
  'tags': instance.tags,
  'entry_id': instance.entryId,
};

TuturAdatMyContributionItem _$TuturAdatMyContributionItemFromJson(
  Map<String, dynamic> json,
) => TuturAdatMyContributionItem(
  id: json['id'] as String,
  kind: json['kind'] as String,
  status: json['status'] as String,
  entryId: json['entry_id'] as String?,
  entrySlug: json['entry_slug'] as String?,
  entryTitle: json['entry_title'] as String?,
  payload: json['payload'] == null
      ? null
      : TuturAdatContributionPayload.fromJson(
          json['payload'] as Map<String, dynamic>,
        ),
  revisionNote: json['revision_note'] as String?,
  rejectReasonCode: json['reject_reason_code'] as String?,
  rejectReasonText: json['reject_reason_text'] as String?,
  resultEntryId: json['result_entry_id'] as String?,
  createdAt: json['created_at'] as String?,
  reviewedAt: json['reviewed_at'] as String?,
);

Map<String, dynamic> _$TuturAdatMyContributionItemToJson(
  TuturAdatMyContributionItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': instance.kind,
  'status': instance.status,
  'entry_id': instance.entryId,
  'entry_slug': instance.entrySlug,
  'entry_title': instance.entryTitle,
  'payload': instance.payload,
  'revision_note': instance.revisionNote,
  'reject_reason_code': instance.rejectReasonCode,
  'reject_reason_text': instance.rejectReasonText,
  'result_entry_id': instance.resultEntryId,
  'created_at': instance.createdAt,
  'reviewed_at': instance.reviewedAt,
};

TuturAdatMyContributionPage _$TuturAdatMyContributionPageFromJson(
  Map<String, dynamic> json,
) => TuturAdatMyContributionPage(
  items: (json['items'] as List<dynamic>)
      .map(
        (e) => TuturAdatMyContributionItem.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  nextCursor: json['next_cursor'] as String?,
  hasMore: json['has_more'] as bool? ?? false,
);

Map<String, dynamic> _$TuturAdatMyContributionPageToJson(
  TuturAdatMyContributionPage instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
  'has_more': instance.hasMore,
};
