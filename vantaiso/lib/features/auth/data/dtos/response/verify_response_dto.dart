import 'package:freezed_annotation/freezed_annotation.dart';

part 'verify_response_dto.freezed.dart';
part 'verify_response_dto.g.dart';

@freezed
class VerifyResponseDto with _$VerifyResponseDto {
  const factory VerifyResponseDto({
    required bool accountActivated,
    required bool verified,
    required String message,
    required String email,
    required String status,
    String? accessToken,
    String? refreshToken,
  }) = _VerifyResponseDto;

  factory VerifyResponseDto.fromJson(Map<String, dynamic> json) =>
      _$VerifyResponseDtoFromJson(json);
}

extension VerifyResponseDtoExtensions on VerifyResponseDto {
  bool get isSuccess => status == "success" && verified && accountActivated;
}
