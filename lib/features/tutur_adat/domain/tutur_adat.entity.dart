import 'package:json_annotation/json_annotation.dart';

part 'tutur_adat.entity.g.dart';

/// Kategori katalog `tutur_adat_categories` (slug, bukan ULID).
@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatCategory {
  const TuturAdatCategory({
    required this.id,
    required this.name,
    this.status,
    this.sortOrder,
  });
  factory TuturAdatCategory.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatCategoryFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatCategoryToJson(this);

  final String id;
  final String name;
  final String? status;
  @JsonKey(name: 'sort_order')
  final int? sortOrder;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatTag {
  const TuturAdatTag({
    required this.id,
    required this.slug,
    required this.name,
  });
  factory TuturAdatTag.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatTagFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatTagToJson(this);

  final String id;
  final String slug;
  final String name;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatAuthor {
  const TuturAdatAuthor({
    @JsonKey(name: 'user_id') required this.userId,
    this.username,
    this.displayName,
    this.avatarUrl,
    @JsonKey(name: 'is_verifier') this.isVerifier = false,
  });
  factory TuturAdatAuthor.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatAuthorFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatAuthorToJson(this);

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerifier;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatEntryListItem {
  const TuturAdatEntryListItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.tags,
    required this.status,
    this.categoryId,
    this.category,
    this.author,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
  });
  factory TuturAdatEntryListItem.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatEntryListItemFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatEntryListItemToJson(this);

  final String id;
  final String slug;
  final String title;
  @JsonKey(name: 'category_id')
  final String? categoryId;
  final TuturAdatCategory? category;
  final List<String> tags;
  final TuturAdatAuthor? author;
  final String status;
  @JsonKey(name: 'published_at')
  final String? publishedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatEntry {
  const TuturAdatEntry({
    required this.id,
    required this.slug,
    required this.title,
    required this.bodyMd,
    required this.tags,
    required this.status,
    this.categoryId,
    this.category,
    this.author,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.clapTotal = 0,
    this.myClapCount,
  });
  factory TuturAdatEntry.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatEntryFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatEntryToJson(this);

  final String id;
  final String slug;
  final String title;
  @JsonKey(name: 'body_md')
  final String bodyMd;
  @JsonKey(name: 'category_id')
  final String? categoryId;
  final TuturAdatCategory? category;
  final List<String> tags;
  final TuturAdatAuthor? author;
  final String status;
  @JsonKey(name: 'published_at')
  final String? publishedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @JsonKey(name: 'clap_total')
  final int clapTotal;
  /// null = tamu; 0-50 = clap user login.
  @JsonKey(name: 'my_clap_count')
  final int? myClapCount;
}

/// Response set clap - `PUT /entries/:id/claps`.
@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatClapResult {
  const TuturAdatClapResult({
    required this.count,
    required this.clapTotal,
  });
  factory TuturAdatClapResult.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatClapResultFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatClapResultToJson(this);

  final int count;
  @JsonKey(name: 'clap_total')
  final int clapTotal;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatEntryPage {
  const TuturAdatEntryPage({
    required this.items,
    @JsonKey(name: 'next_cursor') this.nextCursor,
    @JsonKey(name: 'has_more') this.hasMore = false,
  });
  factory TuturAdatEntryPage.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatEntryPageFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatEntryPageToJson(this);

  final List<TuturAdatEntryListItem> items;
  final String? nextCursor;
  final bool hasMore;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatCategoryList {
  const TuturAdatCategoryList({required this.items});
  factory TuturAdatCategoryList.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatCategoryListFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatCategoryListToJson(this);

  final List<TuturAdatCategory> items;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatTagList {
  const TuturAdatTagList({required this.items});
  factory TuturAdatTagList.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatTagListFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatTagListToJson(this);

  final List<TuturAdatTag> items;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatContributionPayload {
  const TuturAdatContributionPayload({
    required this.title,
    required this.bodyMd,
    required this.categoryId,
    this.tags = const [],
  });
  factory TuturAdatContributionPayload.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatContributionPayloadFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatContributionPayloadToJson(this);

  final String title;
  @JsonKey(name: 'body_md')
  final String bodyMd;
  @JsonKey(name: 'category_id')
  final String categoryId;
  final List<String> tags;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SubmitTuturAdatContributionPayload {
  const SubmitTuturAdatContributionPayload({
    required this.kind,
    required this.title,
    required this.bodyMd,
    required this.categoryId,
    this.tags = const [],
    this.entryId,
  });
  factory SubmitTuturAdatContributionPayload.fromJson(
    Map<String, dynamic> json,
  ) => _$SubmitTuturAdatContributionPayloadFromJson(json);
  Map<String, dynamic> toJson() =>
      _$SubmitTuturAdatContributionPayloadToJson(this);

  final String kind;
  final String title;
  @JsonKey(name: 'body_md')
  final String bodyMd;
  @JsonKey(name: 'category_id')
  final String categoryId;
  final List<String> tags;
  @JsonKey(name: 'entry_id')
  final String? entryId;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatMyContributionItem {
  const TuturAdatMyContributionItem({
    required this.id,
    required this.kind,
    required this.status,
    this.entryId,
    this.entrySlug,
    this.entryTitle,
    this.payload,
    this.revisionNote,
    this.rejectReasonCode,
    this.rejectReasonText,
    this.resultEntryId,
    this.createdAt,
    this.reviewedAt,
  });
  factory TuturAdatMyContributionItem.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatMyContributionItemFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatMyContributionItemToJson(this);

  final String id;
  final String kind;
  final String status;
  @JsonKey(name: 'entry_id')
  final String? entryId;
  @JsonKey(name: 'entry_slug')
  final String? entrySlug;
  @JsonKey(name: 'entry_title')
  final String? entryTitle;
  final TuturAdatContributionPayload? payload;
  @JsonKey(name: 'revision_note')
  final String? revisionNote;
  @JsonKey(name: 'reject_reason_code')
  final String? rejectReasonCode;
  @JsonKey(name: 'reject_reason_text')
  final String? rejectReasonText;
  @JsonKey(name: 'result_entry_id')
  final String? resultEntryId;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'reviewed_at')
  final String? reviewedAt;

  bool get canEdit => status == 'pending' || status == 'needs_revision';

  String get displayTitle {
    final fromPayload = payload?.title.trim();
    if (fromPayload != null && fromPayload.isNotEmpty) return fromPayload;
    final fromEntry = entryTitle?.trim();
    if (fromEntry != null && fromEntry.isNotEmpty) return fromEntry;
    return '';
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TuturAdatMyContributionPage {
  const TuturAdatMyContributionPage({
    required this.items,
    @JsonKey(name: 'next_cursor') this.nextCursor,
    @JsonKey(name: 'has_more') this.hasMore = false,
  });
  factory TuturAdatMyContributionPage.fromJson(Map<String, dynamic> json) =>
      _$TuturAdatMyContributionPageFromJson(json);
  Map<String, dynamic> toJson() => _$TuturAdatMyContributionPageToJson(this);

  final List<TuturAdatMyContributionItem> items;
  final String? nextCursor;
  final bool hasMore;
}
