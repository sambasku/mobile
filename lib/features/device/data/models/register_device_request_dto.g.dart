// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_device_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterDeviceRequestDto _$RegisterDeviceRequestDtoFromJson(
  Map<String, dynamic> json,
) => _RegisterDeviceRequestDto(
  udid: json['udid'] as String,
  fcmToken: json['fcm_token'] as String,
  platform: json['platform'] as String? ?? 'android',
);

Map<String, dynamic> _$RegisterDeviceRequestDtoToJson(
  _RegisterDeviceRequestDto instance,
) => <String, dynamic>{
  'udid': instance.udid,
  'fcm_token': instance.fcmToken,
  'platform': instance.platform,
};
