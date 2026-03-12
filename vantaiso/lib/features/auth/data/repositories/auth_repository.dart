import 'package:vantaiso/features/auth/data/dtos/request/login_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/register_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/response/register_response_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/verify_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/response/verify_response_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/resend_otp_request_dto.dart';

import '../datasources/auth_api.dart';
import '../../../../core/session/session.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRepository {
  final AuthApi api;

  AuthRepository(this.api);

  Future<Session> login(LoginRequestDto dto) async {
    final response = await api.login(dto);
    return response.toDomain();
  }

  Future<RegisterResponseDto> register(RegisterRequestDto dto) async {
    final response = await api.register(dto);
    return response;
  }

  Future<VerifyResponseDto> verifyOtp(VerifyRequestDto dto) async {
    final response = await api.verifyOtp(dto);
    return response;
  }

  Future<ApiResponseDto<Map<String, dynamic>>> resendOtp(
    ResendOtpRequestDto dto,
  ) async {
    final response = await api.resendOtp(dto);
    return response;
  }

  Future<void> logout() async {
    await api.logout();
  }

  Future<void> updateFcmToken(String fcmToken) async {
    await api.updateFcmToken(fcmToken);
  }

  Future<void> deleteFcmToken() async {
    await api.deleteFcmToken();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final api = ref.watch(authApiProvider);
  return AuthRepository(api);
});
