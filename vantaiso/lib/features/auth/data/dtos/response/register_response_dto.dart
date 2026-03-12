import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_response_dto.freezed.dart';
part 'register_response_dto.g.dart';

@freezed
class RegisterResponseDto with _$RegisterResponseDto {
  const factory RegisterResponseDto({
    String? email, // Made nullable - API can return null
    required String role,
  }) = _RegisterResponseDto;

  factory RegisterResponseDto.fromJson(Map<String, Object?> json) =>
      _$RegisterResponseDtoFromJson(json);
}
