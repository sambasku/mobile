import 'package:freezed_annotation/freezed_annotation.dart';

import 'register_request_dto.dart' show LegalConsentDto;

part 'apple_login_request_dto.freezed.dart';
part 'apple_login_request_dto.g.dart';

@freezed
abstract class AppleProfileDto with _$AppleProfileDto {
  const factory AppleProfileDto({
    @JsonKey(name: 'given_name') String? givenName,
    @JsonKey(name: 'family_name') String? familyName,
  }) = _AppleProfileDto;

  factory AppleProfileDto.fromJson(Map<String, dynamic> json) =>
      _$AppleProfileDtoFromJson(json);
}

@freezed
abstract class AppleLoginRequestDto with _$AppleLoginRequestDto {
  const factory AppleLoginRequestDto({
    @JsonKey(name: 'identity_token') required String identityToken,
    @JsonKey(name: 'client_type') @Default('mobile') String clientType,
    @JsonKey(includeIfNull: false) AppleProfileDto? profile,
    @JsonKey(includeIfNull: false) List<LegalConsentDto>? consents,
  }) = _AppleLoginRequestDto;

  factory AppleLoginRequestDto.fromJson(Map<String, dynamic> json) =>
      _$AppleLoginRequestDtoFromJson(json);
}