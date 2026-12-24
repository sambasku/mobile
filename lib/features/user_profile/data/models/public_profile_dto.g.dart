// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PublicProfileDto _$PublicProfileDtoFromJson(
  Map<String, dynamic> json,
) => _PublicProfileDto(
  userId: json['user_id'] as String?,
  username: json['username'] as String,
  displayName: json['display_name'] as String?,
  bio: json['bio'] as String?,
  speakerStatus: json['speaker_status'] as String?,
  role: json['role'] as String,
  isVerifier: json['is_verifier'] as bool? ?? false,
  isSponsor: json['is_sponsor'] as bool? ?? false,
  sponsorTier: json['sponsor_tier'] as String?,
  displayedRoleBadge: json['displayed_role_badge'] as String?,
  joinedAt: json['joined_at'] as String,
  avatarUrl: json['avatar_url'] as String?,
  activeBorderUrl: json['active_border_url'] as String?,
  activeBorderAssetKind: json['active_border_asset_kind'] as String? ?? 'image',
  stats: PublicProfileStatsDto.fromJson(json['stats'] as Map<String, dynamic>),
  leveling: json['leveling'] == null
      ? null
      : PublicProfileLevelingDto.fromJson(
          json['leveling'] as Map<String, dynamic>,
        ),
  isFollowing: json['is_following'] as bool? ?? false,
  followersCount: (json['followers_count'] as num?)?.toInt() ?? 0,
  followingCount: (json['following_count'] as num?)?.toInt() ?? 0,
  notifyBekesah: json['notify_bekesah'] as bool?,
);

Map<String, dynamic> _$PublicProfileDtoToJson(_PublicProfileDto instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'bio': instance.bio,
      'speaker_status': instance.speakerStatus,
      'role': instance.role,
      'is_verifier': instance.isVerifier,
      'is_sponsor': instance.isSponsor,
      'sponsor_tier': instance.sponsorTier,
      'displayed_role_badge': instance.displayedRoleBadge,
      'joined_at': instance.joinedAt,
      'avatar_url': instance.avatarUrl,
      'active_border_url': instance.activeBorderUrl,
      'active_border_asset_kind': instance.activeBorderAssetKind,
      'stats': instance.stats,
      'leveling': instance.leveling,
      'is_following': instance.isFollowing,
      'followers_count': instance.followersCount,
      'following_count': instance.followingCount,
      'notify_bekesah': instance.notifyBekesah,
    };

_PublicProfileStatsDto _$PublicProfileStatsDtoFromJson(
  Map<String, dynamic> json,
) => _PublicProfileStatsDto(
  contributionsApproved: (json['contributions_approved'] as num?)?.toInt() ?? 0,
  wordsApproved: (json['words_approved'] as num?)?.toInt() ?? 0,
  correctionsApproved: (json['corrections_approved'] as num?)?.toInt() ?? 0,
  verificationsDone: (json['verifications_done'] as num?)?.toInt() ?? 0,
  commentsPublished: (json['comments_published'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PublicProfileStatsDtoToJson(
  _PublicProfileStatsDto instance,
) => <String, dynamic>{
  'contributions_approved': instance.contributionsApproved,
  'words_approved': instance.wordsApproved,
  'corrections_approved': instance.correctionsApproved,
  'verifications_done': instance.verificationsDone,
  'comments_published': instance.commentsPublished,
};

_PublicProfileLevelingDto _$PublicProfileLevelingDtoFromJson(
  Map<String, dynamic> json,
) => _PublicProfileLevelingDto(
  points: (json['points'] as num?)?.toInt() ?? 0,
  level: (json['level'] as num?)?.toInt() ?? 1,
  nextLevelPoints: (json['next_level_points'] as num?)?.toInt(),
  titleCode: json['title_code'] as String? ?? 'peninjau',
  exploration: (json['exploration'] as num?)?.toInt() ?? 0,
  accuracy: (json['accuracy'] as num?)?.toInt() ?? 0,
  depth: (json['depth'] as num?)?.toInt() ?? 0,
  streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
  streakActiveToday: json['streak_active_today'] as bool?,
);

Map<String, dynamic> _$PublicProfileLevelingDtoToJson(
  _PublicProfileLevelingDto instance,
) => <String, dynamic>{
  'points': instance.points,
  'level': instance.level,
  'next_level_points': instance.nextLevelPoints,
  'title_code': instance.titleCode,
  'exploration': instance.exploration,
  'accuracy': instance.accuracy,
  'depth': instance.depth,
  'streak_days': instance.streakDays,
  'streak_active_today': instance.streakActiveToday,
};

_PublicActivityItemDto _$PublicActivityItemDtoFromJson(
  Map<String, dynamic> json,
) => _PublicActivityItemDto(
  id: json['id'] as String,
  kind: json['kind'] as String,
  occurredAt: json['occurred_at'] as String,
  wordId: json['word_id'] as String?,
  targetType: json['target_type'] as String?,
  lemma: json['lemma'] as String?,
  summary: json['summary'] as String,
  visibility: json['visibility'] as String? ?? 'public',
  previewImageUrl: json['preview_image_url'] as String?,
  mode: json['mode'] as String?,
);

Map<String, dynamic> _$PublicActivityItemDtoToJson(
  _PublicActivityItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': instance.kind,
  'occurred_at': instance.occurredAt,
  'word_id': instance.wordId,
  'target_type': instance.targetType,
  'lemma': instance.lemma,
  'summary': instance.summary,
  'visibility': instance.visibility,
  'preview_image_url': instance.previewImageUrl,
  'mode': instance.mode,
};

_PublicActivityMetaDto _$PublicActivityMetaDtoFromJson(
  Map<String, dynamic> json,
) => _PublicActivityMetaDto(
  limit: (json['limit'] as num).toInt(),
  nextCursor: json['next_cursor'] as String?,
  hasMore: json['has_more'] as bool,
);

Map<String, dynamic> _$PublicActivityMetaDtoToJson(
  _PublicActivityMetaDto instance,
) => <String, dynamic>{
  'limit': instance.limit,
  'next_cursor': instance.nextCursor,
  'has_more': instance.hasMore,
};

_PublicActivityDto _$PublicActivityDtoFromJson(Map<String, dynamic> json) =>
    _PublicActivityDto(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) =>
                    PublicActivityItemDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <PublicActivityItemDto>[],
      meta: json['meta'] == null
          ? null
          : PublicActivityMetaDto.fromJson(
              json['meta'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PublicActivityDtoToJson(_PublicActivityDto instance) =>
    <String, dynamic>{'items': instance.items, 'meta': instance.meta};

_MentionSuggestItemDto _$MentionSuggestItemDtoFromJson(
  Map<String, dynamic> json,
) => _MentionSuggestItemDto(
  id: json['id'] as String,
  username: json['username'] as String,
  displayName: json['display_name'] as String?,
  avatarUrl: json['avatar_url'] as String?,
);

Map<String, dynamic> _$MentionSuggestItemDtoToJson(
  _MentionSuggestItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'display_name': instance.displayName,
  'avatar_url': instance.avatarUrl,
};

_MentionSuggestDto _$MentionSuggestDtoFromJson(Map<String, dynamic> json) =>
    _MentionSuggestDto(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) =>
                    MentionSuggestItemDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <MentionSuggestItemDto>[],
    );

Map<String, dynamic> _$MentionSuggestDtoToJson(_MentionSuggestDto instance) =>
    <String, dynamic>{'items': instance.items};
