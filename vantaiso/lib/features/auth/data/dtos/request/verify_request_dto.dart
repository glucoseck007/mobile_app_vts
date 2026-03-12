import 'package:freezed_annotation/freezed_annotation.dart';

part 'verify_request_dto.freezed.dart';
part 'verify_request_dto.g.dart';

@freezed
class VerifyRequestDto with _$VerifyRequestDto {
  const factory VerifyRequestDto({
    required String email,
    required String otpCode,
  }) = _VerifyRequestDto;

  factory VerifyRequestDto.fromJson(Map<String, dynamic> json) =>
      _$VerifyRequestDtoFromJson(json);
}
