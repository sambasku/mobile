// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) => _CommentDto(
  id: json['id'] as String,
  wordId: json['word_id'] as String,
  userId: json['user_id'] as String,
  username: json['username'] as String?,
  displayName: json['display_name'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  isVerifier: json['is_verifier'] as bool? ?? false,
  isSponsor: json['is_sponsor'] as bool? ?? false,
  sponsorTier: json['sponsor_tier'] as String?,
  displayedRoleBadge: json['displayed_role_badge'] as String?,
  body: json['body'] as String?,
  audioUrl: json['audio_url'] as String?,
  audioMimeType: json['audio_mime_type'] as String?,
  audioDurationMs: (json['audio_duration_ms'] as num?)?.toInt(),
  image: json['image'] == null
      ? null
      : CommentImageDto.fromJson(json['image'] as Map<String, dynamic>),
  stickerId: json['sticker_id'] as String?,
  createdAt: json['created_at'] as String?,
  upvotes: (json['upvotes'] as num?)?.toInt() ?? 0,
  downvotes: (json['downvotes'] as num?)?.toInt() ?? 0,
  status: json['status'] as String?,
  isEdited: json['is_edited'] as bool? ?? false,
  updatedAt: json['updated_at'] as String?,
  lemmaLinks: json['lemma_links'] as List<dynamic>? ?? const [],
);

Map<String, dynamic> _$CommentDtoToJson(_CommentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'word_id': instance.wordId,
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'avatar_url': instance.avatarUrl,
      'is_verifier': instance.isVerifier,
      'is_sponsor': instance.isSponsor,
      'sponsor_tier': instance.sponsorTier,
      'displayed_role_badge': instance.displayedRoleBadge,
      'body': instance.body,
      'audio_url': instance.audioUrl,
      'audio_mime_type': instance.audioMimeType,
      'audio_duration_ms': instance.audioDurationMs,
      'image': instance.image,
      'sticker_id': instance.stickerId,
      'created_at': instance.createdAt,
      'upvotes': instance.upvotes,
      'downvotes': instance.downvotes,
      'status': instance.status,
      'is_edited': instance.isEdited,
      'updated_at': instance.updatedAt,
      'lemma_links': instance.lemmaLinks,
    };
