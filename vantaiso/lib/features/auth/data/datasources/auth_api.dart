import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/app_bootstrap.dart';
import '../../../../core/session/session_provider.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../../../../core/error/api_error.dart';
import '../dtos/request/login_request_dto.dart';
import '../dtos/response/login_response_dto.dart';
import '../dtos/request/register_request_dto.dart';
import '../dtos/response/register_response_dto.dart';
import '../dtos/request/verify_request_dto.dart';
import '../dtos/response/verify_response_dto.dart';
import '../dtos/request/resend_otp_request_dto.dart';

class AuthApi {
  final String baseUrl;
  final Ref ref;

  AuthApi(this.baseUrl, this.ref);

  Map<String, String> _getHeaders({String? token}) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    print('🌐 HTTP Response Status: ${response.statusCode}');
    print('🌐 HTTP Response Body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      // Parse error response to extract errorCode
      try {
        final errorBody = json.decode(response.body) as Map<String, dynamic>;
        final statusObj = errorBody['status'] as Map<String, dynamic>?;

        if (statusObj != null) {
          final errorCode = statusObj['errorCode'] as String?;
          final message = statusObj['message'] as String?;

          // Throw ApiError with errorCode for proper localization
          if (errorCode != null) {
            throw ApiError.specificError(
              message: message ?? 'Có lỗi xảy ra',
              errorCode: errorCode,
            );
          }
        }

        // Fallback to generic server error
        throw ApiError.serverError(
          message: 'Lỗi server: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      } catch (e) {
        if (e is ApiError) rethrow;
        // If can't parse, throw server error
        throw ApiError.serverError(
          message: 'HTTP Error ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    }
  }

  Future<LoginResponseDto> login(LoginRequestDto request) async {
    final url = Uri.parse('$baseUrl/auth/login');
    print('🌐 HTTP POST: $url');
    print('🌐 HTTP Request Body: ${json.encode(request.toJson())}');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: json.encode(request.toJson()),
    );

    final responseData = await _handleResponse(response);

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      responseData,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to LoginResponseDto
    if (apiResponse.data != null) {
      return LoginResponseDto.fromJson(apiResponse.data!);
    } else {
      throw Exception('Login response data is null');
    }
  }

  Future<RegisterResponseDto> register(RegisterRequestDto request) async {
    final url = Uri.parse('$baseUrl/auth/register');
    print('🌐 HTTP POST: $url');
    print('🌐 HTTP Request Body: ${json.encode(request.toJson())}');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: json.encode(request.toJson()),
    );

    final responseData = await _handleResponse(response);

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      responseData,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to RegisterResponseDto
    if (apiResponse.data != null) {
      return RegisterResponseDto.fromJson(apiResponse.data!);
    } else {
      throw Exception('Register response data is null');
    }
  }

  Future<VerifyResponseDto> verifyOtp(VerifyRequestDto request) async {
    final url = Uri.parse('$baseUrl/auth/verify-otp');
    print('🌐 HTTP POST: $url');
    print('🌐 HTTP Request Body: ${json.encode(request.toJson())}');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: json.encode(request.toJson()),
    );

    final responseData = await _handleResponse(response);

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      responseData,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VerifyResponseDto
    if (apiResponse.data != null) {
      return VerifyResponseDto.fromJson(apiResponse.data!);
    } else {
      throw Exception('Verify OTP response data is null');
    }
  }

  Future<ApiResponseDto<Map<String, dynamic>>> resendOtp(
    ResendOtpRequestDto request,
  ) async {
    final url = Uri.parse('$baseUrl/auth/resend-otp');
    print('🌐 HTTP POST: $url');
    print('🌐 HTTP Request Body: ${json.encode(request.toJson())}');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: json.encode(request.toJson()),
    );

    final responseData = await _handleResponse(response);

    // Parse the wrapped API response
    return ApiResponseDto<Map<String, dynamic>>.fromJson(
      responseData,
      (json) => json as Map<String, dynamic>,
    );
  }

  Future<void> logout() async {
    final session = ref.read(sessionProvider);
    final url = Uri.parse('$baseUrl/auth/logout');
    print('🌐 HTTP POST: $url');

    final response = await http.post(
      url,
      headers: _getHeaders(token: session?.accessToken),
    );

    await _handleResponse(response);
  }

  /// Update FCM token for push notifications
  Future<void> updateFcmToken(String fcmToken) async {
    final session = ref.read(sessionProvider);
    if (session?.accessToken == null) {
      print('⚠️  Cannot update FCM token: No auth token');
      return;
    }

    // FIXED: Correct endpoint path - was '/user/fcm-token', should be '/api/notifications/fcm-token'
    // Note: baseUrl already contains '/api', so we use '/notifications/fcm-token'
    final url = Uri.parse('$baseUrl/notifications/fcm-token');
    print('🌐 HTTP PUT: $url');
    print('🌐 FCM Token: ${fcmToken.substring(0, 20)}...');

    try {
      final response = await http.put(
        url,
        headers: _getHeaders(token: session!.accessToken),
        body: json.encode({'fcmToken': fcmToken}),
      );

      await _handleResponse(response);
      print('✅ FCM token updated successfully');
    } catch (e) {
      print('❌ Failed to update FCM token: $e');
      // Don't throw - this is a non-critical operation
    }
  }

  /// Delete FCM token from backend (on logout)
  Future<void> deleteFcmToken() async {
    final session = ref.read(sessionProvider);
    if (session?.accessToken == null) {
      print('⚠️  Cannot delete FCM token: No auth token');
      return;
    }

    final url = Uri.parse('$baseUrl/notifications/fcm-token');
    print('🌐 HTTP DELETE: $url');

    try {
      final response = await http.delete(
        url,
        headers: _getHeaders(token: session!.accessToken),
      );

      await _handleResponse(response);
      print('✅ FCM token deleted from backend successfully');
    } catch (e) {
      print('❌ Failed to delete FCM token from backend: $e');
      // Don't throw - this is a non-critical operation
    }
  }
}

/// Riverpod provider
final authApiProvider = Provider<AuthApi>((ref) {
  final config = ref.watch(configProvider);
  final baseUrl = config.apiBaseUrl.endsWith('/')
      ? config.apiBaseUrl.substring(0, config.apiBaseUrl.length - 1)
      : config.apiBaseUrl;
  return AuthApi(baseUrl, ref);
});
