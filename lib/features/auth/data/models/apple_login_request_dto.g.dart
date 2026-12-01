// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apple_login_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppleProfileDto _$AppleProfileDtoFromJson(Map<String, dynamic> json) =>
    _AppleProfileDto(
      givenName: json['given_name'] as String?,
      familyName: json['family_name'] as String?,
    );

Map<String, dynamic> _$AppleProfileDtoToJson(_AppleProfileDto instance) =>
    <String, dynamic>{
      'given_name': instance.givenName,
      'family_name': instance.familyName,
    };

_AppleLoginRequestDto _$AppleLoginRequestDtoFromJson(
  Map<String, dynamic> json,
) => _AppleLoginRequestDto(
  identityToken: json['identity_token'] as String,
  clientType: json['client_type'] as String? ?? 'mobile',
  profile: json['profile'] == null
      ? null
      : AppleProfileDto.fromJson(json['profile'] as Map<String, dynamic>),
  consents: (json['consents'] as List<dynamic>?)
      ?.map((e) => LegalConsentDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AppleLoginRequestDtoToJson(
  _AppleLoginRequestDto instance,
) => <String, dynamic>{
  'identity_token': instance.identityToken,
  'client_type': instance.clientType,
  'profile': ?instance.profile,
  'consents': ?instance.consents,
};
