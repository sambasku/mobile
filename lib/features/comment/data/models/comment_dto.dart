import 'package:freezed_annotation/freezed_annotation.dart';

import 'comment_image_dto.dart';

part 'comment_dto.freezed.dart';
part 'comment_dto.g.dart';

/// Satu komentar dari list (vote counts) ATAU response create.
/// [body] nullable saat taken_down / deleted_by_author.
@freezed
abstract class CommentDto with _$CommentDto {
  const factory CommentDto({
    required String id,
    @JsonKey(name: 'word_id') required String wordId,
    @JsonKey(name: 'user_id') required String userId,
    String? username,
    @JsonKey(name: 'display_name') String? displayName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'is_verifier') @Default(false) bool isVerifier,
    @JsonKey(name: 'is_sponsor') @Default(false) bool isSponsor,
    @JsonKey(name: 'sponsor_tier') String? sponsorTier,
    @JsonKey(name: 'displayed_role_badge') String? displayedRoleBadge,
    String? body,
    @JsonKey(name: 'audio_url') String? audioUrl,
    @JsonKey(name: 'audio_mime_type') String? audioMimeType,
    @JsonKey(name: 'audio_duration_ms') int? audioDurationMs,
    CommentImageDto? image,
    @JsonKey(name: 'sticker_id') String? stickerId,
    @JsonKey(name: 'created_at') String? createdAt,
    @Default(0) int upvotes,
    @Default(0) int downvotes,
    String? status,
    @JsonKey(name: 'is_edited') @Default(false) bool isEdited,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'lemma_links') @Default([]) List<dynamic> lemmaLinks,
  }) = _CommentDto;

  factory CommentDto.fromJson(Map<String, dynamic> json) =>
      _$CommentDtoFromJson(json);
}
