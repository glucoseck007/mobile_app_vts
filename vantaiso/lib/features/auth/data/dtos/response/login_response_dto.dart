import 'package:json_annotation/json_annotation.dart';
import 'package:vantaiso/core/session/session.dart';

part 'login_response_dto.g.dart';

@JsonSerializable()
class LoginResponseDto {
  final String message;
  final String token;
  final String? email; // Made nullable - API can return null
  final String role;

  LoginResponseDto({
    required this.message,
    required this.token,
    this.email, // Now optional
    required this.role,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseDtoToJson(this);

  Session toDomain() {
    return Session(
      accessToken: token,
      refreshToken:
          '', // Backend doesn't provide refresh token, using empty string
    );
  }
}
