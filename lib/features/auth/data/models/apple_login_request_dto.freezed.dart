// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'apple_login_request_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppleProfileDto {

@JsonKey(name: 'given_name') String? get givenName;@JsonKey(name: 'family_name') String? get familyName;
/// Create a copy of AppleProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppleProfileDtoCopyWith<AppleProfileDto> get copyWith => _$AppleProfileDtoCopyWithImpl<AppleProfileDto>(this as AppleProfileDto, _$identity);

  /// Serializes this AppleProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppleProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppleProfileDto&&(identical(other.givenName, _this.givenName) || other.givenName == _this.givenName)&&(identical(other.familyName, _this.familyName) || other.familyName == _this.familyName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppleProfileDto;
  return Object.hash(runtimeType,_this.givenName,_this.familyName);
}

@override
String toString() {
  final _this = this as AppleProfileDto;
  return 'AppleProfileDto(givenName: ${_this.givenName}, familyName: ${_this.familyName})';
}


}

/// @nodoc
abstract mixin class $AppleProfileDtoCopyWith<$Res>  {
  factory $AppleProfileDtoCopyWith(AppleProfileDto value, $Res Function(AppleProfileDto) _then) = _$AppleProfileDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'given_name') String? givenName,@JsonKey(name: 'family_name') String? familyName
});




}
/// @nodoc
class _$AppleProfileDtoCopyWithImpl<$Res>
    implements $AppleProfileDtoCopyWith<$Res> {
  _$AppleProfileDtoCopyWithImpl(this._self, this._then);

  final AppleProfileDto _self;
  final $Res Function(AppleProfileDto) _then;

/// Create a copy of AppleProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? givenName = freezed,Object? familyName = freezed,}) {
  return _then(AppleProfileDto(
givenName: freezed == givenName ? _self.givenName : givenName // ignore: cast_nullable_to_non_nullable
as String?,familyName: freezed == familyName ? _self.familyName : familyName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppleProfileDto].
extension AppleProfileDtoPatterns on AppleProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppleProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppleProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppleProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _AppleProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppleProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppleProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'given_name')  String? givenName, @JsonKey(name: 'family_name')  String? familyName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppleProfileDto() when $default != null:
return $default(_that.givenName,_that.familyName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'given_name')  String? givenName, @JsonKey(name: 'family_name')  String? familyName)  $default,) {final _that = this;
switch (_that) {
case _AppleProfileDto():
return $default(_that.givenName,_that.familyName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'given_name')  String? givenName, @JsonKey(name: 'family_name')  String? familyName)?  $default,) {final _that = this;
switch (_that) {
case _AppleProfileDto() when $default != null:
return $default(_that.givenName,_that.familyName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppleProfileDto implements AppleProfileDto {
  const _AppleProfileDto({@JsonKey(name: 'given_name') this.givenName, @JsonKey(name: 'family_name') this.familyName});
  factory _AppleProfileDto.fromJson(Map<String, dynamic> json) => _$AppleProfileDtoFromJson(json);

@override@JsonKey(name: 'given_name') final  String? givenName;
@override@JsonKey(name: 'family_name') final  String? familyName;

/// Create a copy of AppleProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppleProfileDtoCopyWith<_AppleProfileDto> get copyWith => __$AppleProfileDtoCopyWithImpl<_AppleProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppleProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleProfileDto&&(identical(other.givenName, givenName) || other.givenName == givenName)&&(identical(other.familyName, familyName) || other.familyName == familyName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,givenName,familyName);
}

@override
String toString() {
    return 'AppleProfileDto(givenName: $givenName, familyName: $familyName)';
}


}

/// @nodoc
abstract mixin class _$AppleProfileDtoCopyWith<$Res> implements $AppleProfileDtoCopyWith<$Res> {
  factory _$AppleProfileDtoCopyWith(_AppleProfileDto value, $Res Function(_AppleProfileDto) _then) = __$AppleProfileDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'given_name') String? givenName,@JsonKey(name: 'family_name') String? familyName
});




}
/// @nodoc
class __$AppleProfileDtoCopyWithImpl<$Res>
    implements _$AppleProfileDtoCopyWith<$Res> {
  __$AppleProfileDtoCopyWithImpl(this._self, this._then);

  final _AppleProfileDto _self;
  final $Res Function(_AppleProfileDto) _then;

/// Create a copy of AppleProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? givenName = freezed,Object? familyName = freezed,}) {
  return _then(_AppleProfileDto(
givenName: freezed == givenName ? _self.givenName : givenName // ignore: cast_nullable_to_non_nullable
as String?,familyName: freezed == familyName ? _self.familyName : familyName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppleLoginRequestDto {

@JsonKey(name: 'identity_token') String get identityToken;@JsonKey(name: 'client_type') String get clientType;@JsonKey(includeIfNull: false) AppleProfileDto? get profile;@JsonKey(includeIfNull: false) List<LegalConsentDto>? get consents;
/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppleLoginRequestDtoCopyWith<AppleLoginRequestDto> get copyWith => _$AppleLoginRequestDtoCopyWithImpl<AppleLoginRequestDto>(this as AppleLoginRequestDto, _$identity);

  /// Serializes this AppleLoginRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppleLoginRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppleLoginRequestDto&&(identical(other.identityToken, _this.identityToken) || other.identityToken == _this.identityToken)&&(identical(other.clientType, _this.clientType) || other.clientType == _this.clientType)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&const DeepCollectionEquality().equals(other.consents, _this.consents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppleLoginRequestDto;
  return Object.hash(runtimeType,_this.identityToken,_this.clientType,_this.profile,const DeepCollectionEquality().hash(_this.consents));
}

@override
String toString() {
  final _this = this as AppleLoginRequestDto;
  return 'AppleLoginRequestDto(identityToken: ${_this.identityToken}, clientType: ${_this.clientType}, profile: ${_this.profile}, consents: ${_this.consents})';
}


}

/// @nodoc
abstract mixin class $AppleLoginRequestDtoCopyWith<$Res>  {
  factory $AppleLoginRequestDtoCopyWith(AppleLoginRequestDto value, $Res Function(AppleLoginRequestDto) _then) = _$AppleLoginRequestDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'identity_token') String identityToken,@JsonKey(name: 'client_type') String clientType,@JsonKey(includeIfNull: false) AppleProfileDto? profile,@JsonKey(includeIfNull: false) List<LegalConsentDto>? consents
});


