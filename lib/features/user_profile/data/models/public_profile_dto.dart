import 'package:freezed_annotation/freezed_annotation.dart';
part 'public_profile_dto.freezed.dart';
part 'public_profile_dto.g.dart';

@freezed
abstract class PublicProfileDto with _$PublicProfileDto {
  const factory PublicProfileDto({
    /// ID publik untuk laporan/blokir. Opsional sampai API selalu kirim.
    @JsonKey(name: 'user_id') String? userId,
    required String username,
    @JsonKey(name: 'display_name') String? displayName,
    String? bio,

    /// `native` | `learner` | null.
    @JsonKey(name: 'speaker_status') String? speakerStatus,
    required String role,
    @JsonKey(name: 'is_verifier') @Default(false) bool isVerifier,
    @JsonKey(name: 'is_sponsor') @Default(false) bool isSponsor,
    @JsonKey(name: 'sponsor_tier') String? sponsorTier,
    @JsonKey(name: 'displayed_role_badge') String? displayedRoleBadge,
    @JsonKey(name: 'joined_at') required String joinedAt,
    @JsonKey(name: 'avatar_url') String? avatarUrl,

    /// URL aset bingkai profil aktif (achievement reward_type profile_border).
    @JsonKey(name: 'active_border_url') String? activeBorderUrl,
    @JsonKey(name: 'active_border_asset_kind')
    @Default('image')
    String activeBorderAssetKind,
    required PublicProfileStatsDto stats,
    PublicProfileLevelingDto? leveling,
    @JsonKey(name: 'is_following') @Default(false) bool isFollowing,
    @JsonKey(name: 'followers_count') @Default(0) int followersCount,
    @JsonKey(name: 'following_count') @Default(0) int followingCount,

    /// `true`/`false` hanya bila viewer mengikuti. Selain itu `null`.
    @JsonKey(name: 'notify_bekesah') bool? notifyBekesah,
  }) = _PublicProfileDto;

  factory PublicProfileDto.fromJson(Map<String, dynamic> json) =>
      _$PublicProfileDtoFromJson(json);
}

@freezed
abstract class PublicProfileStatsDto with _$PublicProfileStatsDto {
  const factory PublicProfileStatsDto({
    @JsonKey(name: 'contributions_approved')
    @Default(0)
    int contributionsApproved,
    @JsonKey(name: 'words_approved') @Default(0) int wordsApproved,
    @JsonKey(name: 'corrections_approved') @Default(0) int correctionsApproved,
    @JsonKey(name: 'verifications_done') @Default(0) int verificationsDone,
    @JsonKey(name: 'comments_published') @Default(0) int commentsPublished,
  }) = _PublicProfileStatsDto;

  factory PublicProfileStatsDto.fromJson(Map<String, dynamic> json) =>
      _$PublicProfileStatsDtoFromJson(json);
}

@freezed
abstract class PublicProfileLevelingDto with _$PublicProfileLevelingDto {
  const factory PublicProfileLevelingDto({
    @Default(0) int points,
    @Default(1) int level,
    @JsonKey(name: 'next_level_points') int? nextLevelPoints,
    @JsonKey(name: 'title_code') @Default('peninjau') String titleCode,
    @Default(0) int exploration,
    @Default(0) int accuracy,
    @Default(0) int depth,
    @JsonKey(name: 'streak_days') @Default(0) int streakDays,
    @JsonKey(name: 'streak_active_today') bool? streakActiveToday,
  }) = _PublicProfileLevelingDto;

  factory PublicProfileLevelingDto.fromJson(Map<String, dynamic> json) =>
      _$PublicProfileLevelingDtoFromJson(json);
}

@freezed
abstract class PublicActivityItemDto with _$PublicActivityItemDto {
  const factory PublicActivityItemDto({
    required String id,
    required String kind,
    @JsonKey(name: 'occurred_at') required String occurredAt,
    @JsonKey(name: 'word_id') String? wordId,
    @JsonKey(name: 'target_type') String? targetType,
    String? lemma,
    required String summary,
    @Default('public') String visibility,
    @JsonKey(name: 'preview_image_url') String? previewImageUrl,

    /// #512: mode Tujuman (`daily` | `practice`).
    String? mode,
  }) = _PublicActivityItemDto;

  factory PublicActivityItemDto.fromJson(Map<String, dynamic> json) =>
      _$PublicActivityItemDtoFromJson(json);
}

@freezed
abstract class PublicActivityMetaDto with _$PublicActivityMetaDto {
  const factory PublicActivityMetaDto({
    required int limit,
    @JsonKey(name: 'next_cursor') String? nextCursor,
    @JsonKey(name: 'has_more') required bool hasMore,
  }) = _PublicActivityMetaDto;

  factory PublicActivityMetaDto.fromJson(Map<String, dynamic> json) =>
      _$PublicActivityMetaDtoFromJson(json);
}

@freezed
abstract class PublicActivityDto with _$PublicActivityDto {
  const factory PublicActivityDto({
    @Default(<PublicActivityItemDto>[]) List<PublicActivityItemDto> items,
    PublicActivityMetaDto? meta,
  }) = _PublicActivityDto;

  factory PublicActivityDto.fromJson(Map<String, dynamic> json) =>
      _$PublicActivityDtoFromJson(json);
}

@freezed
abstract class MentionSuggestItemDto with _$MentionSuggestItemDto {
  const factory MentionSuggestItemDto({
    required String id,
    required String username,
    @JsonKey(name: 'display_name') String? displayName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
  }) = _MentionSuggestItemDto;

  factory MentionSuggestItemDto.fromJson(Map<String, dynamic> json) =>
      _$MentionSuggestItemDtoFromJson(json);
}

@freezed
abstract class MentionSuggestDto with _$MentionSuggestDto {
  const factory MentionSuggestDto({
    @Default(<MentionSuggestItemDto>[]) List<MentionSuggestItemDto> items,
  }) = _MentionSuggestDto;

  factory MentionSuggestDto.fromJson(Map<String, dynamic> json) =>
      _$MentionSuggestDtoFromJson(json);
}
