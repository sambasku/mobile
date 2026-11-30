// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MyProfileDto _$MyProfileDtoFromJson(Map<String, dynamic> json) =>
    _MyProfileDto(
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      bio: json['bio'] as String?,
      speakerStatus: json['speaker_status'] as String?,
      regionId: json['region_id'] as String?,
      villageId: json['village_id'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      hasReadContributionGuide:
          json['has_read_contribution_guide'] as bool? ?? false,
      requiresConsent: json['requires_consent'] as bool? ?? false,
      notifyStreakReminder: json['notify_streak_reminder'] as bool? ?? true,
      notifyLevelUp: json['notify_level_up'] as bool? ?? true,
      isVerifier: json['is_verifier'] as bool? ?? false,
      isSponsor: json['is_sponsor'] as bool? ?? false,
      sponsorTier: json['sponsor_tier'] as String?,
      displayedRoleBadge: json['displayed_role_badge'] as String?,
      usernameChangedAt: json['username_changed_at'] as String?,
      usernameChangeAllowedAt: json['username_change_allowed_at'] as String?,
      usernameChangeCooldownDays:
          (json['username_change_cooldown_days'] as num?)?.toInt() ?? 7,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$MyProfileDtoToJson(_MyProfileDto instance) =>
    <String, dynamic>{
      'username': instance.username,
      'display_name': instance.displayName,
      'bio': instance.bio,
      'speaker_status': instance.speakerStatus,
      'region_id': instance.regionId,
      'village_id': instance.villageId,
      'avatar_url': instance.avatarUrl,
      'has_read_contribution_guide': instance.hasReadContributionGuide,
      'requires_consent': instance.requiresConsent,
      'notify_streak_reminder': instance.notifyStreakReminder,
      'notify_level_up': instance.notifyLevelUp,
      'is_verifier': instance.isVerifier,
      'is_sponsor': instance.isSponsor,
      'sponsor_tier': instance.sponsorTier,
      'displayed_role_badge': instance.displayedRoleBadge,
      'username_changed_at': instance.usernameChangedAt,
      'username_change_allowed_at': instance.usernameChangeAllowedAt,
      'username_change_cooldown_days': instance.usernameChangeCooldownDays,
      'phone': instance.phone,
    };

_UpdateMyProfileRequestDto _$UpdateMyProfileRequestDtoFromJson(
  Map<String, dynamic> json,
) => _UpdateMyProfileRequestDto(
  username: json['username'] as String?,
  displayName: json['display_name'] as String?,
  bio: json['bio'] as String?,
  speakerStatus: json['speaker_status'] as String?,
  regionId: json['region_id'] as String?,
  villageId: json['village_id'] as String?,
  hasReadContributionGuide: json['has_read_contribution_guide'] as bool?,
  notifyStreakReminder: json['notify_streak_reminder'] as bool?,
  notifyLevelUp: json['notify_level_up'] as bool?,
  displayedRoleBadge: json['displayed_role_badge'] as String?,
);

Map<String, dynamic> _$UpdateMyProfileRequestDtoToJson(
  _UpdateMyProfileRequestDto instance,
) => <String, dynamic>{
  'username': ?instance.username,
  'display_name': instance.displayName,
  'bio': instance.bio,
  'speaker_status': ?instance.speakerStatus,
  'region_id': instance.regionId,
  'village_id': instance.villageId,
  'has_read_contribution_guide': ?instance.hasReadContributionGuide,
  'notify_streak_reminder': ?instance.notifyStreakReminder,
  'notify_level_up': ?instance.notifyLevelUp,
  'displayed_role_badge': ?instance.displayedRoleBadge,
};
