// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VerifyRequestDtoImpl _$$VerifyRequestDtoImplFromJson(
  Map<String, dynamic> json,
) => _$VerifyRequestDtoImpl(
  email: json['email'] as String,
  otpCode: json['otpCode'] as String,
);

Map<String, dynamic> _$$VerifyRequestDtoImplToJson(
  _$VerifyRequestDtoImpl instance,
) => <String, dynamic>{'email': instance.email, 'otpCode': instance.otpCode};
