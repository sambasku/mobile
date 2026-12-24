// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'public_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PublicProfileDto {

/// ID publik untuk laporan/blokir. Opsional sampai API selalu kirim.
@JsonKey(name: 'user_id') String? get userId; String get username;@JsonKey(name: 'display_name') String? get displayName; String? get bio;/// `native` | `learner` | null.
@JsonKey(name: 'speaker_status') String? get speakerStatus; String get role;@JsonKey(name: 'is_verifier') bool get isVerifier;@JsonKey(name: 'is_sponsor') bool get isSponsor;@JsonKey(name: 'sponsor_tier') String? get sponsorTier;@JsonKey(name: 'displayed_role_badge') String? get displayedRoleBadge;@JsonKey(name: 'joined_at') String get joinedAt;@JsonKey(name: 'avatar_url') String? get avatarUrl;/// URL aset bingkai profil aktif (achievement reward_type profile_border).
@JsonKey(name: 'active_border_url') String? get activeBorderUrl;@JsonKey(name: 'active_border_asset_kind') String get activeBorderAssetKind; PublicProfileStatsDto get stats; PublicProfileLevelingDto? get leveling;@JsonKey(name: 'is_following') bool get isFollowing;@JsonKey(name: 'followers_count') int get followersCount;@JsonKey(name: 'following_count') int get followingCount;/// `true`/`false` hanya bila viewer mengikuti. Selain itu `null`.
@JsonKey(name: 'notify_bekesah') bool? get notifyBekesah;
/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicProfileDtoCopyWith<PublicProfileDto> get copyWith => _$PublicProfileDtoCopyWithImpl<PublicProfileDto>(this as PublicProfileDto, _$identity);

  /// Serializes this PublicProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileDto&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.speakerStatus, _this.speakerStatus) || other.speakerStatus == _this.speakerStatus)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.isVerifier, _this.isVerifier) || other.isVerifier == _this.isVerifier)&&(identical(other.isSponsor, _this.isSponsor) || other.isSponsor == _this.isSponsor)&&(identical(other.sponsorTier, _this.sponsorTier) || other.sponsorTier == _this.sponsorTier)&&(identical(other.displayedRoleBadge, _this.displayedRoleBadge) || other.displayedRoleBadge == _this.displayedRoleBadge)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.activeBorderUrl, _this.activeBorderUrl) || other.activeBorderUrl == _this.activeBorderUrl)&&(identical(other.activeBorderAssetKind, _this.activeBorderAssetKind) || other.activeBorderAssetKind == _this.activeBorderAssetKind)&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&(identical(other.leveling, _this.leveling) || other.leveling == _this.leveling)&&(identical(other.isFollowing, _this.isFollowing) || other.isFollowing == _this.isFollowing)&&(identical(other.followersCount, _this.followersCount) || other.followersCount == _this.followersCount)&&(identical(other.followingCount, _this.followingCount) || other.followingCount == _this.followingCount)&&(identical(other.notifyBekesah, _this.notifyBekesah) || other.notifyBekesah == _this.notifyBekesah));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicProfileDto;
  return Object.hashAll([runtimeType,_this.userId,_this.username,_this.displayName,_this.bio,_this.speakerStatus,_this.role,_this.isVerifier,_this.isSponsor,_this.sponsorTier,_this.displayedRoleBadge,_this.joinedAt,_this.avatarUrl,_this.activeBorderUrl,_this.activeBorderAssetKind,_this.stats,_this.leveling,_this.isFollowing,_this.followersCount,_this.followingCount,_this.notifyBekesah]);
}

@override
String toString() {
  final _this = this as PublicProfileDto;
  return 'PublicProfileDto(userId: ${_this.userId}, username: ${_this.username}, displayName: ${_this.displayName}, bio: ${_this.bio}, speakerStatus: ${_this.speakerStatus}, role: ${_this.role}, isVerifier: ${_this.isVerifier}, isSponsor: ${_this.isSponsor}, sponsorTier: ${_this.sponsorTier}, displayedRoleBadge: ${_this.displayedRoleBadge}, joinedAt: ${_this.joinedAt}, avatarUrl: ${_this.avatarUrl}, activeBorderUrl: ${_this.activeBorderUrl}, activeBorderAssetKind: ${_this.activeBorderAssetKind}, stats: ${_this.stats}, leveling: ${_this.leveling}, isFollowing: ${_this.isFollowing}, followersCount: ${_this.followersCount}, followingCount: ${_this.followingCount}, notifyBekesah: ${_this.notifyBekesah})';
}


}

/// @nodoc
abstract mixin class $PublicProfileDtoCopyWith<$Res>  {
  factory $PublicProfileDtoCopyWith(PublicProfileDto value, $Res Function(PublicProfileDto) _then) = _$PublicProfileDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String? userId, String username,@JsonKey(name: 'display_name') String? displayName, String? bio,@JsonKey(name: 'speaker_status') String? speakerStatus, String role,@JsonKey(name: 'is_verifier') bool isVerifier,@JsonKey(name: 'is_sponsor') bool isSponsor,@JsonKey(name: 'sponsor_tier') String? sponsorTier,@JsonKey(name: 'displayed_role_badge') String? displayedRoleBadge,@JsonKey(name: 'joined_at') String joinedAt,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'active_border_url') String? activeBorderUrl,@JsonKey(name: 'active_border_asset_kind') String activeBorderAssetKind, PublicProfileStatsDto stats, PublicProfileLevelingDto? leveling,@JsonKey(name: 'is_following') bool isFollowing,@JsonKey(name: 'followers_count') int followersCount,@JsonKey(name: 'following_count') int followingCount,@JsonKey(name: 'notify_bekesah') bool? notifyBekesah
});


