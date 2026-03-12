// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VerifyResponseDtoImpl _$$VerifyResponseDtoImplFromJson(
  Map<String, dynamic> json,
) => _$VerifyResponseDtoImpl(
  accountActivated: json['accountActivated'] as bool,
  verified: json['verified'] as bool,
  message: json['message'] as String,
  email: json['email'] as String,
  status: json['status'] as String,
  accessToken: json['accessToken'] as String?,
  refreshToken: json['refreshToken'] as String?,
);

Map<String, dynamic> _$$VerifyResponseDtoImplToJson(
  _$VerifyResponseDtoImpl instance,
) => <String, dynamic>{
  'accountActivated': instance.accountActivated,
  'verified': instance.verified,
  'message': instance.message,
  'email': instance.email,
  'status': instance.status,
  'accessToken': instance.accessToken,
  'refreshToken': instance.refreshToken,
};
