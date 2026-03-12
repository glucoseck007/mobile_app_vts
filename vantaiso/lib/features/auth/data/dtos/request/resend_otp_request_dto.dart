import 'package:freezed_annotation/freezed_annotation.dart';

part 'resend_otp_request_dto.freezed.dart';
part 'resend_otp_request_dto.g.dart';

@freezed
class ResendOtpRequestDto with _$ResendOtpRequestDto {
  const factory ResendOtpRequestDto({required String email}) =
      _ResendOtpRequestDto;

  factory ResendOtpRequestDto.fromJson(Map<String, dynamic> json) =>
      _$ResendOtpRequestDtoFromJson(json);
}