$PublicProfileStatsDtoCopyWith<$Res> get stats;$PublicProfileLevelingDtoCopyWith<$Res>? get leveling;

}
/// @nodoc
class _$PublicProfileDtoCopyWithImpl<$Res>
    implements $PublicProfileDtoCopyWith<$Res> {
  _$PublicProfileDtoCopyWithImpl(this._self, this._then);

  final PublicProfileDto _self;
  final $Res Function(PublicProfileDto) _then;

/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? username = null,Object? displayName = freezed,Object? bio = freezed,Object? speakerStatus = freezed,Object? role = null,Object? isVerifier = null,Object? isSponsor = null,Object? sponsorTier = freezed,Object? displayedRoleBadge = freezed,Object? joinedAt = null,Object? avatarUrl = freezed,Object? activeBorderUrl = freezed,Object? activeBorderAssetKind = null,Object? stats = null,Object? leveling = freezed,Object? isFollowing = null,Object? followersCount = null,Object? followingCount = null,Object? notifyBekesah = freezed,}) {
  return _then(PublicProfileDto(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,speakerStatus: freezed == speakerStatus ? _self.speakerStatus : speakerStatus // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,isVerifier: null == isVerifier ? _self.isVerifier : isVerifier // ignore: cast_nullable_to_non_nullable
as bool,isSponsor: null == isSponsor ? _self.isSponsor : isSponsor // ignore: cast_nullable_to_non_nullable
as bool,sponsorTier: freezed == sponsorTier ? _self.sponsorTier : sponsorTier // ignore: cast_nullable_to_non_nullable
as String?,displayedRoleBadge: freezed == displayedRoleBadge ? _self.displayedRoleBadge : displayedRoleBadge // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,activeBorderUrl: freezed == activeBorderUrl ? _self.activeBorderUrl : activeBorderUrl // ignore: cast_nullable_to_non_nullable
as String?,activeBorderAssetKind: null == activeBorderAssetKind ? _self.activeBorderAssetKind : activeBorderAssetKind // ignore: cast_nullable_to_non_nullable
as String,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as PublicProfileStatsDto,leveling: freezed == leveling ? _self.leveling : leveling // ignore: cast_nullable_to_non_nullable
as PublicProfileLevelingDto?,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,followersCount: null == followersCount ? _self.followersCount : followersCount // ignore: cast_nullable_to_non_nullable
as int,followingCount: null == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int,notifyBekesah: freezed == notifyBekesah ? _self.notifyBekesah : notifyBekesah // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicProfileStatsDtoCopyWith<$Res> get stats {
  
  return $PublicProfileStatsDtoCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicProfileLevelingDtoCopyWith<$Res>? get leveling {
    if (_self.leveling == null) {
    return null;
  }

  return $PublicProfileLevelingDtoCopyWith<$Res>(_self.leveling!, (value) {
    return _then(_self.copyWith(leveling: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicProfileDto].
extension PublicProfileDtoPatterns on PublicProfileDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicProfileDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicProfileDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicProfileDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String? userId,  String username, @JsonKey(name: 'display_name')  String? displayName,  String? bio, @JsonKey(name: 'speaker_status')  String? speakerStatus,  String role, @JsonKey(name: 'is_verifier')  bool isVerifier, @JsonKey(name: 'is_sponsor')  bool isSponsor, @JsonKey(name: 'sponsor_tier')  String? sponsorTier, @JsonKey(name: 'displayed_role_badge')  String? displayedRoleBadge, @JsonKey(name: 'joined_at')  String joinedAt, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'active_border_url')  String? activeBorderUrl, @JsonKey(name: 'active_border_asset_kind')  String activeBorderAssetKind,  PublicProfileStatsDto stats,  PublicProfileLevelingDto? leveling, @JsonKey(name: 'is_following')  bool isFollowing, @JsonKey(name: 'followers_count')  int followersCount, @JsonKey(name: 'following_count')  int followingCount, @JsonKey(name: 'notify_bekesah')  bool? notifyBekesah)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicProfileDto() when $default != null:
return $default(_that.userId,_that.username,_that.displayName,_that.bio,_that.speakerStatus,_that.role,_that.isVerifier,_that.isSponsor,_that.sponsorTier,_that.displayedRoleBadge,_that.joinedAt,_that.avatarUrl,_that.activeBorderUrl,_that.activeBorderAssetKind,_that.stats,_that.leveling,_that.isFollowing,_that.followersCount,_that.followingCount,_that.notifyBekesah);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String? userId,  String username, @JsonKey(name: 'display_name')  String? displayName,  String? bio, @JsonKey(name: 'speaker_status')  String? speakerStatus,  String role, @JsonKey(name: 'is_verifier')  bool isVerifier, @JsonKey(name: 'is_sponsor')  bool isSponsor, @JsonKey(name: 'sponsor_tier')  String? sponsorTier, @JsonKey(name: 'displayed_role_badge')  String? displayedRoleBadge, @JsonKey(name: 'joined_at')  String joinedAt, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'active_border_url')  String? activeBorderUrl, @JsonKey(name: 'active_border_asset_kind')  String activeBorderAssetKind,  PublicProfileStatsDto stats,  PublicProfileLevelingDto? leveling, @JsonKey(name: 'is_following')  bool isFollowing, @JsonKey(name: 'followers_count')  int followersCount, @JsonKey(name: 'following_count')  int followingCount, @JsonKey(name: 'notify_bekesah')  bool? notifyBekesah)  $default,) {final _that = this;
switch (_that) {
case _PublicProfileDto():
return $default(_that.userId,_that.username,_that.displayName,_that.bio,_that.speakerStatus,_that.role,_that.isVerifier,_that.isSponsor,_that.sponsorTier,_that.displayedRoleBadge,_that.joinedAt,_that.avatarUrl,_that.activeBorderUrl,_that.activeBorderAssetKind,_that.stats,_that.leveling,_that.isFollowing,_that.followersCount,_that.followingCount,_that.notifyBekesah);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String? userId,  String username, @JsonKey(name: 'display_name')  String? displayName,  String? bio, @JsonKey(name: 'speaker_status')  String? speakerStatus,  String role, @JsonKey(name: 'is_verifier')  bool isVerifier, @JsonKey(name: 'is_sponsor')  bool isSponsor, @JsonKey(name: 'sponsor_tier')  String? sponsorTier, @JsonKey(name: 'displayed_role_badge')  String? displayedRoleBadge, @JsonKey(name: 'joined_at')  String joinedAt, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'active_border_url')  String? activeBorderUrl, @JsonKey(name: 'active_border_asset_kind')  String activeBorderAssetKind,  PublicProfileStatsDto stats,  PublicProfileLevelingDto? leveling, @JsonKey(name: 'is_following')  bool isFollowing, @JsonKey(name: 'followers_count')  int followersCount, @JsonKey(name: 'following_count')  int followingCount, @JsonKey(name: 'notify_bekesah')  bool? notifyBekesah)?  $default,) {final _that = this;
switch (_that) {
case _PublicProfileDto() when $default != null:
return $default(_that.userId,_that.username,_that.displayName,_that.bio,_that.speakerStatus,_that.role,_that.isVerifier,_that.isSponsor,_that.sponsorTier,_that.displayedRoleBadge,_that.joinedAt,_that.avatarUrl,_that.activeBorderUrl,_that.activeBorderAssetKind,_that.stats,_that.leveling,_that.isFollowing,_that.followersCount,_that.followingCount,_that.notifyBekesah);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicProfileDto implements PublicProfileDto {
  const _PublicProfileDto({@JsonKey(name: 'user_id') this.userId, required this.username, @JsonKey(name: 'display_name') this.displayName, this.bio, @JsonKey(name: 'speaker_status') this.speakerStatus, required this.role, @JsonKey(name: 'is_verifier') this.isVerifier = false, @JsonKey(name: 'is_sponsor') this.isSponsor = false, @JsonKey(name: 'sponsor_tier') this.sponsorTier, @JsonKey(name: 'displayed_role_badge') this.displayedRoleBadge, @JsonKey(name: 'joined_at') required this.joinedAt, @JsonKey(name: 'avatar_url') this.avatarUrl, @JsonKey(name: 'active_border_url') this.activeBorderUrl, @JsonKey(name: 'active_border_asset_kind') this.activeBorderAssetKind = 'image', required this.stats, this.leveling, @JsonKey(name: 'is_following') this.isFollowing = false, @JsonKey(name: 'followers_count') this.followersCount = 0, @JsonKey(name: 'following_count') this.followingCount = 0, @JsonKey(name: 'notify_bekesah') this.notifyBekesah});
  factory _PublicProfileDto.fromJson(Map<String, dynamic> json) => _$PublicProfileDtoFromJson(json);

/// ID publik untuk laporan/blokir. Opsional sampai API selalu kirim.
@override@JsonKey(name: 'user_id') final  String? userId;
@override final  String username;
@override@JsonKey(name: 'display_name') final  String? displayName;
@override final  String? bio;
/// `native` | `learner` | null.
@override@JsonKey(name: 'speaker_status') final  String? speakerStatus;
@override final  String role;
@override@JsonKey(name: 'is_verifier') final  bool isVerifier;
@override@JsonKey(name: 'is_sponsor') final  bool isSponsor;
@override@JsonKey(name: 'sponsor_tier') final  String? sponsorTier;
@override@JsonKey(name: 'displayed_role_badge') final  String? displayedRoleBadge;
@override@JsonKey(name: 'joined_at') final  String joinedAt;
@override@JsonKey(name: 'avatar_url') final  String? avatarUrl;
/// URL aset bingkai profil aktif (achievement reward_type profile_border).
@override@JsonKey(name: 'active_border_url') final  String? activeBorderUrl;
@override@JsonKey(name: 'active_border_asset_kind') final  String activeBorderAssetKind;
@override final  PublicProfileStatsDto stats;
@override final  PublicProfileLevelingDto? leveling;
@override@JsonKey(name: 'is_following') final  bool isFollowing;
@override@JsonKey(name: 'followers_count') final  int followersCount;
@override@JsonKey(name: 'following_count') final  int followingCount;
/// `true`/`false` hanya bila viewer mengikuti. Selain itu `null`.
@override@JsonKey(name: 'notify_bekesah') final  bool? notifyBekesah;

/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicProfileDtoCopyWith<_PublicProfileDto> get copyWith => __$PublicProfileDtoCopyWithImpl<_PublicProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicProfileDto&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.speakerStatus, speakerStatus) || other.speakerStatus == speakerStatus)&&(identical(other.role, role) || other.role == role)&&(identical(other.isVerifier, isVerifier) || other.isVerifier == isVerifier)&&(identical(other.isSponsor, isSponsor) || other.isSponsor == isSponsor)&&(identical(other.sponsorTier, sponsorTier) || other.sponsorTier == sponsorTier)&&(identical(other.displayedRoleBadge, displayedRoleBadge) || other.displayedRoleBadge == displayedRoleBadge)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.activeBorderUrl, activeBorderUrl) || other.activeBorderUrl == activeBorderUrl)&&(identical(other.activeBorderAssetKind, activeBorderAssetKind) || other.activeBorderAssetKind == activeBorderAssetKind)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.leveling, leveling) || other.leveling == leveling)&&(identical(other.isFollowing, isFollowing) || other.isFollowing == isFollowing)&&(identical(other.followersCount, followersCount) || other.followersCount == followersCount)&&(identical(other.followingCount, followingCount) || other.followingCount == followingCount)&&(identical(other.notifyBekesah, notifyBekesah) || other.notifyBekesah == notifyBekesah));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,userId,username,displayName,bio,speakerStatus,role,isVerifier,isSponsor,sponsorTier,displayedRoleBadge,joinedAt,avatarUrl,activeBorderUrl,activeBorderAssetKind,stats,leveling,isFollowing,followersCount,followingCount,notifyBekesah]);
}

