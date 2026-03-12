import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/error/api_error.dart';
import 'package:vantaiso/features/auth/data/dtos/request/login_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/register_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/response/register_response_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/verify_request_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/response/verify_response_dto.dart';
import 'package:vantaiso/features/auth/data/dtos/request/resend_otp_request_dto.dart';
import 'package:vantaiso/core/utils/error_toast.dart';
import 'package:vantaiso/core/utils/success_toast.dart';
import 'package:vantaiso/core/utils/navigation_utils.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/resend_otp_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final RegisterResponseDto? registerResponse;
  final VerifyResponseDto? verifyResponse;
  final bool hasError;
  final bool isResendingOtp;

  AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.registerResponse,
    this.verifyResponse,
    this.hasError = false,
    this.isResendingOtp = false,
  });

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    RegisterResponseDto? registerResponse,
    VerifyResponseDto? verifyResponse,
    bool? hasError,
    bool? isResendingOtp,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage,
      registerResponse: registerResponse ?? this.registerResponse,
      verifyResponse: verifyResponse ?? this.verifyResponse,
      hasError: clearError ? false : (hasError ?? this.hasError),
      isResendingOtp: isResendingOtp ?? this.isResendingOtp,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final VerifyOtpUsecase verifyOtpUsecase;
  final ResendOtpUsecase resendOtpUsecase;
  final LogoutUsecase logoutUsecase;

  AuthController(
    this.loginUsecase,
    this.registerUsecase,
    this.verifyOtpUsecase,
    this.resendOtpUsecase,
    this.logoutUsecase,
  ) : super(AuthState());

  /// Login method that handles errors through dialogs instead of state
  Future<bool> login(BuildContext context, LoginRequestDto dto) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await loginUsecase
          .execute(dto)
          .timeout(const Duration(seconds: 20));

      final success = result.fold(
        (failure) {
          state = state.copyWith(hasError: true);

          // Calculate auth page positioning to avoid logo
          // final screenHeight = MediaQuery.of(context).size.height;
          // final authTopOffset = screenHeight * 0.25;

          // Use ErrorToast with special handling for account not activated and auth positioning
          ErrorToast.showApiError(
            context,
            failure,
            userEmail: dto.identifier,
            onAccountNotActivated: () =>
                _handleAccountNotActivated(context, dto.identifier),
            // topOffset: authTopOffset,
          );
          return false;
        },
        (_) => true,
      );
      return success;
    } catch (error) {
      state = state.copyWith(hasError: true);

      // Log the full error for debugging
      print('=== LOGIN ERROR DETAILS ===');
      print('Error Type: ${error.runtimeType}');
      print('Error Message: $error');
      print('=== END LOGIN ERROR ===');

      // Calculate auth page positioning to avoid logo
      final screenHeight = MediaQuery.of(context).size.height;
      final authTopOffset = screenHeight * 0.08;

      // Show error with proper ApiError handling and localization
      if (error is ApiError) {
        ErrorToast.showApiError(context, error, topOffset: authTopOffset);
      } else {
        ErrorToast.showAuthError(context, "Lỗi đăng nhập: ${error.toString()}");
      }

      return false;
    } finally {
      // Ensure login spinner is always cleared.
      if (state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  /// Register method that handles errors through dialogs instead of state
  Future<bool> register(BuildContext context, RegisterRequestDto dto) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await registerUsecase.execute(dto);

      return result.fold(
        (failure) {
          state = state.copyWith(isLoading: false, hasError: true);

          // Calculate auth page positioning to avoid logo
          final screenHeight = MediaQuery.of(context).size.height;
          final authTopOffset = screenHeight * 0.08;

          // Use ErrorToast with proper ApiError handling and auth positioning
          ErrorToast.showApiError(context, failure, topOffset: authTopOffset);
          return false;
        },
        (response) {
          state = state.copyWith(isLoading: false, registerResponse: response);
          return true;
        },
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, hasError: true);

      // Log the full error for debugging
      print('=== REGISTER ERROR DETAILS ===');
      print('Error Type: ${error.runtimeType}');
      print('Error Message: $error');
      print('=== END REGISTER ERROR ===');

      ErrorToast.showAuthError(context, "Lỗi đăng ký: $error");
      return false;
    }
  }

  /// Verify OTP method
  Future<bool> verifyOtp(BuildContext context, VerifyRequestDto dto) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await verifyOtpUsecase.execute(dto);

      return result.fold(
        (failure) {
          state = state.copyWith(isLoading: false, hasError: true);

          // Calculate auth page positioning to avoid logo
          final screenHeight = MediaQuery.of(context).size.height;
          final authTopOffset = screenHeight * 0.08;

          // Use ErrorToast with proper ApiError handling and auth positioning
          ErrorToast.showApiError(context, failure, topOffset: authTopOffset);
          return false;
        },
        (response) {
          state = state.copyWith(isLoading: false, verifyResponse: response);
          return true;
        },
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, hasError: true);
      ErrorToast.showAuthError(context, "Đã xảy ra lỗi");
      return false;
    }
  }

  /// Resend OTP method
  Future<bool> resendOtp(BuildContext context, ResendOtpRequestDto dto) async {
    state = state.copyWith(isResendingOtp: true, clearError: true);

    try {
      final result = await resendOtpUsecase.execute(dto);

      return result.fold(
        (failure) {
          state = state.copyWith(isResendingOtp: false, hasError: true);
          ErrorToast.showAuthError(context, "Đã xảy ra lỗi");
          return false;
        },
        (response) {
          state = state.copyWith(isResendingOtp: false);
          // Show success toast
          SuccessToast.showOtpResent(context);
          return true;
        },
      );
    } catch (error) {
      state = state.copyWith(isResendingOtp: false, hasError: true);
      ErrorToast.showAuthError(context, "Đã xảy ra lỗi");
      return false;
    }
  }

  /// Clear any error state
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(clearError: true);
    }
  }

  /// Logout method that clears the session and navigates to login
  Future<void> logout(BuildContext context) async {
    try {
      await logoutUsecase.execute();
      if (context.mounted) {
        SuccessToast.show(context, "Đăng xuất thành công");
        NavigationUtils.goToLogin(context);
      }
    } catch (error) {
      if (context.mounted) {
        ErrorToast.show(context, "Đã xảy ra lỗi khi đăng xuất");
      }
    }
  }

  /// Handle account not activated by navigating to verify OTP page with auto-send
  Future<void> _handleAccountNotActivated(
    BuildContext context,
    String email,
  ) async {
    if (!context.mounted) return;

    // Navigate to verify OTP page with auto-send enabled
    NavigationUtils.goToVerifyOtpWithAutoSend(context, email);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final loginUsecase = ref.watch(loginUsecaseProvider);
    final registerUsecase = ref.watch(registerUsecaseProvider);
    final verifyOtpUsecase = ref.watch(verifyOtpUsecaseProvider);
    final resendOtpUsecase = ref.watch(resendOtpUsecaseProvider);
    final logoutUsecase = ref.watch(logoutUsecaseProvider);
    return AuthController(
      loginUsecase,
      registerUsecase,
      verifyOtpUsecase,
      resendOtpUsecase,
      logoutUsecase,
    );
  },
);