$AppleProfileDtoCopyWith<$Res>? get profile;

}
/// @nodoc
class _$AppleLoginRequestDtoCopyWithImpl<$Res>
    implements $AppleLoginRequestDtoCopyWith<$Res> {
  _$AppleLoginRequestDtoCopyWithImpl(this._self, this._then);

  final AppleLoginRequestDto _self;
  final $Res Function(AppleLoginRequestDto) _then;

/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? identityToken = null,Object? clientType = null,Object? profile = freezed,Object? consents = freezed,}) {
  return _then(AppleLoginRequestDto(
identityToken: null == identityToken ? _self.identityToken : identityToken // ignore: cast_nullable_to_non_nullable
as String,clientType: null == clientType ? _self.clientType : clientType // ignore: cast_nullable_to_non_nullable
as String,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as AppleProfileDto?,consents: freezed == consents ? _self.consents : consents // ignore: cast_nullable_to_non_nullable
as List<LegalConsentDto>?,
  ));
}
/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppleProfileDtoCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $AppleProfileDtoCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppleLoginRequestDto].
extension AppleLoginRequestDtoPatterns on AppleLoginRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppleLoginRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppleLoginRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppleLoginRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _AppleLoginRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppleLoginRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppleLoginRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'identity_token')  String identityToken, @JsonKey(name: 'client_type')  String clientType, @JsonKey(includeIfNull: false)  AppleProfileDto? profile, @JsonKey(includeIfNull: false)  List<LegalConsentDto>? consents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppleLoginRequestDto() when $default != null:
return $default(_that.identityToken,_that.clientType,_that.profile,_that.consents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'identity_token')  String identityToken, @JsonKey(name: 'client_type')  String clientType, @JsonKey(includeIfNull: false)  AppleProfileDto? profile, @JsonKey(includeIfNull: false)  List<LegalConsentDto>? consents)  $default,) {final _that = this;
switch (_that) {
case _AppleLoginRequestDto():
return $default(_that.identityToken,_that.clientType,_that.profile,_that.consents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'identity_token')  String identityToken, @JsonKey(name: 'client_type')  String clientType, @JsonKey(includeIfNull: false)  AppleProfileDto? profile, @JsonKey(includeIfNull: false)  List<LegalConsentDto>? consents)?  $default,) {final _that = this;
switch (_that) {
case _AppleLoginRequestDto() when $default != null:
return $default(_that.identityToken,_that.clientType,_that.profile,_that.consents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppleLoginRequestDto implements AppleLoginRequestDto {
  const _AppleLoginRequestDto({@JsonKey(name: 'identity_token') required this.identityToken, @JsonKey(name: 'client_type') this.clientType = 'mobile', @JsonKey(includeIfNull: false) this.profile, @JsonKey(includeIfNull: false)  List<LegalConsentDto>? consents}): _consents = consents;
  factory _AppleLoginRequestDto.fromJson(Map<String, dynamic> json) => _$AppleLoginRequestDtoFromJson(json);

@override@JsonKey(name: 'identity_token') final  String identityToken;
@override@JsonKey(name: 'client_type') final  String clientType;
@override@JsonKey(includeIfNull: false) final  AppleProfileDto? profile;
 final  List<LegalConsentDto>? _consents;
@override@JsonKey(includeIfNull: false) List<LegalConsentDto>? get consents {
  final value = _consents;
  if (value == null) return null;
  if (_consents is EqualUnmodifiableListView) return _consents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppleLoginRequestDtoCopyWith<_AppleLoginRequestDto> get copyWith => __$AppleLoginRequestDtoCopyWithImpl<_AppleLoginRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppleLoginRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppleLoginRequestDto&&(identical(other.identityToken, identityToken) || other.identityToken == identityToken)&&(identical(other.clientType, clientType) || other.clientType == clientType)&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other.consents, _consents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,identityToken,clientType,profile,const DeepCollectionEquality().hash(_consents));
}

@override
String toString() {
    return 'AppleLoginRequestDto(identityToken: $identityToken, clientType: $clientType, profile: $profile, consents: $consents)';
}


}

/// @nodoc
abstract mixin class _$AppleLoginRequestDtoCopyWith<$Res> implements $AppleLoginRequestDtoCopyWith<$Res> {
  factory _$AppleLoginRequestDtoCopyWith(_AppleLoginRequestDto value, $Res Function(_AppleLoginRequestDto) _then) = __$AppleLoginRequestDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'identity_token') String identityToken,@JsonKey(name: 'client_type') String clientType,@JsonKey(includeIfNull: false) AppleProfileDto? profile,@JsonKey(includeIfNull: false) List<LegalConsentDto>? consents
});


@override $AppleProfileDtoCopyWith<$Res>? get profile;

}
/// @nodoc
class __$AppleLoginRequestDtoCopyWithImpl<$Res>
    implements _$AppleLoginRequestDtoCopyWith<$Res> {
  __$AppleLoginRequestDtoCopyWithImpl(this._self, this._then);

  final _AppleLoginRequestDto _self;
  final $Res Function(_AppleLoginRequestDto) _then;

/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? identityToken = null,Object? clientType = null,Object? profile = freezed,Object? consents = freezed,}) {
  return _then(_AppleLoginRequestDto(
identityToken: null == identityToken ? _self.identityToken : identityToken // ignore: cast_nullable_to_non_nullable
as String,clientType: null == clientType ? _self.clientType : clientType // ignore: cast_nullable_to_non_nullable
as String,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as AppleProfileDto?,consents: freezed == consents ? _self._consents : consents // ignore: cast_nullable_to_non_nullable
as List<LegalConsentDto>?,
  ));
}

/// Create a copy of AppleLoginRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppleProfileDtoCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $AppleProfileDtoCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