@override
String toString() {
    return 'PublicProfileDto(userId: $userId, username: $username, displayName: $displayName, bio: $bio, speakerStatus: $speakerStatus, role: $role, isVerifier: $isVerifier, isSponsor: $isSponsor, sponsorTier: $sponsorTier, displayedRoleBadge: $displayedRoleBadge, joinedAt: $joinedAt, avatarUrl: $avatarUrl, activeBorderUrl: $activeBorderUrl, activeBorderAssetKind: $activeBorderAssetKind, stats: $stats, leveling: $leveling, isFollowing: $isFollowing, followersCount: $followersCount, followingCount: $followingCount, notifyBekesah: $notifyBekesah)';
}


}

/// @nodoc
abstract mixin class _$PublicProfileDtoCopyWith<$Res> implements $PublicProfileDtoCopyWith<$Res> {
  factory _$PublicProfileDtoCopyWith(_PublicProfileDto value, $Res Function(_PublicProfileDto) _then) = __$PublicProfileDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String? userId, String username,@JsonKey(name: 'display_name') String? displayName, String? bio,@JsonKey(name: 'speaker_status') String? speakerStatus, String role,@JsonKey(name: 'is_verifier') bool isVerifier,@JsonKey(name: 'is_sponsor') bool isSponsor,@JsonKey(name: 'sponsor_tier') String? sponsorTier,@JsonKey(name: 'displayed_role_badge') String? displayedRoleBadge,@JsonKey(name: 'joined_at') String joinedAt,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'active_border_url') String? activeBorderUrl,@JsonKey(name: 'active_border_asset_kind') String activeBorderAssetKind, PublicProfileStatsDto stats, PublicProfileLevelingDto? leveling,@JsonKey(name: 'is_following') bool isFollowing,@JsonKey(name: 'followers_count') int followersCount,@JsonKey(name: 'following_count') int followingCount,@JsonKey(name: 'notify_bekesah') bool? notifyBekesah
});


@override $PublicProfileStatsDtoCopyWith<$Res> get stats;@override $PublicProfileLevelingDtoCopyWith<$Res>? get leveling;

}
/// @nodoc
class __$PublicProfileDtoCopyWithImpl<$Res>
    implements _$PublicProfileDtoCopyWith<$Res> {
  __$PublicProfileDtoCopyWithImpl(this._self, this._then);

  final _PublicProfileDto _self;
  final $Res Function(_PublicProfileDto) _then;

/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? username = null,Object? displayName = freezed,Object? bio = freezed,Object? speakerStatus = freezed,Object? role = null,Object? isVerifier = null,Object? isSponsor = null,Object? sponsorTier = freezed,Object? displayedRoleBadge = freezed,Object? joinedAt = null,Object? avatarUrl = freezed,Object? activeBorderUrl = freezed,Object? activeBorderAssetKind = null,Object? stats = null,Object? leveling = freezed,Object? isFollowing = null,Object? followersCount = null,Object? followingCount = null,Object? notifyBekesah = freezed,}) {
  return _then(_PublicProfileDto(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,speakerStatus: freezed == speakerStatus ? _self.speakerStatus : speakerStatus // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,isVerifier: null == isVerifier ? _self.isVerifier : isVerifier // ignore: cast_nullable_to_non_nullable
as bool,isSponsor: null == isSponsor ? _self.isSponsor : isSponsor // ignore: cast_nullable_to_non_nullable
as bool,sponsorTier: freezed == sponsorTier ? _self.sponsorTier : sponsorTier // ignore: cast_nullable_to_non_nullable
as String?,displayedRoleBadge: freezed == displayedRoleBadge ? _self.displayedRoleBadge : displayedRoleBadge // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,activeBorderUrl: freezed == activeBorderUrl ? _self.activeBorderUrl : activeBorderUrl // ignore: cast_nullable_to_non_nullable
as String?,activeBorderAssetKind: null == activeBorderAssetKind ? _self.activeBorderAssetKind : activeBorderAssetKind // ignore: cast_nullable_to_non_nullable
as String,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as PublicProfileStatsDto,leveling: freezed == leveling ? _self.leveling : leveling // ignore: cast_nullable_to_non_nullable
as PublicProfileLevelingDto?,isFollowing: null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,followersCount: null == followersCount ? _self.followersCount : followersCount // ignore: cast_nullable_to_non_nullable
as int,followingCount: null == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int,notifyBekesah: freezed == notifyBekesah ? _self.notifyBekesah : notifyBekesah // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicProfileStatsDtoCopyWith<$Res> get stats {
  
  return $PublicProfileStatsDtoCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}/// Create a copy of PublicProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicProfileLevelingDtoCopyWith<$Res>? get leveling {
    if (_self.leveling == null) {
    return null;
  }

  return $PublicProfileLevelingDtoCopyWith<$Res>(_self.leveling!, (value) {
    return _then(_self.copyWith(leveling: value));
  });
}
}


/// @nodoc
mixin _$PublicProfileStatsDto {

@JsonKey(name: 'contributions_approved') int get contributionsApproved;@JsonKey(name: 'words_approved') int get wordsApproved;@JsonKey(name: 'corrections_approved') int get correctionsApproved;@JsonKey(name: 'verifications_done') int get verificationsDone;@JsonKey(name: 'comments_published') int get commentsPublished;
/// Create a copy of PublicProfileStatsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicProfileStatsDtoCopyWith<PublicProfileStatsDto> get copyWith => _$PublicProfileStatsDtoCopyWithImpl<PublicProfileStatsDto>(this as PublicProfileStatsDto, _$identity);

  /// Serializes this PublicProfileStatsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicProfileStatsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileStatsDto&&(identical(other.contributionsApproved, _this.contributionsApproved) || other.contributionsApproved == _this.contributionsApproved)&&(identical(other.wordsApproved, _this.wordsApproved) || other.wordsApproved == _this.wordsApproved)&&(identical(other.correctionsApproved, _this.correctionsApproved) || other.correctionsApproved == _this.correctionsApproved)&&(identical(other.verificationsDone, _this.verificationsDone) || other.verificationsDone == _this.verificationsDone)&&(identical(other.commentsPublished, _this.commentsPublished) || other.commentsPublished == _this.commentsPublished));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicProfileStatsDto;
  return Object.hash(runtimeType,_this.contributionsApproved,_this.wordsApproved,_this.correctionsApproved,_this.verificationsDone,_this.commentsPublished);
}

@override
String toString() {
  final _this = this as PublicProfileStatsDto;
  return 'PublicProfileStatsDto(contributionsApproved: ${_this.contributionsApproved}, wordsApproved: ${_this.wordsApproved}, correctionsApproved: ${_this.correctionsApproved}, verificationsDone: ${_this.verificationsDone}, commentsPublished: ${_this.commentsPublished})';
}


}

