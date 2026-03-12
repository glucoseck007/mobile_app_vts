import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error.freezed.dart';

@freezed
class ApiError with _$ApiError {
  const factory ApiError.networkError({required String message}) = NetworkError;

  const factory ApiError.serverError({
    required String message,
    required int statusCode,
  }) = ServerError;

  const factory ApiError.validationError({
    required String message,
    required Map<String, List<String>>? fieldErrors,
  }) = ValidationError;

  const factory ApiError.authenticationError({required String message}) =
      AuthenticationError;

  const factory ApiError.specificError({
    required String message,
    required String? errorCode,
  }) = SpecificError;

  const factory ApiError.accountNotActivated({required String message}) =
      AccountNotActivatedError;

  const factory ApiError.unknownError({required String message}) = UnknownError;
}

extension ApiErrorExtensions on ApiError {
  String get displayMessage {
    return when(
      networkError: (message) => message,
      serverError: (message, statusCode) => message,
      validationError: (message, fieldErrors) => message,
      authenticationError: (message) => message,
      accountNotActivated: (message) => message,
      specificError: (message, errorCode) => message,
      unknownError: (message) => message,
    );
  }

  bool get isNetworkError {
    return when(
      networkError: (_) => true,
      serverError: (_, __) => false,
      validationError: (_, __) => false,
      authenticationError: (_) => false,
      accountNotActivated: (_) => false,
      specificError: (_, __) => false,
      unknownError: (_) => false,
    );
  }

  bool get isAuthError {
    return when(
      networkError: (_) => false,
      serverError: (_, __) => false,
      validationError: (_, __) => false,
      authenticationError: (_) => true,
      accountNotActivated: (_) => true,
      specificError: (_, __) => false,
      unknownError: (_) => false,
    );
  }

  bool get requiresActivation {
    return when(
      networkError: (_) => false,
      serverError: (_, __) => false,
      validationError: (_, __) => false,
      authenticationError: (_) => false,
      accountNotActivated: (_) => true,
      specificError: (_, __) => false,
      unknownError: (_) => false,
    );
  }
}