/// @nodoc
abstract mixin class $PublicProfileStatsDtoCopyWith<$Res>  {
  factory $PublicProfileStatsDtoCopyWith(PublicProfileStatsDto value, $Res Function(PublicProfileStatsDto) _then) = _$PublicProfileStatsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'contributions_approved') int contributionsApproved,@JsonKey(name: 'words_approved') int wordsApproved,@JsonKey(name: 'corrections_approved') int correctionsApproved,@JsonKey(name: 'verifications_done') int verificationsDone,@JsonKey(name: 'comments_published') int commentsPublished
});




}
/// @nodoc
class _$PublicProfileStatsDtoCopyWithImpl<$Res>
    implements $PublicProfileStatsDtoCopyWith<$Res> {
  _$PublicProfileStatsDtoCopyWithImpl(this._self, this._then);

  final PublicProfileStatsDto _self;
  final $Res Function(PublicProfileStatsDto) _then;

/// Create a copy of PublicProfileStatsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contributionsApproved = null,Object? wordsApproved = null,Object? correctionsApproved = null,Object? verificationsDone = null,Object? commentsPublished = null,}) {
  return _then(PublicProfileStatsDto(
contributionsApproved: null == contributionsApproved ? _self.contributionsApproved : contributionsApproved // ignore: cast_nullable_to_non_nullable
as int,wordsApproved: null == wordsApproved ? _self.wordsApproved : wordsApproved // ignore: cast_nullable_to_non_nullable
as int,correctionsApproved: null == correctionsApproved ? _self.correctionsApproved : correctionsApproved // ignore: cast_nullable_to_non_nullable
as int,verificationsDone: null == verificationsDone ? _self.verificationsDone : verificationsDone // ignore: cast_nullable_to_non_nullable
as int,commentsPublished: null == commentsPublished ? _self.commentsPublished : commentsPublished // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicProfileStatsDto].
extension PublicProfileStatsDtoPatterns on PublicProfileStatsDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicProfileStatsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicProfileStatsDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicProfileStatsDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicProfileStatsDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicProfileStatsDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicProfileStatsDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'contributions_approved')  int contributionsApproved, @JsonKey(name: 'words_approved')  int wordsApproved, @JsonKey(name: 'corrections_approved')  int correctionsApproved, @JsonKey(name: 'verifications_done')  int verificationsDone, @JsonKey(name: 'comments_published')  int commentsPublished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicProfileStatsDto() when $default != null:
return $default(_that.contributionsApproved,_that.wordsApproved,_that.correctionsApproved,_that.verificationsDone,_that.commentsPublished);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'contributions_approved')  int contributionsApproved, @JsonKey(name: 'words_approved')  int wordsApproved, @JsonKey(name: 'corrections_approved')  int correctionsApproved, @JsonKey(name: 'verifications_done')  int verificationsDone, @JsonKey(name: 'comments_published')  int commentsPublished)  $default,) {final _that = this;
switch (_that) {
case _PublicProfileStatsDto():
return $default(_that.contributionsApproved,_that.wordsApproved,_that.correctionsApproved,_that.verificationsDone,_that.commentsPublished);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'contributions_approved')  int contributionsApproved, @JsonKey(name: 'words_approved')  int wordsApproved, @JsonKey(name: 'corrections_approved')  int correctionsApproved, @JsonKey(name: 'verifications_done')  int verificationsDone, @JsonKey(name: 'comments_published')  int commentsPublished)?  $default,) {final _that = this;
switch (_that) {
case _PublicProfileStatsDto() when $default != null:
return $default(_that.contributionsApproved,_that.wordsApproved,_that.correctionsApproved,_that.verificationsDone,_that.commentsPublished);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicProfileStatsDto implements PublicProfileStatsDto {
  const _PublicProfileStatsDto({@JsonKey(name: 'contributions_approved') this.contributionsApproved = 0, @JsonKey(name: 'words_approved') this.wordsApproved = 0, @JsonKey(name: 'corrections_approved') this.correctionsApproved = 0, @JsonKey(name: 'verifications_done') this.verificationsDone = 0, @JsonKey(name: 'comments_published') this.commentsPublished = 0});
  factory _PublicProfileStatsDto.fromJson(Map<String, dynamic> json) => _$PublicProfileStatsDtoFromJson(json);

@override@JsonKey(name: 'contributions_approved') final  int contributionsApproved;
@override@JsonKey(name: 'words_approved') final  int wordsApproved;
@override@JsonKey(name: 'corrections_approved') final  int correctionsApproved;
@override@JsonKey(name: 'verifications_done') final  int verificationsDone;
@override@JsonKey(name: 'comments_published') final  int commentsPublished;

/// Create a copy of PublicProfileStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicProfileStatsDtoCopyWith<_PublicProfileStatsDto> get copyWith => __$PublicProfileStatsDtoCopyWithImpl<_PublicProfileStatsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicProfileStatsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicProfileStatsDto&&(identical(other.contributionsApproved, contributionsApproved) || other.contributionsApproved == contributionsApproved)&&(identical(other.wordsApproved, wordsApproved) || other.wordsApproved == wordsApproved)&&(identical(other.correctionsApproved, correctionsApproved) || other.correctionsApproved == correctionsApproved)&&(identical(other.verificationsDone, verificationsDone) || other.verificationsDone == verificationsDone)&&(identical(other.commentsPublished, commentsPublished) || other.commentsPublished == commentsPublished));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,contributionsApproved,wordsApproved,correctionsApproved,verificationsDone,commentsPublished);
}

@override
String toString() {
    return 'PublicProfileStatsDto(contributionsApproved: $contributionsApproved, wordsApproved: $wordsApproved, correctionsApproved: $correctionsApproved, verificationsDone: $verificationsDone, commentsPublished: $commentsPublished)';
}


}

/// @nodoc
abstract mixin class _$PublicProfileStatsDtoCopyWith<$Res> implements $PublicProfileStatsDtoCopyWith<$Res> {
  factory _$PublicProfileStatsDtoCopyWith(_PublicProfileStatsDto value, $Res Function(_PublicProfileStatsDto) _then) = __$PublicProfileStatsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'contributions_approved') int contributionsApproved,@JsonKey(name: 'words_approved') int wordsApproved,@JsonKey(name: 'corrections_approved') int correctionsApproved,@JsonKey(name: 'verifications_done') int verificationsDone,@JsonKey(name: 'comments_published') int commentsPublished
});




}
/// @nodoc
class __$PublicProfileStatsDtoCopyWithImpl<$Res>
    implements _$PublicProfileStatsDtoCopyWith<$Res> {
  __$PublicProfileStatsDtoCopyWithImpl(this._self, this._then);

  final _PublicProfileStatsDto _self;
  final $Res Function(_PublicProfileStatsDto) _then;

/// Create a copy of PublicProfileStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contributionsApproved = null,Object? wordsApproved = null,Object? correctionsApproved = null,Object? verificationsDone = null,Object? commentsPublished = null,}) {
  return _then(_PublicProfileStatsDto(
contributionsApproved: null == contributionsApproved ? _self.contributionsApproved : contributionsApproved // ignore: cast_nullable_to_non_nullable
as int,wordsApproved: null == wordsApproved ? _self.wordsApproved : wordsApproved // ignore: cast_nullable_to_non_nullable
as int,correctionsApproved: null == correctionsApproved ? _self.correctionsApproved : correctionsApproved // ignore: cast_nullable_to_non_nullable
as int,verificationsDone: null == verificationsDone ? _self.verificationsDone : verificationsDone // ignore: cast_nullable_to_non_nullable
as int,commentsPublished: null == commentsPublished ? _self.commentsPublished : commentsPublished // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PublicProfileLevelingDto {

 int get points; int get level;@JsonKey(name: 'next_level_points') int? get nextLevelPoints;@JsonKey(name: 'title_code') String get titleCode; int get exploration; int get accuracy; int get depth;@JsonKey(name: 'streak_days') int get streakDays;@JsonKey(name: 'streak_active_today') bool? get streakActiveToday;
/// Create a copy of PublicProfileLevelingDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicProfileLevelingDtoCopyWith<PublicProfileLevelingDto> get copyWith => _$PublicProfileLevelingDtoCopyWithImpl<PublicProfileLevelingDto>(this as PublicProfileLevelingDto, _$identity);

  /// Serializes this PublicProfileLevelingDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicProfileLevelingDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicProfileLevelingDto&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.nextLevelPoints, _this.nextLevelPoints) || other.nextLevelPoints == _this.nextLevelPoints)&&(identical(other.titleCode, _this.titleCode) || other.titleCode == _this.titleCode)&&(identical(other.exploration, _this.exploration) || other.exploration == _this.exploration)&&(identical(other.accuracy, _this.accuracy) || other.accuracy == _this.accuracy)&&(identical(other.depth, _this.depth) || other.depth == _this.depth)&&(identical(other.streakDays, _this.streakDays) || other.streakDays == _this.streakDays)&&(identical(other.streakActiveToday, _this.streakActiveToday) || other.streakActiveToday == _this.streakActiveToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicProfileLevelingDto;
  return Object.hash(runtimeType,_this.points,_this.level,_this.nextLevelPoints,_this.titleCode,_this.exploration,_this.accuracy,_this.depth,_this.streakDays,_this.streakActiveToday);
}

@override
String toString() {
  final _this = this as PublicProfileLevelingDto;
  return 'PublicProfileLevelingDto(points: ${_this.points}, level: ${_this.level}, nextLevelPoints: ${_this.nextLevelPoints}, titleCode: ${_this.titleCode}, exploration: ${_this.exploration}, accuracy: ${_this.accuracy}, depth: ${_this.depth}, streakDays: ${_this.streakDays}, streakActiveToday: ${_this.streakActiveToday})';
}


}

/// @nodoc
abstract mixin class $PublicProfileLevelingDtoCopyWith<$Res>  {
  factory $PublicProfileLevelingDtoCopyWith(PublicProfileLevelingDto value, $Res Function(PublicProfileLevelingDto) _then) = _$PublicProfileLevelingDtoCopyWithImpl;
@useResult
$Res call({
 int points, int level,@JsonKey(name: 'next_level_points') int? nextLevelPoints,@JsonKey(name: 'title_code') String titleCode, int exploration, int accuracy, int depth,@JsonKey(name: 'streak_days') int streakDays,@JsonKey(name: 'streak_active_today') bool? streakActiveToday
});




}
/// @nodoc
class _$PublicProfileLevelingDtoCopyWithImpl<$Res>
    implements $PublicProfileLevelingDtoCopyWith<$Res> {
  _$PublicProfileLevelingDtoCopyWithImpl(this._self, this._then);

  final PublicProfileLevelingDto _self;
  final $Res Function(PublicProfileLevelingDto) _then;

/// Create a copy of PublicProfileLevelingDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,Object? level = null,Object? nextLevelPoints = freezed,Object? titleCode = null,Object? exploration = null,Object? accuracy = null,Object? depth = null,Object? streakDays = null,Object? streakActiveToday = freezed,}) {
  return _then(PublicProfileLevelingDto(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,nextLevelPoints: freezed == nextLevelPoints ? _self.nextLevelPoints : nextLevelPoints // ignore: cast_nullable_to_non_nullable
as int?,titleCode: null == titleCode ? _self.titleCode : titleCode // ignore: cast_nullable_to_non_nullable
as String,exploration: null == exploration ? _self.exploration : exploration // ignore: cast_nullable_to_non_nullable
as int,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as int,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,streakActiveToday: freezed == streakActiveToday ? _self.streakActiveToday : streakActiveToday // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicProfileLevelingDto].
extension PublicProfileLevelingDtoPatterns on PublicProfileLevelingDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicProfileLevelingDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicProfileLevelingDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicProfileLevelingDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicProfileLevelingDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicProfileLevelingDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicProfileLevelingDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int points,  int level, @JsonKey(name: 'next_level_points')  int? nextLevelPoints, @JsonKey(name: 'title_code')  String titleCode,  int exploration,  int accuracy,  int depth, @JsonKey(name: 'streak_days')  int streakDays, @JsonKey(name: 'streak_active_today')  bool? streakActiveToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicProfileLevelingDto() when $default != null:
return $default(_that.points,_that.level,_that.nextLevelPoints,_that.titleCode,_that.exploration,_that.accuracy,_that.depth,_that.streakDays,_that.streakActiveToday);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int points,  int level, @JsonKey(name: 'next_level_points')  int? nextLevelPoints, @JsonKey(name: 'title_code')  String titleCode,  int exploration,  int accuracy,  int depth, @JsonKey(name: 'streak_days')  int streakDays, @JsonKey(name: 'streak_active_today')  bool? streakActiveToday)  $default,) {final _that = this;
switch (_that) {
case _PublicProfileLevelingDto():
return $default(_that.points,_that.level,_that.nextLevelPoints,_that.titleCode,_that.exploration,_that.accuracy,_that.depth,_that.streakDays,_that.streakActiveToday);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int points,  int level, @JsonKey(name: 'next_level_points')  int? nextLevelPoints, @JsonKey(name: 'title_code')  String titleCode,  int exploration,  int accuracy,  int depth, @JsonKey(name: 'streak_days')  int streakDays, @JsonKey(name: 'streak_active_today')  bool? streakActiveToday)?  $default,) {final _that = this;
switch (_that) {
case _PublicProfileLevelingDto() when $default != null:
return $default(_that.points,_that.level,_that.nextLevelPoints,_that.titleCode,_that.exploration,_that.accuracy,_that.depth,_that.streakDays,_that.streakActiveToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicProfileLevelingDto implements PublicProfileLevelingDto {
  const _PublicProfileLevelingDto({this.points = 0, this.level = 1, @JsonKey(name: 'next_level_points') this.nextLevelPoints, @JsonKey(name: 'title_code') this.titleCode = 'peninjau', this.exploration = 0, this.accuracy = 0, this.depth = 0, @JsonKey(name: 'streak_days') this.streakDays = 0, @JsonKey(name: 'streak_active_today') this.streakActiveToday});
  factory _PublicProfileLevelingDto.fromJson(Map<String, dynamic> json) => _$PublicProfileLevelingDtoFromJson(json);

@override@JsonKey() final  int points;
@override@JsonKey() final  int level;
@override@JsonKey(name: 'next_level_points') final  int? nextLevelPoints;
@override@JsonKey(name: 'title_code') final  String titleCode;
@override@JsonKey() final  int exploration;
@override@JsonKey() final  int accuracy;
@override@JsonKey() final  int depth;
@override@JsonKey(name: 'streak_days') final  int streakDays;
@override@JsonKey(name: 'streak_active_today') final  bool? streakActiveToday;

/// Create a copy of PublicProfileLevelingDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicProfileLevelingDtoCopyWith<_PublicProfileLevelingDto> get copyWith => __$PublicProfileLevelingDtoCopyWithImpl<_PublicProfileLevelingDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicProfileLevelingDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicProfileLevelingDto&&(identical(other.points, points) || other.points == points)&&(identical(other.level, level) || other.level == level)&&(identical(other.nextLevelPoints, nextLevelPoints) || other.nextLevelPoints == nextLevelPoints)&&(identical(other.titleCode, titleCode) || other.titleCode == titleCode)&&(identical(other.exploration, exploration) || other.exploration == exploration)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.depth, depth) || other.depth == depth)&&(identical(other.streakDays, streakDays) || other.streakDays == streakDays)&&(identical(other.streakActiveToday, streakActiveToday) || other.streakActiveToday == streakActiveToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,points,level,nextLevelPoints,titleCode,exploration,accuracy,depth,streakDays,streakActiveToday);
}

@override
String toString() {
    return 'PublicProfileLevelingDto(points: $points, level: $level, nextLevelPoints: $nextLevelPoints, titleCode: $titleCode, exploration: $exploration, accuracy: $accuracy, depth: $depth, streakDays: $streakDays, streakActiveToday: $streakActiveToday)';
}


}

/// @nodoc
abstract mixin class _$PublicProfileLevelingDtoCopyWith<$Res> implements $PublicProfileLevelingDtoCopyWith<$Res> {
  factory _$PublicProfileLevelingDtoCopyWith(_PublicProfileLevelingDto value, $Res Function(_PublicProfileLevelingDto) _then) = __$PublicProfileLevelingDtoCopyWithImpl;
@override @useResult
$Res call({
 int points, int level,@JsonKey(name: 'next_level_points') int? nextLevelPoints,@JsonKey(name: 'title_code') String titleCode, int exploration, int accuracy, int depth,@JsonKey(name: 'streak_days') int streakDays,@JsonKey(name: 'streak_active_today') bool? streakActiveToday
});




}
/// @nodoc
class __$PublicProfileLevelingDtoCopyWithImpl<$Res>
    implements _$PublicProfileLevelingDtoCopyWith<$Res> {
  __$PublicProfileLevelingDtoCopyWithImpl(this._self, this._then);

  final _PublicProfileLevelingDto _self;
  final $Res Function(_PublicProfileLevelingDto) _then;

/// Create a copy of PublicProfileLevelingDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? points = null,Object? level = null,Object? nextLevelPoints = freezed,Object? titleCode = null,Object? exploration = null,Object? accuracy = null,Object? depth = null,Object? streakDays = null,Object? streakActiveToday = freezed,}) {
  return _then(_PublicProfileLevelingDto(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,nextLevelPoints: freezed == nextLevelPoints ? _self.nextLevelPoints : nextLevelPoints // ignore: cast_nullable_to_non_nullable
as int?,titleCode: null == titleCode ? _self.titleCode : titleCode // ignore: cast_nullable_to_non_nullable
as String,exploration: null == exploration ? _self.exploration : exploration // ignore: cast_nullable_to_non_nullable
as int,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as int,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,streakActiveToday: freezed == streakActiveToday ? _self.streakActiveToday : streakActiveToday // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$PublicActivityItemDto {

 String get id; String get kind;@JsonKey(name: 'occurred_at') String get occurredAt;@JsonKey(name: 'word_id') String? get wordId;@JsonKey(name: 'target_type') String? get targetType; String? get lemma; String get summary; String get visibility;@JsonKey(name: 'preview_image_url') String? get previewImageUrl;/// #512: mode Tujuman (`daily` | `practice`).
 String? get mode;
/// Create a copy of PublicActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicActivityItemDtoCopyWith<PublicActivityItemDto> get copyWith => _$PublicActivityItemDtoCopyWithImpl<PublicActivityItemDto>(this as PublicActivityItemDto, _$identity);

  /// Serializes this PublicActivityItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicActivityItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicActivityItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.wordId, _this.wordId) || other.wordId == _this.wordId)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.lemma, _this.lemma) || other.lemma == _this.lemma)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&(identical(other.previewImageUrl, _this.previewImageUrl) || other.previewImageUrl == _this.previewImageUrl)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicActivityItemDto;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.occurredAt,_this.wordId,_this.targetType,_this.lemma,_this.summary,_this.visibility,_this.previewImageUrl,_this.mode);
}

@override
String toString() {
  final _this = this as PublicActivityItemDto;
  return 'PublicActivityItemDto(id: ${_this.id}, kind: ${_this.kind}, occurredAt: ${_this.occurredAt}, wordId: ${_this.wordId}, targetType: ${_this.targetType}, lemma: ${_this.lemma}, summary: ${_this.summary}, visibility: ${_this.visibility}, previewImageUrl: ${_this.previewImageUrl}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $PublicActivityItemDtoCopyWith<$Res>  {
  factory $PublicActivityItemDtoCopyWith(PublicActivityItemDto value, $Res Function(PublicActivityItemDto) _then) = _$PublicActivityItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String kind,@JsonKey(name: 'occurred_at') String occurredAt,@JsonKey(name: 'word_id') String? wordId,@JsonKey(name: 'target_type') String? targetType, String? lemma, String summary, String visibility,@JsonKey(name: 'preview_image_url') String? previewImageUrl, String? mode
});




}
/// @nodoc
class _$PublicActivityItemDtoCopyWithImpl<$Res>
    implements $PublicActivityItemDtoCopyWith<$Res> {
  _$PublicActivityItemDtoCopyWithImpl(this._self, this._then);

  final PublicActivityItemDto _self;
  final $Res Function(PublicActivityItemDto) _then;

/// Create a copy of PublicActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? occurredAt = null,Object? wordId = freezed,Object? targetType = freezed,Object? lemma = freezed,Object? summary = null,Object? visibility = null,Object? previewImageUrl = freezed,Object? mode = freezed,}) {
  return _then(PublicActivityItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as String,wordId: freezed == wordId ? _self.wordId : wordId // ignore: cast_nullable_to_non_nullable
as String?,targetType: freezed == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String?,lemma: freezed == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,previewImageUrl: freezed == previewImageUrl ? _self.previewImageUrl : previewImageUrl // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicActivityItemDto].
extension PublicActivityItemDtoPatterns on PublicActivityItemDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicActivityItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicActivityItemDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicActivityItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicActivityItemDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicActivityItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicActivityItemDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String kind, @JsonKey(name: 'occurred_at')  String occurredAt, @JsonKey(name: 'word_id')  String? wordId, @JsonKey(name: 'target_type')  String? targetType,  String? lemma,  String summary,  String visibility, @JsonKey(name: 'preview_image_url')  String? previewImageUrl,  String? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicActivityItemDto() when $default != null:
return $default(_that.id,_that.kind,_that.occurredAt,_that.wordId,_that.targetType,_that.lemma,_that.summary,_that.visibility,_that.previewImageUrl,_that.mode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String kind, @JsonKey(name: 'occurred_at')  String occurredAt, @JsonKey(name: 'word_id')  String? wordId, @JsonKey(name: 'target_type')  String? targetType,  String? lemma,  String summary,  String visibility, @JsonKey(name: 'preview_image_url')  String? previewImageUrl,  String? mode)  $default,) {final _that = this;
switch (_that) {
case _PublicActivityItemDto():
return $default(_that.id,_that.kind,_that.occurredAt,_that.wordId,_that.targetType,_that.lemma,_that.summary,_that.visibility,_that.previewImageUrl,_that.mode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String kind, @JsonKey(name: 'occurred_at')  String occurredAt, @JsonKey(name: 'word_id')  String? wordId, @JsonKey(name: 'target_type')  String? targetType,  String? lemma,  String summary,  String visibility, @JsonKey(name: 'preview_image_url')  String? previewImageUrl,  String? mode)?  $default,) {final _that = this;
switch (_that) {
case _PublicActivityItemDto() when $default != null:
return $default(_that.id,_that.kind,_that.occurredAt,_that.wordId,_that.targetType,_that.lemma,_that.summary,_that.visibility,_that.previewImageUrl,_that.mode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicActivityItemDto implements PublicActivityItemDto {
  const _PublicActivityItemDto({required this.id, required this.kind, @JsonKey(name: 'occurred_at') required this.occurredAt, @JsonKey(name: 'word_id') this.wordId, @JsonKey(name: 'target_type') this.targetType, this.lemma, required this.summary, this.visibility = 'public', @JsonKey(name: 'preview_image_url') this.previewImageUrl, this.mode});
  factory _PublicActivityItemDto.fromJson(Map<String, dynamic> json) => _$PublicActivityItemDtoFromJson(json);

@override final  String id;
@override final  String kind;
@override@JsonKey(name: 'occurred_at') final  String occurredAt;
@override@JsonKey(name: 'word_id') final  String? wordId;
@override@JsonKey(name: 'target_type') final  String? targetType;
@override final  String? lemma;
@override final  String summary;
@override@JsonKey() final  String visibility;
@override@JsonKey(name: 'preview_image_url') final  String? previewImageUrl;
/// #512: mode Tujuman (`daily` | `practice`).
@override final  String? mode;

/// Create a copy of PublicActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicActivityItemDtoCopyWith<_PublicActivityItemDto> get copyWith => __$PublicActivityItemDtoCopyWithImpl<_PublicActivityItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicActivityItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicActivityItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.wordId, wordId) || other.wordId == wordId)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.lemma, lemma) || other.lemma == lemma)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.previewImageUrl, previewImageUrl) || other.previewImageUrl == previewImageUrl)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,occurredAt,wordId,targetType,lemma,summary,visibility,previewImageUrl,mode);
}

@override
String toString() {
    return 'PublicActivityItemDto(id: $id, kind: $kind, occurredAt: $occurredAt, wordId: $wordId, targetType: $targetType, lemma: $lemma, summary: $summary, visibility: $visibility, previewImageUrl: $previewImageUrl, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$PublicActivityItemDtoCopyWith<$Res> implements $PublicActivityItemDtoCopyWith<$Res> {
  factory _$PublicActivityItemDtoCopyWith(_PublicActivityItemDto value, $Res Function(_PublicActivityItemDto) _then) = __$PublicActivityItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String kind,@JsonKey(name: 'occurred_at') String occurredAt,@JsonKey(name: 'word_id') String? wordId,@JsonKey(name: 'target_type') String? targetType, String? lemma, String summary, String visibility,@JsonKey(name: 'preview_image_url') String? previewImageUrl, String? mode
});




}
/// @nodoc
class __$PublicActivityItemDtoCopyWithImpl<$Res>
    implements _$PublicActivityItemDtoCopyWith<$Res> {
  __$PublicActivityItemDtoCopyWithImpl(this._self, this._then);

  final _PublicActivityItemDto _self;
  final $Res Function(_PublicActivityItemDto) _then;

/// Create a copy of PublicActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? occurredAt = null,Object? wordId = freezed,Object? targetType = freezed,Object? lemma = freezed,Object? summary = null,Object? visibility = null,Object? previewImageUrl = freezed,Object? mode = freezed,}) {
  return _then(_PublicActivityItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as String,wordId: freezed == wordId ? _self.wordId : wordId // ignore: cast_nullable_to_non_nullable
as String?,targetType: freezed == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String?,lemma: freezed == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String,previewImageUrl: freezed == previewImageUrl ? _self.previewImageUrl : previewImageUrl // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PublicActivityMetaDto {

 int get limit;@JsonKey(name: 'next_cursor') String? get nextCursor;@JsonKey(name: 'has_more') bool get hasMore;
/// Create a copy of PublicActivityMetaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicActivityMetaDtoCopyWith<PublicActivityMetaDto> get copyWith => _$PublicActivityMetaDtoCopyWithImpl<PublicActivityMetaDto>(this as PublicActivityMetaDto, _$identity);

  /// Serializes this PublicActivityMetaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicActivityMetaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicActivityMetaDto&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicActivityMetaDto;
  return Object.hash(runtimeType,_this.limit,_this.nextCursor,_this.hasMore);
}

@override
String toString() {
  final _this = this as PublicActivityMetaDto;
  return 'PublicActivityMetaDto(limit: ${_this.limit}, nextCursor: ${_this.nextCursor}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $PublicActivityMetaDtoCopyWith<$Res>  {
  factory $PublicActivityMetaDtoCopyWith(PublicActivityMetaDto value, $Res Function(PublicActivityMetaDto) _then) = _$PublicActivityMetaDtoCopyWithImpl;
@useResult
$Res call({
 int limit,@JsonKey(name: 'next_cursor') String? nextCursor,@JsonKey(name: 'has_more') bool hasMore
});




}
/// @nodoc
class _$PublicActivityMetaDtoCopyWithImpl<$Res>
    implements $PublicActivityMetaDtoCopyWith<$Res> {
  _$PublicActivityMetaDtoCopyWithImpl(this._self, this._then);

  final PublicActivityMetaDto _self;
  final $Res Function(PublicActivityMetaDto) _then;

/// Create a copy of PublicActivityMetaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? nextCursor = freezed,Object? hasMore = null,}) {
  return _then(PublicActivityMetaDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicActivityMetaDto].
extension PublicActivityMetaDtoPatterns on PublicActivityMetaDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicActivityMetaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicActivityMetaDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicActivityMetaDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicActivityMetaDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicActivityMetaDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicActivityMetaDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit, @JsonKey(name: 'next_cursor')  String? nextCursor, @JsonKey(name: 'has_more')  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicActivityMetaDto() when $default != null:
return $default(_that.limit,_that.nextCursor,_that.hasMore);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit, @JsonKey(name: 'next_cursor')  String? nextCursor, @JsonKey(name: 'has_more')  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _PublicActivityMetaDto():
return $default(_that.limit,_that.nextCursor,_that.hasMore);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit, @JsonKey(name: 'next_cursor')  String? nextCursor, @JsonKey(name: 'has_more')  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _PublicActivityMetaDto() when $default != null:
return $default(_that.limit,_that.nextCursor,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicActivityMetaDto implements PublicActivityMetaDto {
  const _PublicActivityMetaDto({required this.limit, @JsonKey(name: 'next_cursor') this.nextCursor, @JsonKey(name: 'has_more') required this.hasMore});
  factory _PublicActivityMetaDto.fromJson(Map<String, dynamic> json) => _$PublicActivityMetaDtoFromJson(json);

@override final  int limit;
@override@JsonKey(name: 'next_cursor') final  String? nextCursor;
@override@JsonKey(name: 'has_more') final  bool hasMore;

/// Create a copy of PublicActivityMetaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicActivityMetaDtoCopyWith<_PublicActivityMetaDto> get copyWith => __$PublicActivityMetaDtoCopyWithImpl<_PublicActivityMetaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicActivityMetaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicActivityMetaDto&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,limit,nextCursor,hasMore);
}

@override
String toString() {
    return 'PublicActivityMetaDto(limit: $limit, nextCursor: $nextCursor, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$PublicActivityMetaDtoCopyWith<$Res> implements $PublicActivityMetaDtoCopyWith<$Res> {
  factory _$PublicActivityMetaDtoCopyWith(_PublicActivityMetaDto value, $Res Function(_PublicActivityMetaDto) _then) = __$PublicActivityMetaDtoCopyWithImpl;
@override @useResult
$Res call({
 int limit,@JsonKey(name: 'next_cursor') String? nextCursor,@JsonKey(name: 'has_more') bool hasMore
});




}
/// @nodoc
class __$PublicActivityMetaDtoCopyWithImpl<$Res>
    implements _$PublicActivityMetaDtoCopyWith<$Res> {
  __$PublicActivityMetaDtoCopyWithImpl(this._self, this._then);

  final _PublicActivityMetaDto _self;
  final $Res Function(_PublicActivityMetaDto) _then;

/// Create a copy of PublicActivityMetaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? nextCursor = freezed,Object? hasMore = null,}) {
  return _then(_PublicActivityMetaDto(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PublicActivityDto {

 List<PublicActivityItemDto> get items; PublicActivityMetaDto? get meta;
/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicActivityDtoCopyWith<PublicActivityDto> get copyWith => _$PublicActivityDtoCopyWithImpl<PublicActivityDto>(this as PublicActivityDto, _$identity);

  /// Serializes this PublicActivityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicActivityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicActivityDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.meta, _this.meta) || other.meta == _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicActivityDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.meta);
}

@override
String toString() {
  final _this = this as PublicActivityDto;
  return 'PublicActivityDto(items: ${_this.items}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $PublicActivityDtoCopyWith<$Res>  {
  factory $PublicActivityDtoCopyWith(PublicActivityDto value, $Res Function(PublicActivityDto) _then) = _$PublicActivityDtoCopyWithImpl;
@useResult
$Res call({
 List<PublicActivityItemDto> items, PublicActivityMetaDto? meta
});


$PublicActivityMetaDtoCopyWith<$Res>? get meta;

}
/// @nodoc
class _$PublicActivityDtoCopyWithImpl<$Res>
    implements $PublicActivityDtoCopyWith<$Res> {
  _$PublicActivityDtoCopyWithImpl(this._self, this._then);

  final PublicActivityDto _self;
  final $Res Function(PublicActivityDto) _then;

/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? meta = freezed,}) {
  return _then(PublicActivityDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PublicActivityItemDto>,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as PublicActivityMetaDto?,
  ));
}
/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicActivityMetaDtoCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $PublicActivityMetaDtoCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicActivityDto].
extension PublicActivityDtoPatterns on PublicActivityDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicActivityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicActivityDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicActivityDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicActivityDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicActivityDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicActivityDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PublicActivityItemDto> items,  PublicActivityMetaDto? meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicActivityDto() when $default != null:
return $default(_that.items,_that.meta);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PublicActivityItemDto> items,  PublicActivityMetaDto? meta)  $default,) {final _that = this;
switch (_that) {
case _PublicActivityDto():
return $default(_that.items,_that.meta);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PublicActivityItemDto> items,  PublicActivityMetaDto? meta)?  $default,) {final _that = this;
switch (_that) {
case _PublicActivityDto() when $default != null:
return $default(_that.items,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicActivityDto implements PublicActivityDto {
  const _PublicActivityDto({ List<PublicActivityItemDto> items = const <PublicActivityItemDto>[], this.meta}): _items = items;
  factory _PublicActivityDto.fromJson(Map<String, dynamic> json) => _$PublicActivityDtoFromJson(json);

 final  List<PublicActivityItemDto> _items;
@override@JsonKey() List<PublicActivityItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  PublicActivityMetaDto? meta;

/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicActivityDtoCopyWith<_PublicActivityDto> get copyWith => __$PublicActivityDtoCopyWithImpl<_PublicActivityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicActivityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicActivityDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),meta);
}

@override
String toString() {
    return 'PublicActivityDto(items: $items, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$PublicActivityDtoCopyWith<$Res> implements $PublicActivityDtoCopyWith<$Res> {
  factory _$PublicActivityDtoCopyWith(_PublicActivityDto value, $Res Function(_PublicActivityDto) _then) = __$PublicActivityDtoCopyWithImpl;
@override @useResult
$Res call({
 List<PublicActivityItemDto> items, PublicActivityMetaDto? meta
});


@override $PublicActivityMetaDtoCopyWith<$Res>? get meta;

}
/// @nodoc
class __$PublicActivityDtoCopyWithImpl<$Res>
    implements _$PublicActivityDtoCopyWith<$Res> {
  __$PublicActivityDtoCopyWithImpl(this._self, this._then);

  final _PublicActivityDto _self;
  final $Res Function(_PublicActivityDto) _then;

/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? meta = freezed,}) {
  return _then(_PublicActivityDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PublicActivityItemDto>,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as PublicActivityMetaDto?,
  ));
}

/// Create a copy of PublicActivityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicActivityMetaDtoCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $PublicActivityMetaDtoCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// @nodoc
mixin _$MentionSuggestItemDto {

 String get id; String get username;@JsonKey(name: 'display_name') String? get displayName;@JsonKey(name: 'avatar_url') String? get avatarUrl;
/// Create a copy of MentionSuggestItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentionSuggestItemDtoCopyWith<MentionSuggestItemDto> get copyWith => _$MentionSuggestItemDtoCopyWithImpl<MentionSuggestItemDto>(this as MentionSuggestItemDto, _$identity);

  /// Serializes this MentionSuggestItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MentionSuggestItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentionSuggestItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentionSuggestItemDto;
  return Object.hash(runtimeType,_this.id,_this.username,_this.displayName,_this.avatarUrl);
}

@override
String toString() {
  final _this = this as MentionSuggestItemDto;
  return 'MentionSuggestItemDto(id: ${_this.id}, username: ${_this.username}, displayName: ${_this.displayName}, avatarUrl: ${_this.avatarUrl})';
}


}

/// @nodoc
abstract mixin class $MentionSuggestItemDtoCopyWith<$Res>  {
  factory $MentionSuggestItemDtoCopyWith(MentionSuggestItemDto value, $Res Function(MentionSuggestItemDto) _then) = _$MentionSuggestItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String username,@JsonKey(name: 'display_name') String? displayName,@JsonKey(name: 'avatar_url') String? avatarUrl
});




}
/// @nodoc
class _$MentionSuggestItemDtoCopyWithImpl<$Res>
    implements $MentionSuggestItemDtoCopyWith<$Res> {
  _$MentionSuggestItemDtoCopyWithImpl(this._self, this._then);

  final MentionSuggestItemDto _self;
  final $Res Function(MentionSuggestItemDto) _then;

/// Create a copy of MentionSuggestItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? username = null,Object? displayName = freezed,Object? avatarUrl = freezed,}) {
  return _then(MentionSuggestItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentionSuggestItemDto].
extension MentionSuggestItemDtoPatterns on MentionSuggestItemDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentionSuggestItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentionSuggestItemDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentionSuggestItemDto value)  $default,){
final _that = this;
switch (_that) {
case _MentionSuggestItemDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentionSuggestItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _MentionSuggestItemDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String username, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'avatar_url')  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentionSuggestItemDto() when $default != null:
return $default(_that.id,_that.username,_that.displayName,_that.avatarUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String username, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'avatar_url')  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _MentionSuggestItemDto():
return $default(_that.id,_that.username,_that.displayName,_that.avatarUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String username, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'avatar_url')  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _MentionSuggestItemDto() when $default != null:
return $default(_that.id,_that.username,_that.displayName,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MentionSuggestItemDto implements MentionSuggestItemDto {
  const _MentionSuggestItemDto({required this.id, required this.username, @JsonKey(name: 'display_name') this.displayName, @JsonKey(name: 'avatar_url') this.avatarUrl});
  factory _MentionSuggestItemDto.fromJson(Map<String, dynamic> json) => _$MentionSuggestItemDtoFromJson(json);

@override final  String id;
@override final  String username;
@override@JsonKey(name: 'display_name') final  String? displayName;
@override@JsonKey(name: 'avatar_url') final  String? avatarUrl;

/// Create a copy of MentionSuggestItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentionSuggestItemDtoCopyWith<_MentionSuggestItemDto> get copyWith => __$MentionSuggestItemDtoCopyWithImpl<_MentionSuggestItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MentionSuggestItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentionSuggestItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,username,displayName,avatarUrl);
}

@override
String toString() {
    return 'MentionSuggestItemDto(id: $id, username: $username, displayName: $displayName, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$MentionSuggestItemDtoCopyWith<$Res> implements $MentionSuggestItemDtoCopyWith<$Res> {
  factory _$MentionSuggestItemDtoCopyWith(_MentionSuggestItemDto value, $Res Function(_MentionSuggestItemDto) _then) = __$MentionSuggestItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String username,@JsonKey(name: 'display_name') String? displayName,@JsonKey(name: 'avatar_url') String? avatarUrl
});




}
/// @nodoc
class __$MentionSuggestItemDtoCopyWithImpl<$Res>
    implements _$MentionSuggestItemDtoCopyWith<$Res> {
  __$MentionSuggestItemDtoCopyWithImpl(this._self, this._then);

  final _MentionSuggestItemDto _self;
  final $Res Function(_MentionSuggestItemDto) _then;

/// Create a copy of MentionSuggestItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? username = null,Object? displayName = freezed,Object? avatarUrl = freezed,}) {
  return _then(_MentionSuggestItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MentionSuggestDto {

 List<MentionSuggestItemDto> get items;
/// Create a copy of MentionSuggestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentionSuggestDtoCopyWith<MentionSuggestDto> get copyWith => _$MentionSuggestDtoCopyWithImpl<MentionSuggestDto>(this as MentionSuggestDto, _$identity);

  /// Serializes this MentionSuggestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MentionSuggestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentionSuggestDto&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentionSuggestDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as MentionSuggestDto;
  return 'MentionSuggestDto(items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $MentionSuggestDtoCopyWith<$Res>  {
  factory $MentionSuggestDtoCopyWith(MentionSuggestDto value, $Res Function(MentionSuggestDto) _then) = _$MentionSuggestDtoCopyWithImpl;
@useResult
$Res call({
 List<MentionSuggestItemDto> items
});




}
/// @nodoc
class _$MentionSuggestDtoCopyWithImpl<$Res>
    implements $MentionSuggestDtoCopyWith<$Res> {
  _$MentionSuggestDtoCopyWithImpl(this._self, this._then);

  final MentionSuggestDto _self;
  final $Res Function(MentionSuggestDto) _then;

/// Create a copy of MentionSuggestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(MentionSuggestDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MentionSuggestItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MentionSuggestDto].
extension MentionSuggestDtoPatterns on MentionSuggestDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentionSuggestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentionSuggestDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentionSuggestDto value)  $default,){
final _that = this;
switch (_that) {
case _MentionSuggestDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentionSuggestDto value)?  $default,){
final _that = this;
switch (_that) {
case _MentionSuggestDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MentionSuggestItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentionSuggestDto() when $default != null:
return $default(_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MentionSuggestItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _MentionSuggestDto():
return $default(_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MentionSuggestItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _MentionSuggestDto() when $default != null:
return $default(_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MentionSuggestDto implements MentionSuggestDto {
  const _MentionSuggestDto({ List<MentionSuggestItemDto> items = const <MentionSuggestItemDto>[]}): _items = items;
  factory _MentionSuggestDto.fromJson(Map<String, dynamic> json) => _$MentionSuggestDtoFromJson(json);

 final  List<MentionSuggestItemDto> _items;
@override@JsonKey() List<MentionSuggestItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of MentionSuggestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentionSuggestDtoCopyWith<_MentionSuggestDto> get copyWith => __$MentionSuggestDtoCopyWithImpl<_MentionSuggestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MentionSuggestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentionSuggestDto&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'MentionSuggestDto(items: $items)';
}


}

/// @nodoc
abstract mixin class _$MentionSuggestDtoCopyWith<$Res> implements $MentionSuggestDtoCopyWith<$Res> {
  factory _$MentionSuggestDtoCopyWith(_MentionSuggestDto value, $Res Function(_MentionSuggestDto) _then) = __$MentionSuggestDtoCopyWithImpl;
@override @useResult
$Res call({
 List<MentionSuggestItemDto> items
});




}
/// @nodoc
class __$MentionSuggestDtoCopyWithImpl<$Res>
    implements _$MentionSuggestDtoCopyWith<$Res> {
  __$MentionSuggestDtoCopyWithImpl(this._self, this._then);

  final _MentionSuggestDto _self;
  final $Res Function(_MentionSuggestDto) _then;

/// Create a copy of MentionSuggestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_MentionSuggestDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MentionSuggestItemDto>,
  ));
}


}

// dart format on
